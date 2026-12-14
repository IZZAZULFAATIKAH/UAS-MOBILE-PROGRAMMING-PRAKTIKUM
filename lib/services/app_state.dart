import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

/// State global aplikasi yang disimpan permanen (SharedPreferences):
/// favorit, mode gelap, dan pengaturan pengingat harian.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  late SharedPreferences _prefs;
  final Set<int> _favorites = {};
  bool _dark = false;
  bool _reminderOn = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 0);

  Set<int> get favorites => _favorites;
  bool get isDark => _dark;
  ThemeMode get themeMode => _dark ? ThemeMode.dark : ThemeMode.light;
  bool get reminderOn => _reminderOn;
  TimeOfDay get reminderTime => _reminderTime;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _favorites
      ..clear()
      ..addAll((_prefs.getStringList('favorites') ?? []).map(int.parse));
    _dark = _prefs.getBool('dark') ?? false;
    _reminderOn = _prefs.getBool('reminder_on') ?? false;
    _reminderTime = TimeOfDay(
      hour: _prefs.getInt('reminder_h') ?? 8,
      minute: _prefs.getInt('reminder_m') ?? 0,
    );
    if (_reminderOn) {
      try {
        await NotificationService.instance.scheduleDaily(_reminderTime);
      } catch (_) {}
    }
    notifyListeners();
  }

  bool isFavorite(int id) => _favorites.contains(id);

  Future<void> toggleFavorite(int id) async {
    if (!_favorites.remove(id)) _favorites.add(id);
    await _prefs.setStringList(
        'favorites', _favorites.map((e) => e.toString()).toList());
    notifyListeners();
  }

  Future<void> setDark(bool v) async {
    _dark = v;
    await _prefs.setBool('dark', v);
    notifyListeners();
  }

  /// Mengembalikan false jika izin notifikasi ditolak.
  Future<bool> setReminder(bool on, {TimeOfDay? time}) async {
    final t = time ?? _reminderTime;
    if (on) {
      final ok = await NotificationService.instance.requestPermission();
      if (!ok) return false;
      await NotificationService.instance.scheduleDaily(t);
    } else {
      await NotificationService.instance.cancelDaily();
    }
    _reminderOn = on;
    _reminderTime = t;
    await _prefs.setBool('reminder_on', on);
    await _prefs.setInt('reminder_h', t.hour);
    await _prefs.setInt('reminder_m', t.minute);
    notifyListeners();
    return true;
  }
}
