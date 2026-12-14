import 'package:flutter/material.dart';
import '../models/coffee.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/coffee_card.dart';

/// Halaman Favorit: kopi yang ditandai pengguna (tersimpan permanen).
class FavoritesScreen extends StatelessWidget {
  final List<Coffee> coffees;
  const FavoritesScreen({super.key, required this.coffees});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kopi Favorit')),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final favs = coffees
              .where((c) => AppState.instance.isFavorite(c.id))
              .toList();
          if (favs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.favorite_border, size: 64, color: context.subtleText),
                  const SizedBox(height: 12),
                  const Text('Belum ada favorit',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    'Buka detail kopi lalu tekan ikon hati untuk menyimpannya di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.subtleText),
                  ),
                ]),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favs.length,
            itemBuilder: (_, i) {
              final c = favs[i];
              return Dismissible(
                key: ValueKey(c.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                onDismissed: (_) => AppState.instance.toggleFavorite(c.id),
                child: CoffeeCard(coffee: c),
              );
            },
          );
        },
      ),
    );
  }
}
