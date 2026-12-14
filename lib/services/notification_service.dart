import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Pembungkus notifikasi lokal: timer seduh selesai & pengingat harian.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _brewId = 1;
  static const _dailyId = 2;
  static const _testId = 3;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _brewDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'brew_timer',
      'Timer Seduh',
      channelDescription: 'Pemberitahuan saat timer seduh selesai',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static const _dailyDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_reminder',
      'Pengingat Ngopi',
      channelDescription: 'Pengingat harian untuk menikmati kopi',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
  );

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    // Zona waktu tetap WIB (cukup untuk kebutuhan aplikasi ini).
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    _ready = true;
  }

  /// Meminta izin notifikasi (Android 13+). true jika diizinkan.
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    return (await android.requestNotificationsPermission()) ?? false;
  }

  /// Jadwalkan notifikasi cadangan saat timer berjalan (jika aplikasi
  /// ditinggalkan, notifikasi tetap muncul).
  Future<void> scheduleBrewDone(Duration after, String method) async {
    await _plugin.zonedSchedule(
      _brewId,
      'Kopimu siap! ☕',
      'Timer $method selesai. Saatnya menikmati kopi.',
      tz.TZDateTime.now(tz.local).add(after),
      _brewDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelBrew() => _plugin.cancel(_brewId);

  /// Notifikasi langsung (dipakai saat timer selesai di dalam aplikasi).
  Future<void> showBrewDone(String method) async {
    await _plugin.cancel(_brewId);
    await _plugin.show(
      _brewId,
      'Kopimu siap! ☕',
      'Timer $method selesai. Saatnya menikmati kopi.',
      _brewDetails,
    );
  }

  Future<void> showTest() => _plugin.show(
        _testId,
        'Notifikasi KopiNusa ☕',
        'Jika pesan ini muncul, notifikasi sudah berfungsi.',
        _dailyDetails,
      );

  /// Pengingat ngopi setiap hari pada jam yang dipilih.
  Future<void> scheduleDaily(TimeOfDay t) async {
    final now = tz.TZDateTime.now(tz.local);
    var when =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, t.hour, t.minute);
    if (when.isBefore(now)) when = when.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      _dailyId,
      'Waktunya ngopi ☕',
      'Kopi apa yang ingin kamu kenal hari ini? Buka KopiNusa.',
      when,
      _dailyDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDaily() => _plugin.cancel(_dailyId);
}
