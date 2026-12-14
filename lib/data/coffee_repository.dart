import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/coffee.dart';

/// Asal data yang sedang ditampilkan.
enum DataSource { online, cache, local }

class CoffeeResult {
  final List<Coffee> coffees;
  final DataSource source;
  final DateTime? fetchedAt;
  const CoffeeResult(this.coffees, this.source, [this.fetchedAt]);

  String get label {
    switch (source) {
      case DataSource.online:
        return 'Data online (API)';
      case DataSource.cache:
        return 'Data tersimpan (offline)';
      case DataSource.local:
        return 'Data bawaan aplikasi';
    }
  }
}

/// Sumber data tunggal aplikasi (UAS: sudah dinamis lewat API).
///
/// Urutan: 1) ambil dari server  2) jika gagal, pakai cache terakhir
/// 3) jika belum ada cache, pakai data bawaan assets/data/coffees.json.
/// Halaman tidak perlu tahu dari mana data berasal.
class CoffeeRepository {
  /// GANTI dengan URL file coffees.json milik Anda
  /// (mis. raw GitHub repo, GitHub Pages, atau backend sendiri).
  static const apiUrl =
      'https://raw.githubusercontent.com/IZZAZULFAATIKAH/UTS-MOBILEPROGRAMMING-PRAKTIKUM/main/coffees.json';

  static const _cacheKey = 'coffee_cache';
  static const _timeKey = 'coffee_cache_time';

  Future<CoffeeResult> fetchAll() async {
    final prefs = await SharedPreferences.getInstance();

    // 1) Online
    try {
      final res = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final body = utf8.decode(res.bodyBytes);
        final list = _parse(body); // lempar error jika format salah
        final now = DateTime.now();
        await prefs.setString(_cacheKey, body);
        await prefs.setString(_timeKey, now.toIso8601String());
        return CoffeeResult(list, DataSource.online, now);
      }
    } catch (_) {
      // lanjut ke cache
    }

    // 2) Cache
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      try {
        final t = DateTime.tryParse(prefs.getString(_timeKey) ?? '');
        return CoffeeResult(_parse(cached), DataSource.cache, t);
      } catch (_) {}
    }

    // 3) Data bawaan
    final raw = await rootBundle.loadString('assets/data/coffees.json');
    return CoffeeResult(_parse(raw), DataSource.local);
  }

  /// Menerima array langsung, atau objek {"data": [...]}.
  List<Coffee> _parse(String body) {
    final decoded = json.decode(body);
    final list = decoded is Map ? decoded['data'] as List<dynamic> : decoded as List<dynamic>;
    return list.map((e) => Coffee.fromJson(e as Map<String, dynamic>)).toList();
  }
}
