// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Target Tabungan Mahasiswa';

  @override
  String get start => 'Mulai Menabung';

  @override
  String get deposits => 'Setoran';

  @override
  String get addDeposit => 'Tambah Setoran';

  @override
  String get summary => 'Ringkasan';

  @override
  String get detail => 'Detail Setoran';

  @override
  String get delete => 'Hapus';

  @override
  String get totalSavings => 'Total Tabungan';

  @override
  String get goalTitle => 'Judul Target';

  @override
  String get depositAmount => 'Nominal Setoran';

  @override
  String get remainingTarget => 'Sisa Target';

  @override
  String get location => 'Lokasi';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get enterGoalTitle => 'Masukkan judul target';

  @override
  String get amountError => 'Masukkan nominal bulat lebih dari 0';

  @override
  String get getLocation => 'Ambil Lokasi';

  @override
  String get campusLocation => 'Lokasi cadangan kampus';

  @override
  String get deviceLocation => 'Lokasi perangkat';

  @override
  String get simulation => 'Data simulasi';

  @override
  String get noLocation => 'Koordinat tidak tersedia';

  @override
  String get save => 'Simpan Setoran';

  @override
  String get saved => 'Setoran disimpan';

  @override
  String get deleted => 'Setoran dihapus';

  @override
  String get loadError =>
      'Gagal memuat setoran. Periksa koneksi dan coba lagi.';

  @override
  String get saveError => 'Gagal menyimpan setoran. Coba lagi.';

  @override
  String get deleteError => 'Gagal menghapus setoran. Coba lagi.';

  @override
  String get retry => 'Coba Lagi';

  @override
  String get cancel => 'Batal';

  @override
  String get deletePrompt => 'Hapus setoran ini?';

  @override
  String get empty => 'Belum ada setoran';

  @override
  String get target => 'Target Tabungan';

  @override
  String get profile => 'Profil Mahasiswa';

  @override
  String get language => 'Bahasa';

  @override
  String get progress => 'Pencapaian Target';

  @override
  String get settings => 'Pengaturan';

  @override
  String get locationRequired => 'Ambil lokasi sebelum menyimpan';
}
