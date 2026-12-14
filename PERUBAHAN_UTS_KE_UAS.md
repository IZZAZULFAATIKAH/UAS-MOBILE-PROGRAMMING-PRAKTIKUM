# Perubahan KopiNusa dari UTS ke UAS

Bahan untuk bab baru di laporan: **"Pengembangan dari UTS ke UAS"**.

## 1. Ringkasan

| Aspek | UTS (v1.0) | UAS (v2.0) |
|---|---|---|
| Sumber data | File JSON lokal (`assets`) | **API (HTTP)** + cache offline + data bawaan sebagai cadangan |
| Jumlah halaman | 3 (Beranda, Jelajah, Detail) | **7** (+ Kedai Terdekat, Favorit, Timer Seduh, Pengaturan) |
| Lokasi | Tidak ada | **GPS dinamis**: kedai/toko kopi terdekat berdasarkan lokasi pengguna |
| Notifikasi | Tidak ada | **Timer seduh selesai** dan **pengingat ngopi harian** (jam bisa diatur) |
| Favorit | Hanya ikon, hilang saat ditutup | **Tersimpan permanen** (SharedPreferences) + halaman Favorit |
| Tampilan | Terang saja | **Mode terang/gelap**, disimpan permanen |
| Jelajah | Cari + filter kategori | + **pengurutan** (rating, harga, terbaru, nama) + tarik untuk muat ulang |
| Beranda | Sapaan tetap | Sapaan **dinamis menurut jam**, **Rekomendasi Hari Ini**, label sumber data |
| Navigasi | 2 tab | **5 tab** + halaman Pengaturan |

## 2. Fitur dan halaman baru

1. **Data dinamis (API)** - `CoffeeRepository` mengambil JSON dari server. Jika gagal, memakai cache terakhir; jika belum ada cache, memakai `assets/data/coffees.json`. Tarik layar ke bawah (Beranda/Jelajah) atau tombol *Muat ulang* di Pengaturan untuk memperbarui.
2. **Kedai Terdekat** - mengambil koordinat GPS (`geolocator`), lalu mencari kafe dan toko kopi di sekitar lewat Overpass API (OpenStreetMap). Hasil diurutkan menurut jarak, radius 1/2/5 km, dan ketuk kartu untuk membuka rute di aplikasi peta. Menangani kondisi GPS mati, izin ditolak, dan izin diblokir.
3. **Timer Seduh** - pilih metode (V60, French Press, Espresso, Aeropress, Tubruk), waktu dapat disesuaikan ±15 detik, hitung mundur dengan indikator lingkaran. Saat selesai muncul notifikasi, termasuk bila aplikasi sedang di latar belakang.
4. **Favorit** - tombol hati di Detail; daftar di tab Favorit; geser ke kiri untuk menghapus.
5. **Pengaturan** - mode gelap, pengingat ngopi harian + pemilih jam, notifikasi uji coba, info sumber data dan waktu pembaruan, tentang aplikasi.

## 3. Perubahan struktur program

```
lib/
├── main.dart                      (diubah: init notifikasi, state, tema gelap)
├── theme.dart                     (BARU)
├── data/
│   ├── coffee_repository.dart     (diubah: API -> cache -> lokal)
│   └── cafe_service.dart          (BARU: Overpass API)
├── models/
│   ├── coffee.dart                (diubah: parser lebih toleran untuk API)
│   └── cafe.dart                  (BARU)
├── services/                      (BARU)
│   ├── app_state.dart             (favorit, tema, pengingat - permanen)
│   ├── location_service.dart      (GPS + izin)
│   └── notification_service.dart  (notifikasi lokal)
├── widgets/coffee_card.dart       (diubah: tema gelap, penanda favorit)
└── screens/
    ├── main_shell.dart            (diubah: 5 tab, pemuat data)
    ├── home_screen.dart           (diubah)
    ├── explore_screen.dart        (diubah: sorting, refresh)
    ├── detail_screen.dart         (diubah: favorit permanen, tombol timer)
    ├── nearby_screen.dart         (BARU)
    ├── favorites_screen.dart      (BARU)
    ├── brew_screen.dart           (BARU)
    └── settings_screen.dart       (BARU)
```

## 4. Paket tambahan (pubspec.yaml)

| Paket | Fungsi |
|---|---|
| `http` | Permintaan ke API data kopi dan Overpass |
| `shared_preferences` | Menyimpan favorit, tema, pengingat, dan cache data |
| `geolocator` | Mengambil lokasi dan mengelola izin lokasi |
| `url_launcher` | Membuka lokasi kedai di aplikasi peta |
| `flutter_local_notifications` + `timezone` | Notifikasi langsung dan terjadwal |

## 5. Perubahan konfigurasi Android

- `AndroidManifest.xml`: izin `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`; receiver notifikasi terjadwal; `queries` untuk membuka tautan; nama aplikasi menjadi *KopiNusa*.
- `build.gradle.kts`: `isCoreLibraryDesugaringEnabled = true` dan dependensi `desugar_jdk_libs`.

## 6. Pengujian yang disarankan (isi hasilnya di laporan)

| Skenario | Hasil yang diharapkan |
|---|---|
| Internet aktif, URL API benar | Beranda menampilkan "Data online (API)" |
| Matikan internet lalu buka ulang | "Data tersimpan (offline)" |
| Hapus data aplikasi + internet mati | "Data bawaan aplikasi" |
| Kedai: izin lokasi ditolak | Pesan + tombol coba lagi / buka pengaturan |
| Kedai: GPS mati | Pesan + tombol buka pengaturan lokasi |
| Kedai: ganti radius | Daftar diperbarui sesuai jarak |
| Timer seduh sampai habis | Notifikasi "Kopimu siap!" |
| Pengingat harian aktif | Notifikasi muncul pada jam yang dipilih |
| Tutup & buka ulang aplikasi | Favorit dan mode gelap tetap tersimpan |

## 7. Keterbatasan dan pengembangan lanjutan

- Notifikasi terjadwal memakai mode *inexact*, sehingga bisa tertunda beberapa menit saat HP dalam mode hemat daya; notifikasi langsung saat timer selesai di dalam aplikasi tetap tepat waktu.
- Zona waktu pengingat dibuat tetap WIB (Asia/Jakarta).
- Data kedai berasal dari OpenStreetMap sehingga kelengkapannya bergantung kontribusi pengguna di daerah tersebut.
- Pengembangan lanjutan: foto kopi asli, backend sendiri (mis. Laravel/Firebase), login pengguna, dan rating dari pengguna.
