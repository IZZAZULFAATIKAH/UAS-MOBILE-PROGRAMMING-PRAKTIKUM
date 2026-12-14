import 'package:flutter/material.dart';
import '../models/coffee.dart';
import '../theme.dart';
import '../widgets/coffee_card.dart';

enum _Sort { rating, priceLow, newest, name }

/// Halaman 2: daftar kopi dengan pencarian, filter kategori, dan urutan.
class ExploreScreen extends StatefulWidget {
  final List<Coffee> coffees;
  final String? initialCategory;
  final Future<void> Function()? onRefresh;
  const ExploreScreen(
      {super.key, required this.coffees, this.initialCategory, this.onRefresh});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late String _category = widget.initialCategory ?? 'Semua';
  String _query = '';
  _Sort _sort = _Sort.rating;

  static const _sortLabels = {
    _Sort.rating: 'Rating tertinggi',
    _Sort.priceLow: 'Harga termurah',
    _Sort.newest: 'Terbaru',
    _Sort.name: 'Nama A-Z',
  };

  @override
  Widget build(BuildContext context) {
    final cats = ['Semua', ...{...widget.coffees.map((c) => c.category)}];
    final shown = widget.coffees.where((c) {
      final okCat = _category == 'Semua' || c.category == _category;
      final okQ = c.name.toLowerCase().contains(_query.toLowerCase());
      return okCat && okQ;
    }).toList();

    switch (_sort) {
      case _Sort.rating:
        shown.sort((a, b) => b.rating.compareTo(a.rating));
      case _Sort.priceLow:
        shown.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.newest:
        shown.sort((a, b) => b.year.compareTo(a.year));
      case _Sort.name:
        shown.sort((a, b) => a.name.compareTo(b.name));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajah Kopi'),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => _Sort.values
                .map((s) => PopupMenuItem(value: s, child: Text(_sortLabels[s]!)))
                .toList(),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Cari nama kopi...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: context.cardBg,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: cats
                .map((c) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ))
                .toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('${shown.length} kopi • ${_sortLabels[_sort]}',
                style: TextStyle(fontSize: 12, color: context.subtleText)),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh ?? () async {},
            child: shown.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('Kopi tidak ditemukan')),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: shown.length,
                    itemBuilder: (_, i) => CoffeeCard(coffee: shown[i]),
                  ),
          ),
        ),
      ]),
    );
  }
}
