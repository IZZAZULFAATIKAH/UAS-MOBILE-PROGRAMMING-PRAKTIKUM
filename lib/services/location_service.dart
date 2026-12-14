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

/// Mengambil lokasi pengguna saat ini, lengkap dengan penanganan izin.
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
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult(pos, LocStatus.ok);
    } catch (_) {
      return const LocationResult(null, LocStatus.error);
    }
  }
}
