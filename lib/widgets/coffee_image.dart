import 'package:flutter/material.dart';

/// Menampilkan gambar kopi dari asset atau URL.
/// Jika gambar kosong atau gagal dimuat, tampil blok warna dengan ikon cangkir.
class CoffeeImage extends StatelessWidget {
  final String path;
  final Color fallbackColor;
  final double? width, height;
  final BorderRadius borderRadius;

  const CoffeeImage({
    super.key,
    required this.path,
    required this.fallbackColor,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
  });

  Widget _fallback() => Container(
    width: width,
    height: height,
    color: fallbackColor,
    child: const Center(child: Icon(Icons.coffee, color: Colors.white54, size: 32)),
  );

  @override
  Widget build(BuildContext context) {
    Widget img;
    if (path.isEmpty) {
      img = _fallback();
    } else if (path.startsWith('http')) {
      img = Image.network(path,
          width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback());
    } else {
      img = Image.asset(path,
          width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback());
    }
    return ClipRRect(borderRadius: borderRadius, child: img);
  }
}