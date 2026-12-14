import 'package:flutter/material.dart';
import '../data/coffee_repository.dart';
import '../theme.dart';
import 'brew_screen.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'nearby_screen.dart';
import 'settings_screen.dart';

/// Kerangka utama dengan BottomNavigation (5 tab) dan pemuat data.
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final _repo = CoffeeRepository();
  CoffeeResult? _result;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Memuat (atau memuat ulang) data dari API / cache / lokal.
  Future<CoffeeResult?> _load() async {
    try {
      final r = await _repo.fetchAll();
      if (mounted) {
        setState(() {
          _result = r;
          _error = null;
          _loading = false;
        });
      }
      return r;
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
      return null;
    }
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(result: _result!, onRefresh: _load),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_result == null) {
      return Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Gagal memuat data: $_error'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                setState(() => _loading = true);
                _load();
              },
              child: const Text('Coba lagi'),
            ),
          ]),
        ),
      );
    }

    final data = _result!.coffees;
    final pages = [
      HomeScreen(
        coffees: data,
        source: _result!.label,
        onSeeAll: () => setState(() => _index = 1),
        onRefresh: () async {
          await _load();
        },
        onOpenSettings: _openSettings,
      ),
      ExploreScreen(coffees: data, onRefresh: () async {
        await _load();
      }),
      const NearbyScreen(),
      FavoritesScreen(coffees: data),
      const BrewScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: context.cardBg,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppTheme.gold,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Jelajah',
          ),
          NavigationDestination(
            icon: Icon(Icons.place_outlined),
            selectedIcon: Icon(Icons.place),
            label: 'Kedai',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Seduh',
          ),
        ],
      ),
    );
  }
}
