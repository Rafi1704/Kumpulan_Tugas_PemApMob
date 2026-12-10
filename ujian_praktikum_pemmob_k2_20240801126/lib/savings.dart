import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'savings_storage_stub.dart'
    if (dart.library.js_interop) 'savings_storage_web.dart'
    as browser;

const studentId = '20240801126';
const targetAmount = 1000000;
const campusLatitude = -6.1859083;
const campusLongitude = 106.77892;

int totalSavings(Iterable<SavingEntry> entries) =>
    entries.fold(0, (total, entry) => total + entry.depositAmount);

int remainingTarget(int total) => math.max(0, targetAmount - total);

class SavingEntry {
  const SavingEntry({
    required this.id,
    required this.goalTitle,
    required this.depositAmount,
    required this.latitude,
    required this.longitude,
    this.simulated = false,
    this.campusFallback = false,
  });

  final int id;
  final String goalTitle;
  final int depositAmount;
  final double latitude;
  final double longitude;
  final bool simulated;
  final bool campusFallback;

  factory SavingEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final amount = json['depositAmount'] as int?;
    return SavingEntry(
      id: id,
      goalTitle: (json['goalTitle'] ?? json['title']) as String,
      depositAmount: amount ?? id * 15000,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      simulated: json['simulated'] as bool? ?? (amount == null),
      campusFallback: json['campusFallback'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'goalTitle': goalTitle,
    'depositAmount': depositAmount,
    'latitude': latitude,
    'longitude': longitude,
    'simulated': simulated,
    'campusFallback': campusFallback,
  };
}

class SavingsRepository {
  SavingsRepository({http.Client? client, Future<File> Function()? localFile})
    : _client = client ?? http.Client(),
      _localFile = localFile ?? _documentsFile;

  final http.Client _client;
  final Future<File> Function() _localFile;
  static final _posts = Uri.https('jsonplaceholder.typicode.com', '/posts');
  static const _timeout = Duration(seconds: 12);

  static Future<File> _documentsFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/savings.json');
  }

  Future<String?> _readStoredSavings() async {
    if (kIsWeb) return browser.readSavings();
    final file = await _localFile();
    return await file.exists() ? file.readAsString() : null;
  }

  Future<List<SavingEntry>> load() async {
    final contents = await _readStoredSavings();
    if (contents != null && contents.trim().isNotEmpty) {
      // An explicit empty list means the user deleted every deposit.
      return (jsonDecode(contents) as List<dynamic>)
          .map((item) => SavingEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    final response = await _client
        .get(_posts.replace(queryParameters: {'_limit': '5'}))
        .timeout(_timeout);
    _checkResponse(response);
    final entries = (jsonDecode(response.body) as List<dynamic>)
        .map((item) => SavingEntry.fromJson(item as Map<String, dynamic>))
        .toList();
    await _persist(entries);
    return entries;
  }

  Future<List<SavingEntry>> add(
    List<SavingEntry> entries,
    String title,
    int amount,
    double latitude,
    double longitude,
    bool campusFallback,
  ) async {
    final response = await _client
        .post(
          _posts,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({
            'title': title,
            'depositAmount': amount,
            'latitude': latitude,
            'longitude': longitude,
            'userId': 1,
            'nim': studentId,
          }),
        )
        .timeout(_timeout);
    _checkResponse(response);

    // JSONPlaceholder returns the same ID for every POST.
    var id = (jsonDecode(response.body) as Map<String, dynamic>)['id'] as int;
    while (entries.any((entry) => entry.id == id)) {
      id++;
    }
    final updated = [
      SavingEntry(
        id: id,
        goalTitle: title,
        depositAmount: amount,
        latitude: latitude,
        longitude: longitude,
        campusFallback: campusFallback,
      ),
      ...entries,
    ];
    await _persist(updated);
    return updated;
  }

  Future<List<SavingEntry>> delete(List<SavingEntry> entries, int id) async {
    final response = await _client
        .delete(_posts.replace(path: '${_posts.path}/$id'))
        .timeout(_timeout);
    _checkResponse(response);
    final updated = entries.where((entry) => entry.id != id).toList();
    await _persist(updated);
    return updated;
  }

  Future<void> _persist(List<SavingEntry> entries) async {
    final contents = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );
    if (kIsWeb) {
      browser.writeSavings(contents);
      return;
    }
    final file = await _localFile();
    final staging = File('${file.path}.tmp');
    await staging.writeAsString(contents, flush: true);
    await staging.rename(file.path);
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('HTTP ${response.statusCode}');
    }
  }

  void close() => _client.close();
}
