import 'package:flutter/material.dart';
import '../models/coffee.dart';
import '../theme.dart';
import '../widgets/coffee_card.dart';
import 'detail_screen.dart';
import 'explore_screen.dart';

/// Halaman 1: Beranda (sapaan, kategori, rekomendasi, populer, terbaru).
class HomeScreen extends StatelessWidget {
  final List<Coffee> coffees;
  final String source;
  final VoidCallback onSeeAll;
  final VoidCallback onOpenSettings;
  final Future<void> Function() onRefresh;
  const HomeScreen({
    super.key,
    required this.coffees,
    required this.source,
    required this.onSeeAll,
    required this.onOpenSettings,
    required this.onRefresh,
  });

  static const _cats = {
    'Arabika': Icons.local_cafe,
    'Robusta': Icons.coffee,
    'Liberika': Icons.eco,
    'Excelsa': Icons.grain,
  };

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat Pagi';
    if (h < 15) return 'Selamat Siang';
    if (h < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  /// Mengambil path foto kopi perwakilan untuk tiap kategori
  String? _categoryImage(String category) {
    for (final c in coffees) {
      if (c.category.toLowerCase() == category.toLowerCase() &&
          c.image != null &&
          c.image!.isNotEmpty) {
        return c.image;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (coffees.isEmpty) {
      return const Center(child: Text('Data kopi kosong'));
    }
    final popular = [...coffees]..sort((a, b) => b.rating.compareTo(a.rating));
    final latest = [...coffees]..sort((a, b) => b.year.compareTo(a.year));
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final rec = coffees[dayOfYear % coffees.length];

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 48, 12, 24),
            decoration: const BoxDecoration(
              color: AppTheme.brown,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${_greeting()} ☕',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Kopi apa yang ingin kamu kenal hari ini?',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  Row(children: [
                    const Icon(Icons.cloud_done_outlined, size: 14, color: AppTheme.gold),
                    const SizedBox(width: 4),
                    Text(source,
                        style: const TextStyle(color: AppTheme.gold, fontSize: 12)),
                  ]),
                ]),
              ),
              IconButton(
                tooltip: 'Pengaturan',
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings_outlined, color: Colors.white),
              ),
            ]),
          ),
          _title('Kategori'),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _cats.entries.map((e) {
                final catImg = _categoryImage(e.key);
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ExploreScreen(coffees: coffees, initialCategory: e.key),
                      ),
                    ),
                    child: Column(children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.gold,
                          border: Border.all(color: AppTheme.gold, width: 2),
                        ),
                        child: ClipOval(
                          child: (catImg != null)
                              ? Image.asset(
                            catImg,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Icon(e.value, color: Colors.white),
                          )
                              : Icon(e.value, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(e.key, style: const TextStyle(fontSize: 12)),
                    ]),
                  ),
                );
              }).toList(),
            ),
          ),
          _title('Rekomendasi Hari Ini'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(coffee: rec)),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Color(rec.colorValue),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 52,
                      height: 52,
                      color: Colors.white12,
                      child: (rec.image != null && rec.image!.isNotEmpty)
                          ? Image.asset(
                        rec.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.auto_awesome,
                            color: Colors.white70,
                            size: 30),
                      )
                          : const Icon(Icons.auto_awesome,
                          color: Colors.white70, size: 30),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(rec.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                      const SizedBox(height: 2),
                      Text(rec.flavor.join(' • '),
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right, color:  Colors.white),
                ]),
              ),
            ),
          ),
          _title('Kopi Populer'),
          SizedBox(
            height: 155,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: popular.length < 4 ? popular.length : 4,
              itemBuilder: (_, i) {
                final c = popular[i];
                final hasImg = c.image != null && c.image!.isNotEmpty;
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DetailScreen(coffee: c)),
                  ),
                  child: Container(
                    width: 200,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Color(c.colorValue),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (hasImg)
                          Image.asset(
                            c.image!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                        if (hasImg)
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black12,
                                  Colors.transparent,
                                  Colors.black87,
                                ],
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: hasImg
                                ? MainAxisAlignment.end
                                : MainAxisAlignment.spaceBetween,
                            children: [
                              if (!hasImg)
                                const Icon(Icons.coffee, color: Colors.white54, size: 36),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                  const SizedBox(height: 2),
                                  Text('⭐ ${c.rating} • ${c.roast}',
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _title('Kopi Terbaru'),
            TextButton(onPressed: onSeeAll, child: const Text('Lihat semua')),
          ]),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
                children: latest.take(3).map((c) => CoffeeCard(coffee: c)).toList()),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _title(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
    child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  );
}