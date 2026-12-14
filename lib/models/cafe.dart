/// Kedai / toko kopi hasil pencarian lokasi (OpenStreetMap).
class Cafe {
  final String name;
  final double lat, lon;
  final double distance; // meter dari posisi pengguna
  final String? address;
  final bool isShop; // true = toko biji kopi, false = kafe

  const Cafe({
    required this.name,
    required this.lat,
    required this.lon,
    required this.distance,
    this.address,
    this.isShop = false,
  });

  String get typeLabel => isShop ? 'Toko kopi' : 'Kafe';

  String get distanceLabel => distance < 1000
      ? '${distance.round()} m'
      : '${(distance / 1000).toStringAsFixed(1)} km';
}
