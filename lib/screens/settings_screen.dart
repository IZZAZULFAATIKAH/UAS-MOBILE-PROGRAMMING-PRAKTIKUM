import 'package:flutter/material.dart';
import '../data/coffee_repository.dart';
import '../services/app_state.dart';
import '../services/notification_service.dart';

/// Halaman Pengaturan: tampilan, notifikasi, sumber data, tentang.
class SettingsScreen extends StatefulWidget {
  final CoffeeResult result;
  final Future<CoffeeResult?> Function() onRefresh;
  const SettingsScreen({super.key, required this.result, required this.onRefresh});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late CoffeeResult _result = widget.result;
  bool _refreshing = false;

  void _toast(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final r = await widget.onRefresh();
    if (!mounted) return;
    setState(() {
      _refreshing = false;
      if (r != null) _result = r;
    });
    _toast(r?.source == DataSource.online
        ? 'Data berhasil diperbarui dari server'
        : 'Server tidak dapat dijangkau, memakai data tersimpan');
  }

  Future<void> _toggleReminder(bool on) async {
    final ok = await AppState.instance.setReminder(on);
    if (!ok && mounted) _toast('Izin notifikasi ditolak');
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: AppState.instance.reminderTime,
    );
    if (t != null) {
      final ok = await AppState.instance.setReminder(true, time: t);
      if (!ok && mounted) _toast('Izin notifikasi ditolak');
    }
  }

  String _time(DateTime? t) => t == null
      ? '-'
      : '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year} '
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final s = AppState.instance;
          return ListView(children: [
            _header('Tampilan'),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode gelap'),
              value: s.isDark,
              onChanged: s.setDark,
            ),
            _header('Notifikasi'),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined),
              title: const Text('Pengingat ngopi harian'),
              subtitle: const Text('Notifikasi setiap hari pada jam pilihanmu'),
              value: s.reminderOn,
              onChanged: _toggleReminder,
            ),
            ListTile(
              enabled: s.reminderOn,
              leading: const Icon(Icons.schedule),
              title: const Text('Waktu pengingat'),
              subtitle: Text(s.reminderTime.format(context)),
              onTap: s.reminderOn ? _pickTime : null,
            ),
            ListTile(
              leading: const Icon(Icons.notifications_none),
              title: const Text('Kirim notifikasi uji coba'),
              onTap: () async {
                final ok = await NotificationService.instance.requestPermission();
                if (!ok) {
                  _toast('Izin notifikasi ditolak');
                  return;
                }
                await NotificationService.instance.showTest();
              },
            ),
            _header('Data'),
            ListTile(
              leading: const Icon(Icons.cloud_sync_outlined),
              title: Text(_result.label),
              subtitle: Text(
                  '${_result.coffees.length} kopi • diperbarui ${_time(_result.fetchedAt)}'),
              trailing: _refreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : IconButton(
                      tooltip: 'Muat ulang',
                      icon: const Icon(Icons.refresh),
                      onPressed: _refresh,
                    ),
            ),
            _header('Tentang'),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('KopiNusa v2.0 (UAS)'),
              subtitle: Text('Ensiklopedia kopi Nusantara • Izza Zulfa Atikah'),
            ),
          ]);
        },
      ),
    );
  }

  Widget _header(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(t,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary)),
      );
}
