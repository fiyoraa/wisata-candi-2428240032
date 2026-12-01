# Wisata Candi

Aplikasi mobile berbasis Flutter untuk menampilkan informasi candi-candi di Indonesia.

## Fitur Utama
- **Home**: Menampilkan daftar candi dalam tampilan *grid*.
- **Search**: Mencari candi berdasarkan nama beserta tombol hapus pencarian.
- **Detail Candi**: Menampilkan informasi lokasi, tahun dibangun, tipe, deskripsi, galeri foto, dan tombol favorit.
- **Favorite**: Menyimpan dan menampilkan daftar candi favorit pengguna menggunakan `SharedPreferences`.
- **Sign Up & Sign In**: Pendaftaran akun dengan validasi kata sandi serta autentikasi pengguna menggunakan enkripsi **AES** (`encrypt`).
- **Profile**: Menampilkan data pengguna yang sedang masuk dan jumlah candi favorit.

## Cara Menjalankan Proyek

1. Unduh dependensi *package*:
   ```bash
   flutter pub get
   ```
2. Jalankan aplikasi:
   ```bash
   flutter run
   ```
