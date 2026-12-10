import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ujian_praktikum_pemmob_k2_20240801126/main.dart';
import 'package:ujian_praktikum_pemmob_k2_20240801126/savings.dart';

void main() {
  late Directory directory;
  late File file;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('student_savings_test');
    file = File('${directory.path}/savings.json');
  });

  tearDown(() async => directory.delete(recursive: true));

  SavingsRepository repository(MockClient client) {
    final result = SavingsRepository(
      client: client,
      localFile: () async => file,
    );
    addTearDown(result.close);
    return result;
  }

  const entry = SavingEntry(
    id: 1,
    goalTitle: 'Laptop',
    depositAmount: 15000,
    latitude: campusLatitude,
    longitude: campusLongitude,
  );

  test(
    'SavingEntry.fromJson reads local JSON and calculates sample amounts',
    () {
      final restored = SavingEntry.fromJson(entry.toJson());
      expect(restored.toJson(), entry.toJson());

      final sample = SavingEntry.fromJson({'id': 4, 'title': 'Sample'});
      expect(sample.id, 4);
      expect(sample.goalTitle, 'Sample');
      expect(sample.depositAmount, 60000);
      expect(sample.simulated, isTrue);
    },
  );

  test(
    'Savings totals and remaining target handle empty and exceeded targets',
    () {
      final sample = SavingEntry.fromJson({'id': 4, 'title': 'Sample'});
      final total = totalSavings([entry, sample]);
      expect(total, 75000);
      expect(remainingTarget(total), 925000);
      expect(totalSavings([]), 0);
      expect(remainingTarget(0), 1000000);
      expect(remainingTarget(1000000), 0);
      expect(remainingTarget(1100000), 0);
    },
  );

  test('GET seeds five simulated entries once and persists them', () async {
    var requests = 0;
    final store = repository(
      MockClient((request) async {
        requests++;
        expect(request.method, 'GET');
        expect(
          request.url.toString(),
          'https://jsonplaceholder.typicode.com/posts?_limit=5',
        );
        return http.Response(
          jsonEncode([
            for (var id = 1; id <= 5; id++) {'id': id, 'title': 'Sample $id'},
          ]),
          200,
        );
      }),
    );
    final items = await store.load();
    expect(items.map((item) => item.depositAmount), [
      15000,
      30000,
      45000,
      60000,
      75000,
    ]);
    expect(items.every((item) => item.simulated), isTrue);
    expect(
      (await store.load()).map((item) => item.toJson()),
      items.map((item) => item.toJson()),
    );
    expect(requests, 1);
  });

  test(
    'POST sends NIM and location, and keeps repeated server IDs unique',
    () async {
      final store = repository(
        MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/posts');
          expect(jsonDecode(request.body), {
            'title': 'Laptop',
            'depositAmount': 50000,
            'latitude': campusLatitude,
            'longitude': campusLongitude,
            'userId': 1,
            'nim': studentId,
          });
          return http.Response('{"id":101}', 201);
        }),
      );
      final first = await store.add(
        [],
        'Laptop',
        50000,
        campusLatitude,
        campusLongitude,
        true,
      );
      final second = await store.add(
        first,
        'Laptop',
        50000,
        campusLatitude,
        campusLongitude,
        true,
      );
      final reloaded = await store.load();
      expect(second.map((item) => item.id), [102, 101]);
      expect(
        reloaded.map((item) => item.toJson()),
        second.map((item) => item.toJson()),
      );
      expect(reloaded.first.campusFallback, isTrue);
    },
  );

  test('DELETE posts/1 preserves the empty list on restart', () async {
    final store = repository(
      MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(
          request.url.toString(),
          'https://jsonplaceholder.typicode.com/posts/1',
        );
        return http.Response('{}', 200);
      }),
    );
    expect(await store.delete([entry], 1), isEmpty);
    expect(await store.load(), isEmpty);
  });

  Future<void> openSavings(WidgetTester tester) async {
    await tester.runAsync(
      () => file.writeAsString(jsonEncode([entry.toJson()])),
    );
    final store = SavingsRepository(
      localFile: () async => file,
      client: MockClient((_) async => throw StateError('Unexpected HTTP call')),
    );
    addTearDown(store.close);
    await tester.pumpWidget(SavingsApp(repository: store));
    expect(find.text('NIM $studentId'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Start Saving'));
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (find.text('Laptop').evaluate().isNotEmpty) return;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('Laptop'), findsOneWidget);
  }

  testWidgets('Home shows total and NIM; detail and form show entry data', (
    tester,
  ) async {
    await openSavings(tester);
    expect(find.text('Total Savings'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Student Savings Goal #126'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Laptop'));
    await tester.pumpAndSettle();
    expect(find.textContaining('-6.185908, 106.778920'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Deposit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Deposit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter goal title'), findsWidgets);
    expect(find.text('Enter a whole amount greater than 0'), findsOneWidget);
  });

  testWidgets('Summary shows remaining target, language and theme changes', (
    tester,
  ) async {
    await openSavings(tester);
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('Remaining Target · Rp 985,000'), findsOneWidget);
    expect(find.text('Goal Progress · 1.5%'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Switch))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Indonesia').last);
    await tester.pumpAndSettle();
    expect(find.text('Sisa Target · Rp 985.000'), findsOneWidget);
  });
}
