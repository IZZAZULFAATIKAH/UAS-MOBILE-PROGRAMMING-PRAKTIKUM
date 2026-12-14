import 'package:flutter/material.dart';
import '../models/coffee.dart';
import '../screens/detail_screen.dart';
import '../services/app_state.dart';
import '../theme.dart';

/// Kartu kopi horizontal yang dipakai di Beranda, Jelajah, dan Favorit.
class CoffeeCard extends StatelessWidget {
  final Coffee coffee;
  const CoffeeCard({super.key, required this.coffee});

  @override
  Widget build(BuildContext context) {
    final c = Color(coffee.colorValue);
    final img = coffee.image;

    return Card(
      color: context.cardBg,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(coffee: coffee)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 64,
                height: 64,
                color: c,
                child: (img != null && img.isNotEmpty)
                    ? Image.asset(
                  img,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.coffee, color: Colors.white, size: 32),
                )
                    : const Icon(Icons.coffee, color: Colors.white, size: 32),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(coffee.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text('${coffee.category} • ${coffee.origin}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.subtleText, fontSize: 12)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star, size: 16, color: Colors.amber),
                  Text(' ${coffee.rating}'),
                ]),
              ]),
            ),
            ListenableBuilder(
              listenable: AppState.instance,
              builder: (_, __) => AppState.instance.isFavorite(coffee.id)
                  ? const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Icon(Icons.favorite, size: 18, color: Colors.redAccent),
              )
                  : const SizedBox.shrink(),
            ),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}