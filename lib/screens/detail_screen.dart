import 'package:flutter/material.dart';
import '../models/coffee.dart';
import '../services/app_state.dart';
import '../theme.dart';
import 'brew_screen.dart';

/// Halaman 3: detail informasi satu kopi.
class DetailScreen extends StatelessWidget {
  final Coffee coffee;
  const DetailScreen({super.key, required this.coffee});

  @override
  Widget build(BuildContext context) {
    final c = coffee;
    final img = c.image;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          // Header foto / berwarna + tombol kembali & favorit
          Stack(children: [
            Container(
              height: 250,
              width: double.infinity,
              color: Color(c.colorValue),
              child: (img != null && img.isNotEmpty)
                  ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    img,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.coffee, size: 90, color: Colors.white38),
                    ),
                  ),
                  // Lapisan gelap halus agar teks kategori tetap kontras
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black45,
                          Colors.transparent,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 36,
                    left: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        c.category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              )
                  : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.coffee, size: 90, color: Colors.white38),
                  const SizedBox(height: 8),
                  Text(
                    c.category.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white70, letterSpacing: 3),
                  ),
                ],
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  CircleAvatar(
                    backgroundColor: Colors.black38,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: AppState.instance,
                    builder: (context, _) {
                      final fav = AppState.instance.isFavorite(c.id);
                      return CircleAvatar(
                        backgroundColor: Colors.black38,
                        child: IconButton(
                          icon: Icon(
                            fav ? Icons.favorite : Icons.favorite_border,
                            color: fav ? Colors.redAccent : Colors.white,
                          ),
                          onPressed: () {
                            AppState.instance.toggleFavorite(c.id);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(
                                content: Text(fav
                                    ? 'Dihapus dari Favorit'
                                    : 'Ditambahkan ke Favorit'),
                                duration: const Duration(seconds: 1),
                              ));
                          },
                        ),
                      );
                    },
                  ),
                ]),
              ),
            ),
          ]),
          // Konten
          Transform.translate(
            offset: const Offset(0, -24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text(c.origin, style: TextStyle(color: context.subtleText)),
                const SizedBox(height: 12),
                Wrap(
                    spacing: 8,
                    children: c.flavor.map((f) => Chip(label: Text(f))).toList()),
                const SizedBox(height: 8),
                Card(
                  color: context.cardBg,
                  surfaceTintColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(children: [
                      _row('Kategori', c.category),
                      _row('Sangrai', c.roast),
                      _row('Ketinggian', c.altitude),
                      _row('Rating', '⭐ ${c.rating}'),
                      _row('Harga/250g', 'Rp ${c.price}'),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Tentang',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(c.description, style: const TextStyle(height: 1.5)),
                const SizedBox(height: 16),
                const Text('Tips Seduh',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(c.tips, style: const TextStyle(height: 1.5)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BrewScreen()),
                    ),
                    icon: const Icon(Icons.timer),
                    label: const Text('Mulai Timer Seduh'),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      SizedBox(
          width: 110,
          child: Text(k, style: const TextStyle(fontWeight: FontWeight.w600))),
      const Text(': '),
      Expanded(child: Text(v)),
    ]),
  );
}