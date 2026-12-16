# CashFlowy

CashFlowy adalah aplikasi mobile untuk mencatat pemasukan dan pengeluaran pribadi beserta foto bukti transaksinya. Aplikasi ditujukan untuk mahasiswa dan anak muda, menyimpan seluruh data di perangkat, serta dapat digunakan tanpa login dan koneksi internet.

Project ini dikembangkan untuk Ujian Akhir Semester (UAS) mata kuliah Pemrograman Multiplatform sebagai lanjutan dari aplikasi UTS.

## Fitur Utama (UTS)

- **Dashboard ringkasan:** menampilkan total saldo, pemasukan, dan pengeluaran dari seluruh transaksi.
- **Pencatatan transaksi:** menyimpan jenis, nominal, kategori, dan catatan.
- **Riwayat transaksi:** menampilkan transaksi terbaru di urutan atas. Geser item untuk menghapus.
- **Nama pengguna:** mengubah nama sapaan di dashboard.
- **Mode terang dan gelap:** mengingat tema terakhir yang dipilih.

## Fitur Tambahan (UAS)

- **Foto dari kamera:** memotret bukti transaksi langsung dari form.
- **Foto dari galeri:** memilih gambar bukti yang sudah ada di perangkat.
- **Penanganan izin kamera:** menampilkan pesan saat izin ditolak dan mengarahkan ke pengaturan saat izin ditolak permanen.
- **Preview foto:** menampilkan foto pada form sebelum transaksi disimpan.
- **Bukti pada Riwayat:** menampilkan thumbnail, ikon struk, dan dialog detail berisi foto.
- **Jumlah bukti transaksi:** ditampilkan pada dashboard.
- **Pengaturan preview struk:** menampilkan atau menyembunyikan thumbnail pada Riwayat.

## Teknologi dan Package

Aplikasi dibuat dengan Flutter 3.35.7 dan Dart (SDK minimal 3.9.2).

| Package | Fungsi |
| --- | --- |
| sqflite | Menyimpan transaksi dan lokasi foto di SQLite |
| shared_preferences | Menyimpan nama, tema, dan opsi preview struk |
| path | Menyusun lokasi basis data dan nama berkas |
| intl | Memformat Rupiah dan tanggal |
| image_picker | Mengambil foto dari kamera atau galeri (UAS) |
| permission_handler | Meminta dan memeriksa izin kamera (UAS) |
| path_provider | Mendapatkan direktori penyimpanan foto (UAS) |

## Struktur Folder

```text
lib/
|-- main.dart
|-- database/db_helper.dart
|-- models/transaction_model.dart
|-- screens/
|   |-- dashboard_screen.dart
|   |-- history_screen.dart
|   |-- input_screen.dart
|   `-- settings_screen.dart
`-- utils/shared_prefs_helper.dart
```

## Menjalankan Aplikasi

Siapkan Flutter SDK dan perangkat Android minimal versi 7.0 (API 24).

1. Clone repositori ini, lalu masuk ke folder project.

   ```bash
   git clone https://github.com/munazahrah/Aplikasi-CashFlowy---UAS-Multiplatform-Programming.git
   cd cashflowy
   ```

2. Unduh package.

   ```bash
   flutter pub get
   ```

3. Hubungkan perangkat atau nyalakan emulator, lalu jalankan aplikasi.

   ```bash
   flutter run
   ```

## Pengembang

- Nama: Siti Munawaroh Yusminnu Zahrah
- NIM: 230605110198
- Jurusan Teknik Informatika, UIN Maulana Malik Ibrahim Malang
