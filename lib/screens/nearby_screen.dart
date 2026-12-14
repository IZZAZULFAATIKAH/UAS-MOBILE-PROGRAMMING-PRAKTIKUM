import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/cafe_service.dart';
import '../models/cafe.dart';
import '../services/location_service.dart';
import '../theme.dart';

enum _Phase { idle, loading, done, error }

/// Halaman Kedai Terdekat: lokasi dinamis (GPS) + data kafe dari
/// OpenStreetMap, diurutkan dari yang terdekat.
class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});
  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  _Phase _phase = _Phase.idle;
  int _radius = 2000;
  List<Cafe> _cafes = [];
  Position? _pos;
  String _message = '';
  LocStatus? _locStatus;

  static const _radii = {1000: '1 km', 2000: '2 km', 5000: '5 km'};

  Future<void> _search() async {
    setState(() {
      _phase = _Phase.loading;
      _locStatus = null;
    });
    final loc = await LocationService.current();
    if (!mounted) return;
    if (loc.status != LocStatus.ok) {
      setState(() {
        _phase = _Phase.error;
        _locStatus = loc.status;
        _message = loc.message;
      });
      return;
    }
    _pos = loc.position;
    try {
      final list =
          await CafeService().nearby(_pos!.latitude, _pos!.longitude, _radius);
      if (!mounted) return;
      setState(() {
        _cafes = list;
        _phase = _Phase.done;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _message = 'Gagal memuat data kedai. Periksa koneksi internet lalu coba lagi.';
      });
    }
  }

  Future<void> _openMap(Cafe c) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${c.lat},${c.lon}');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Tidak bisa membuka peta')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kedai Terdekat'),
        actions: [
          if (_phase != _Phase.idle)
            IconButton(
              tooltip: 'Muat ulang',
              icon: const Icon(Icons.my_location),
              onPressed: _phase == _Phase.loading ? null : _search,
            ),
        ],
      ),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: _radii.entries
                .map((e) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: ChoiceChip(
                        label: Text('Radius ${e.value}'),
                        selected: _radius == e.key,
                        onSelected: _phase == _Phase.loading
                            ? null
                            : (_) {
                                setState(() => _radius = e.key);
                                if (_phase != _Phase.idle) _search();
                              },
                      ),
                    ))
                .toList(),
          ),
        ),
        if (_pos != null && _phase == _Phase.done)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Lokasimu: ${_pos!.latitude.toStringAsFixed(4)}, '
                '${_pos!.longitude.toStringAsFixed(4)} • ${_cafes.length} tempat ditemukan',
                style: TextStyle(fontSize: 12, color: context.subtleText),
              ),
            ),
          ),
        Expanded(child: _body(context)),
      ]),
    );
  }

  Widget _body(BuildContext context) {
    switch (_phase) {
      case _Phase.idle:
        return _info(
          context,
          icon: Icons.place_outlined,
          title: 'Temukan kedai kopi di sekitarmu',
          text: 'Aplikasi akan memakai lokasi GPS untuk mencari kafe dan toko kopi terdekat.',
          button: FilledButton.icon(
            onPressed: _search,
            icon: const Icon(Icons.my_location),
            label: const Text('Cari kedai terdekat'),
          ),
        );
      case _Phase.loading:
        return const Center(child: CircularProgressIndicator());
      case _Phase.error:
        Widget button;
        if (_locStatus == LocStatus.serviceOff) {
          button = FilledButton(
              onPressed: Geolocator.openLocationSettings,
              child: const Text('Buka pengaturan lokasi'));
        } else if (_locStatus == LocStatus.deniedForever) {
          button = FilledButton(
              onPressed: Geolocator.openAppSettings,
              child: const Text('Buka pengaturan aplikasi'));
        } else {
          button = FilledButton(onPressed: _search, child: const Text('Coba lagi'));
        }
        return _info(context,
            icon: Icons.location_off_outlined,
            title: 'Belum bisa mencari',
            text: _message,
            button: button);
      case _Phase.done:
        if (_cafes.isEmpty) {
          return _info(context,
              icon: Icons.search_off,
              title: 'Tidak ada kedai ditemukan',
              text: 'Coba perbesar radius pencarian.');
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _cafes.length,
          itemBuilder: (_, i) {
            final cafe = _cafes[i];
            return Card(
              color: context.cardBg,
              surfaceTintColor: Colors.transparent,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                onTap: () => _openMap(cafe),
                leading: CircleAvatar(
                  backgroundColor: AppTheme.gold,
                  child: Icon(cafe.isShop ? Icons.storefront : Icons.local_cafe,
                      color: Colors.white),
                ),
                title: Text(cafe.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  '${cafe.typeLabel} • ${cafe.address ?? 'Alamat tidak tersedia'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(cafe.distanceLabel,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Icon(Icons.directions, size: 18),
                  ],
                ),
              ),
            );
          },
        );
    }
  }

  Widget _info(BuildContext context,
      {required IconData icon,
      required String title,
      required String text,
      Widget? button}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 64, color: context.subtleText),
          const SizedBox(height: 12),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.subtleText)),
          if (button != null) ...[const SizedBox(height: 16), button],
        ]),
      ),
    );
  }
}
