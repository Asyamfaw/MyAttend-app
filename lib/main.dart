import 'package:attendance_app/firebase_options.dart';
import 'package:attendance_app/screens/config_error/config_error_screen.dart';
import 'package:attendance_app/theme/app_theme.dart';
import 'package:attendance_app/wrapper/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Warna utama aplikasi; ubah konstanta ini pada latihan penyesuaian tema.
const Color kSeedColor = Color(0xFF001735);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const AttendanceApp());
  } catch (e) {
    runApp(_ConfigErrorApp(error: e));
  }
}

/// Aplikasi utama Presensi Digital.
class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyAttend',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(kSeedColor),
      home: const AuthWrapper(),
    );
  }
}

class _ConfigErrorApp extends StatelessWidget {
  const _ConfigErrorApp({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyAttend',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(kSeedColor),
      home: ConfigErrorScreen(error: error),
    );
  }
}
