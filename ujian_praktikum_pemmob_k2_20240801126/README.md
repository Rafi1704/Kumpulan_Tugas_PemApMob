# Target Tabungan Mahasiswa

Aplikasi Flutter untuk NIM **20240801126** (genap). Target tabungan Rp 1.000.000 dengan tema Deep Purple. Bahasa awal aplikasi adalah English dan dapat diubah ke Indonesia di halaman **Summary**. Switch di AppBar mengubah tema terang atau gelap.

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

Tes HTTP memakai respons tiruan dan berkas JSON sementara. Tes tampilan memakai Flutter Widget Test. Untuk memeriksa izin dan sensor GPS Android secara langsung, jalankan aplikasi pada emulator atau perangkat Android.

APK release berada di `build/app/outputs/flutter-apk/app-release.apk`. Proyek memakai konfigurasi tanda tangan debug bawaan untuk distribusi APK praktikum.

