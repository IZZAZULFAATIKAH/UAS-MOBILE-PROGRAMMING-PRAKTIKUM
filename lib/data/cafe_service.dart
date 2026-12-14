import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/cafe.dart';

/// Mencari kafe & toko kopi di sekitar koordinat memakai
/// Overpass API (OpenStreetMap) - gratis, tanpa API key.
class CafeService {
  static const _endpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
    'https://overpass.private.coffee/api/interpreter',
    'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
  ];

  Future<List<Cafe>> nearby(double lat, double lon, int radius) async {
    final query = '[out:json][timeout:15];('
        'nwr["amenity"="cafe"](around:$radius,$lat,$lon);'
        'nwr["shop"="coffee"](around:$radius,$lat,$lon);'
        ');out center 60;';

    Object? lastError;
    for (int attempt = 0; attempt < 2; attempt++) {
      for (final url in _endpoints) {
        try {
          final res = await http.post(
            Uri.parse(url),
            headers: {
              'User-Agent': 'KopiNusa/2.0 (UAS Mobile Programming)',
              'Accept': 'application/json',
            },
            body: {'data': query},
          ).timeout(const Duration(seconds: 12));

          if (res.statusCode != 200) {
            lastError = 'HTTP ${res.statusCode}';
            continue;
          }

          final data = json.decode(utf8.decode(res.bodyBytes));
          final elements = (data['elements'] as List<dynamic>?) ?? [];
          final result = <Cafe>[];
          for (final e in elements) {
            final tags = (e['tags'] as Map<String, dynamic>?) ?? {};
            final name = tags['name'] as String?;
            if (name == null || name.trim().isEmpty) continue;
            final center = e['center'] as Map<String, dynamic>?;
            final cLat = ((e['lat'] ?? center?['lat']) as num?)?.toDouble();
            final cLon = ((e['lon'] ?? center?['lon']) as num?)?.toDouble();
            if (cLat == null || cLon == null) continue;
            result.add(Cafe(
              name: name,
              lat: cLat,
              lon: cLon,
              distance: Geolocator.distanceBetween(lat, lon, cLat, cLon),
              address: _address(tags),
              isShop: tags['shop'] == 'coffee',
            ));
          }
          result.sort((a, b) => a.distance.compareTo(b.distance));
          return result;
        } catch (e) {
          lastError = e;
        }
      }
      await Future.delayed(const Duration(seconds: 1));
    }
    throw Exception('Semua server Overpass sibuk: $lastError');
  }

  String? _address(Map<String, dynamic> t) {
    final parts = <String>[
      if (t['addr:street'] != null)
        '${t['addr:street']}${t['addr:housenumber'] != null ? ' ${t['addr:housenumber']}' : ''}',
      if (t['addr:suburb'] != null) t['addr:suburb'] as String,
      if (t['addr:city'] != null) t['addr:city'] as String,
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }
}