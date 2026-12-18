# KopiNusa — Ensiklopedia Kopi Nusantara

Aplikasi mobile berbasis **Flutter** untuk mengenal ragam kopi Nusantara, menemukan kedai kopi terdekat, dan membantu menyeduh kopi dengan timer. Proyek ini dikembangkan untuk Ujian Akhir Semester (UAS) Mobile Programming sebagai kelanjutan dari proyek UTS.

**Pengembang:** Izza Zulfa Atikah (NIM 240605110019, TI-F) — UIN Maulana Malik Ibrahim Malang

## Fitur Utama
- **Data kopi dari API:** Data diambil dari file JSON di GitHub. Jika gagal, aplikasi memakai cache terakhir (`SharedPreferences`), lalu data bawaan di `assets`, sehingga tetap bisa dipakai tanpa internet. Penanda sumber data (online, offline, bawaan) tampil di Beranda.
- **Beranda dan Jelajah:** Sapaan sesuai waktu, rekomendasi hari ini, kopi populer dan terbaru, pencarian nama, filter kategori (Arabika, Robusta, Liberika, Excelsa), serta empat pilihan urutan (rating, harga termurah, terbaru, nama A-Z).
- **Detail kopi:** Foto, asal, cita rasa, tingkat sangrai, ketinggian, rating, harga, deskripsi, dan tips seduh.
- **Favorit:** Kopi favorit tersimpan permanen di perangkat dan bisa dihapus dengan menggeser kartu.
- **Kedai Terdekat:** Mengambil lokasi GPS dengan tiga lapis cadangan (`geolocator`), lalu mencari kafe dan toko kopi lewat **Overpass API (OpenStreetMap)** dengan radius 1, 2, atau 5 km. Hasil diurutkan menurut jarak, dan kartu kedai membuka lokasinya di aplikasi peta.
- **Timer Seduh:** Lima metode (V60, French Press, Espresso, Aeropress, Tubruk) dengan hitung mundur dan notifikasi saat selesai.
- **Pengaturan:** Mode gelap/terang yang tersimpan permanen, pengingat ngopi harian dengan jam pilihan, dan tombol muat ulang data.

## Teknologi
- **Framework:** Flutter (Dart), Material 3
- **Jaringan:** `http` (file JSON di GitHub dan Overpass API)
- **Penyimpanan lokal:** `shared_preferences` (favorit, tema, pengingat, cache data)
- **Lokasi dan notifikasi:** `geolocator`, `url_launcher`, `flutter_local_notifications`, `timezone`

## Struktur Singkat
```
lib/
├── main.dart, theme.dart
├── data/       coffee_repository.dart, cafe_service.dart
├── models/     coffee.dart, cafe.dart
├── services/   app_state.dart, location_service.dart, notification_service.dart
├── widgets/    coffee_card.dart, coffee_image.dart
└── screens/    main_shell, home, explore, detail, nearby, favorites, brew, settings
assets/
├── data/coffees.json   (data bawaan sekaligus sumber API)
└── images/             (foto kopi)
```

## Cara Menjalankan
1. Pastikan **Flutter SDK** dan **Android Studio** (atau perangkat Android) sudah siap.
2. Clone repositori ini:
   ```bash
   git clone https://github.com/IZZAZULFAATIKAH/UAS-MOBILE-PROGRAMMING-PRAKTIKUM.git
   cd UAS-MOBILE-PROGRAMMING-PRAKTIKUM
   ```
3. Ambil dependensi dan jalankan:
   ```bash
   flutter pub get
   flutter run
   ```
4. Saat dibuka, izinkan akses **lokasi** dan **notifikasi** agar fitur Kedai Terdekat dan pengingat dapat bekerja.

> Catatan: fitur Kedai Terdekat membutuhkan internet dan GPS. GPS pada emulator sering tidak terbaca, sehingga fitur ini paling baik diuji di HP Android asli.