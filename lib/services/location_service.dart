import 'dart:async';
import 'package:geolocator/geolocator.dart';

enum LocStatus { ok, serviceOff, denied, deniedForever, error }

class LocationResult {
  final Position? position;
  final LocStatus status;
  const LocationResult(this.position, this.status);

  String get message {
    switch (status) {
      case LocStatus.ok:
        return '';
      case LocStatus.serviceOff:
        return 'Layanan lokasi (GPS) belum aktif.';
      case LocStatus.denied:
        return 'Izin lokasi ditolak. Izin dibutuhkan untuk mencari kedai terdekat.';
      case LocStatus.deniedForever:
        return 'Izin lokasi diblokir. Aktifkan lewat pengaturan aplikasi.';
      case LocStatus.error:
        return 'Gagal mendapatkan lokasi. Coba lagi.';
    }
  }
}

/// Mengambil lokasi pengguna dengan 3 lapis fallback agar andal di HP maupun emulator.
class LocationService {
  static Future<LocationResult> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult(null, LocStatus.serviceOff);
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied) {
      return const LocationResult(null, LocStatus.denied);
    }
    if (perm == LocationPermission.deniedForever) {
      return const LocationResult(null, LocStatus.deniedForever);
    }

    // Cara 1: Ambil lokasi terkini dengan batas waktu 8 detik
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return LocationResult(pos, LocStatus.ok);
    } catch (_) {
      // Lanjut ke cara 2 jika gagal / timeout
    }

    // Cara 2: Ambil lokasi terakhir yang tersimpan di cache sistem perangkat/emulator
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return LocationResult(last, LocStatus.ok);
      }
    } catch (_) {
      // Lanjut ke cara 3
    }

    // Cara 3: Dengarkan aliran sinyal GPS (stream) selama 6 detik untuk menangkap titik pertama
    try {
      final streamed = await Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      ).first.timeout(const Duration(seconds: 6));
      return LocationResult(streamed, LocStatus.ok);
    } catch (_) {
      return const LocationResult(null, LocStatus.error);
    }
  }
}