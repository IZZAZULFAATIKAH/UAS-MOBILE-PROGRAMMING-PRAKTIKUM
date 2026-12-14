import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../theme.dart';

class _Method {
  final String name, info;
  final int seconds;
  const _Method(this.name, this.seconds, this.info);
}

/// Halaman Timer Seduh: pilih metode, jalankan hitung mundur,
/// notifikasi muncul saat kopi siap.
class BrewScreen extends StatefulWidget {
  const BrewScreen({super.key});
  @override
  State<BrewScreen> createState() => _BrewScreenState();
}

class _BrewScreenState extends State<BrewScreen> {
  static const _methods = [
    _Method('V60', 180, 'Air 92-94°C • rasio 1:15 • tuang bertahap'),
    _Method('French Press', 240, 'Air 93°C • rasio 1:12 • tekan pelan setelah waktu habis'),
    _Method('Espresso', 30, 'Air 93°C • rasio 1:2 • ekstraksi 25-30 detik'),
    _Method('Aeropress', 120, 'Air 85-90°C • rasio 1:14 • aduk lalu tekan'),
    _Method('Tubruk', 180, 'Air 95°C • rasio 1:10 • aduk, diamkan hingga ampas turun'),
  ];

  int _selected = 0;
  late int _total = _methods[0].seconds;
  Duration _remaining = Duration(seconds: _methods[0].seconds);
  DateTime? _end;
  Timer? _ticker;
  bool _running = false;
  bool _finished = false;

  _Method get _method => _methods[_selected];

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _select(int i) {
    if (_running) return;
    setState(() {
      _selected = i;
      _total = _methods[i].seconds;
      _remaining = Duration(seconds: _total);
      _finished = false;
    });
  }

  void _adjust(int delta) {
    if (_running) return;
    final t = (_total + delta).clamp(15, 3600);
    setState(() {
      _total = t;
      _remaining = Duration(seconds: t);
      _finished = false;
    });
  }

  Future<void> _start() async {
    final granted = await NotificationService.instance.requestPermission();
    if (!mounted) return;
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Izin notifikasi ditolak: timer tetap jalan tanpa pemberitahuan.'),
      ));
    }
    _end = DateTime.now().add(_remaining);
    setState(() {
      _running = true;
      _finished = false;
    });
    if (granted) {
      try {
        await NotificationService.instance.scheduleBrewDone(_remaining, _method.name);
      } catch (_) {}
    }
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final left = _end!.difference(DateTime.now());
    if (left <= Duration.zero) {
      _ticker?.cancel();
      setState(() {
        _remaining = Duration.zero;
        _running = false;
        _finished = true;
      });
      NotificationService.instance.showBrewDone(_method.name).catchError((_) {});
    } else {
      setState(() => _remaining = left);
    }
  }

  void _pause() {
    _ticker?.cancel();
    NotificationService.instance.cancelBrew().catchError((_) {});
    setState(() => _running = false);
  }

  void _reset() {
    _ticker?.cancel();
    NotificationService.instance.cancelBrew().catchError((_) {});
    setState(() {
      _running = false;
      _finished = false;
      _remaining = Duration(seconds: _total);
    });
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _total == 0 ? 0.0 : _remaining.inSeconds / _total;
    return Scaffold(
      appBar: AppBar(title: const Text('Timer Seduh')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: List.generate(
            _methods.length,
            (i) => ChoiceChip(
              label: Text(_methods[i].name),
              selected: _selected == i,
              onSelected: _running ? null : (_) => _select(i),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(_method.info, style: TextStyle(color: context.subtleText)),
        const SizedBox(height: 24),
        Center(
          child: SizedBox(
            width: 230,
            height: 230,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox(
                width: 230,
                height: 230,
                child: CircularProgressIndicator(
                  value: _finished ? 1 : progress,
                  strokeWidth: 12,
                  backgroundColor: AppTheme.gold.withAlpha(60),
                  color: _finished ? Colors.green : AppTheme.gold,
                ),
              ),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text(_finished ? 'Siap! ☕' : _fmt(_remaining),
                    style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
                Text(_method.name, style: TextStyle(color: context.subtleText)),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          OutlinedButton(
            onPressed: _running ? null : () => _adjust(-15),
            child: const Text('-15 dtk'),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: _running ? null : () => _adjust(15),
            child: const Text('+15 dtk'),
          ),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: _running ? _pause : _start,
              icon: Icon(_running ? Icons.pause : Icons.play_arrow),
              label: Text(_running ? 'Jeda' : (_finished ? 'Ulangi' : 'Mulai')),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset'),
          ),
        ]),
        const SizedBox(height: 16),
        Text(
          'Notifikasi akan muncul saat timer selesai, bahkan jika aplikasi sedang ditutup.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: context.subtleText),
        ),
      ]),
    );
  }
}
