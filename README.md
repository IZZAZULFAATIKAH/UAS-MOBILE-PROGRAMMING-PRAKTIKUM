# KopiNusa — Katalog Kopi Nusantara & Pencari Kedai Terdekat

Aplikasi mobile berbasis **Flutter** untuk menjelajahi katalog biji kopi khas Nusantara, melihat panduan penyeduhan, menyimpan kopi favorit, serta menemukan kedai kopi terdekat secara *real-time*. Proyek ini dikembangkan untuk memenuhi tugas Ujian Akhir Semester (UAS) Praktikum Pemrograman Mobile.

## Fitur Utama
- **Katalog Kopi Nusantara (Online API & Offline Cache):** Mengambil 12 data kopi Nusantara secara dinamis dari REST API (GitHub Raw JSON) dengan dukungan pencarian, filter pulau/asal, pengurutan harga (*Harga termurah*), serta penyimpanan *cache* lokal (`SharedPreferences`) agar tetap dapat diakses saat offline.
- **Detail Kopi & Panduan Seduh:** Informasi lengkap profil rasa, ketinggian tanam, proses pascapanen, harga, serta panduan rasio, suhu air, dan waktu penyeduhan.
- **Daftar Favorit:** Menyimpan kopi pilihan secara permanen di penyimpanan lokal perangkat.
- **Kedai Kopi Terdekat (GPS + Overpass API):** Mendeteksi koordinat GPS pengguna menggunakan mekanisme 3 lapis *fallback* (`Geolocator`) dan mencari kafe/kedai kopi di sekitar pengguna melalui **Overpass API (OpenStreetMap)** lengkap dengan pengaturan radius pencarian dan jarak ke lokasi.
- **Mode Gelap/Terang & Pengingat Harian:** Mendukung pergantian tema (*Dark/Light Mode*) yang tersimpan permanen serta notifikasi pengingat ngopi harian.

## Teknologi yang Digunakan
- **Framework:** Flutter (Dart)
- **State & Storage:** `shared_preferences` (Cache JSON, Favorit, Tema, Jadwal Notifikasi)
- **Networking & API:** `http` (GitHub Raw JSON & Overpass API OpenStreetMap)
- **Lokasi & Notifikasi:** `geolocator`, `flutter_local_notifications`, `timezone`

## Cara Menjalankan Proyek
1. Pastikan **Flutter SDK** sudah terpasang di komputer.
2. Clone repositori ini:
   ```bash
   git clone [https://github.com/IZZAZULFAATIKAH/UAS-MOBILE-PROGRAMMING-PRAKTIKUM.git](https://github.com/IZZAZULFAATIKAH/UAS-MOBILE-PROGRAMMING-PRAKTIKUM.git)