# Target Tabungan Mahasiswa

Aplikasi Flutter untuk NIM **20240801126** (genap). Target tabungan Rp 1.000.000 dengan tema Deep Purple. Bahasa awal aplikasi adalah English dan dapat diubah ke Indonesia di halaman **Summary**. Switch di AppBar mengubah tema terang atau gelap.

## Identitas mahasiswa

| Identitas | Keterangan |
| --- | --- |
| Nama lengkap | Muhammad Rafi Andaresta Pratama |
| NIM | 20240801126 |
| Kategori NIM | Genap |
| Kelas | K2 |
| Paket soal | Set B |

## Alur aplikasi

1. Onboarding menampilkan NIM dan tombol **Start Saving**.
2. Halaman setoran memakai daftar kartu, menampilkan total dan progres, serta menyediakan tombol hapus pada setiap kartu.
3. Form tambah setoran memvalidasi judul dan nominal positif. Tombol **Ambil Lokasi** menggunakan Geolocator. Jika lokasi perangkat tidak tersedia, aplikasi menandai koordinat Universitas Esa Unggul Kebon Jeruk sebagai lokasi cadangan.
4. Detail setoran menampilkan judul, nominal, dan koordinat jika tersedia.
5. Ringkasan menampilkan persentase target, sisa tabungan, pilihan bahasa, dan profil mahasiswa.

## API dan penyimpanan

Aplikasi memuat `savings.json` di direktori dokumen aplikasi melalui `path_provider`. Pada penggunaan pertama, `GET /posts?_limit=5` mengambil lima contoh dari JSONPlaceholder. Judul berasal dari `title`, nominal menggunakan `id * 15000`, dan kartu menampilkan label **Data simulasi**. Saldo awalnya Rp 225.000. Daftar kosong yang sudah tersimpan tetap kosong setelah aplikasi dibuka ulang.

Form mengirim `POST /posts` dengan judul, nominal, koordinat, `userId: 1`, dan `nim: "20240801126"`. Penghapusan menggunakan `DELETE /posts/{id}`, misalnya `DELETE /posts/1`. JSONPlaceholder mensimulasikan kedua operasi tersebut. Aplikasi menulis perubahan ke JSON lokal setelah respons HTTP berhasil. [Dokumentasi JSONPlaceholder](https://jsonplaceholder.typicode.com/guide/)

[Koordinat kampus cadangan dari Kemendikdasmen](https://referensi.data.kemendikdasmen.go.id/pendidikan/npsn/031033)

## Tangkapan layar aplikasi

Tangkapan layar diambil secara manual. Gambar Detail Setoran diambil dari widget Flutter dengan data contoh.

| Halaman | Mode terang | Mode gelap |
| --- | --- | --- |
| Onboarding (ID) | <img src="release/screenshots/onboarding.png" alt="Onboarding, mode terang, Indonesia" width="250"> | |
| Daftar setoran (ID) | <img src="release/screenshots/setoran.png" alt="Daftar setoran, mode terang, Indonesia" width="250"> | <img src="release/screenshots/setoran-id-dark.png" alt="Daftar setoran, mode gelap, Indonesia" width="250"> |
| Daftar setoran (EN) | <img src="release/screenshots/setoran-en-light.png" alt="Daftar setoran, mode terang, English" width="250"> | <img src="release/screenshots/setoran-en-dark.png" alt="Daftar setoran, mode gelap, English" width="250"> |
| Tambah setoran (EN) | <img src="release/screenshots/form.png" alt="Tambah setoran, mode terang, English" width="250"> | |
| Detail setoran (EN) | <img src="release/screenshots/detail.png" alt="Detail setoran, mode terang, English" width="250"> | |
| Ringkasan (EN) | <img src="release/screenshots/ringkasan-en.png" alt="Ringkasan, mode terang, English" width="250"> | <img src="release/screenshots/ringkasan-en-dark.png" alt="Ringkasan, mode gelap, English" width="250"> |


## Pengujian dan build Android

```sh
flutter pub get
flutter analyze
flutter test --reporter expanded
flutter build apk --release
```

| Tahap | Pemeriksaan otomatis |
| --- | --- |
| 1 | GET lima contoh, nominal simulasi, dan pemuatan ulang dari JSON |
| 2 | Payload POST, NIM, koordinat, dan ID lokal unik |
| 3 | DELETE ID 1 dan daftar kosong setelah pemuatan ulang |
| 4 | Onboarding, koordinat pada detail, dan validasi formulir |
| 5 | Perhitungan progres dan sisa target, pilihan bahasa, serta mode gelap |

Ketujuh skenario lulus dengan hasil **All tests passed!** Tangkapan layar terminal berikut menunjukkan hasil pengujian. [Log pengujian](release/flutter-test.txt)

![Output flutter test yang menampilkan tujuh skenario lulus](release/screenshots/flutter-test.png)

Tes HTTP memakai respons tiruan dan berkas JSON sementara. Tes tampilan memakai Flutter Widget Test. Untuk memeriksa izin dan sensor GPS Android secara langsung, jalankan aplikasi pada emulator atau perangkat Android.

APK release berada di `build/app/outputs/flutter-apk/app-release.apk`. Proyek memakai konfigurasi tanda tangan debug bawaan untuk distribusi APK praktikum.

