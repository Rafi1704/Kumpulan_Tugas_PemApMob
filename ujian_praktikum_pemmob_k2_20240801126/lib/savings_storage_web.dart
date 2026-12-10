import 'package:web/web.dart';

const _storageKey = 'savings-20240801126';

String? readSavings() => window.localStorage.getItem(_storageKey);

void writeSavings(String contents) =>
    window.localStorage.setItem(_storageKey, contents);
