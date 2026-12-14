import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'services/app_state.dart';
import 'services/notification_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await NotificationService.instance.init();
  } catch (_) {
    // Aplikasi tetap berjalan walau notifikasi gagal diinisialisasi.
  }
  await AppState.instance.load();
  runApp(const KopiNusaApp());
}

class KopiNusaApp extends StatelessWidget {
  const KopiNusaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) => MaterialApp(
        title: 'KopiNusa',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: AppState.instance.themeMode,
        home: const MainShell(),
      ),
    );
  }
}
