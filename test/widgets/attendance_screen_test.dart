import 'package:attendance_app/models/attendance_record.dart';
import 'package:attendance_app/screens/attendance/attendance_screen.dart';
import 'package:attendance_app/services/permission_service.dart';
import 'package:attendance_app/theme/app_theme.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

class _FakePermissionService extends PermissionService {
  _FakePermissionService(this.result);

  final CameraPermissionResult result;
  bool openSettingsCalled = false;

  @override
  Future<CameraPermissionResult> requestCameraPermission() async => result;

  @override
  Future<bool> openSettings() async {
    openSettingsCalled = true;
    return true;
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('AttendanceScreen menampilkan mode Masuk saat todayRecord null', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: const Scaffold(
          body: AttendanceScreen(
            todayRecord: null,
            userId: 'u1',
          ),
        ),
      ),
    );

    expect(find.text('Presensi Masuk (Check-In)'), findsOneWidget);
    expect(find.text('Buka Kamera'), findsOneWidget);
  });

  testWidgets('AttendanceScreen menampilkan mode Pulang saat sudah masuk namun belum pulang', (
    tester,
  ) async {
    final record = AttendanceRecord(
      id: '1',
      userId: 'u1',
      checkInTime: DateTime(2026, 12, 1, 8, 0),
      date: DateTime(2026, 12, 1),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: Scaffold(
          body: AttendanceScreen(
            todayRecord: record,
            userId: 'u1',
          ),
        ),
      ),
    );

    expect(find.text('Presensi Pulang (Check-Out)'), findsOneWidget);
    expect(find.text('Buka Kamera'), findsOneWidget);
  });

  testWidgets('AttendanceScreen menampilkan status selesai saat sudah masuk dan pulang', (
    tester,
  ) async {
    final record = AttendanceRecord(
      id: '1',
      userId: 'u1',
      checkInTime: DateTime(2026, 12, 1, 8, 0),
      checkOutTime: DateTime(2026, 12, 1, 17, 0),
      date: DateTime(2026, 12, 1),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: Scaffold(
          body: AttendanceScreen(
            todayRecord: record,
            userId: 'u1',
          ),
        ),
      ),
    );

    expect(find.text('Presensi Hari Ini Sudah Lengkap'), findsOneWidget);
    expect(find.text('Buka Kamera'), findsNothing);
  });

  testWidgets('AttendanceScreen menangani izin kamera ditolak dengan dialog dan panel status', (
    tester,
  ) async {
    final fakePerm = _FakePermissionService(CameraPermissionResult.denied);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: Scaffold(
          body: AttendanceScreen(
            todayRecord: null,
            userId: 'u1',
            permissionService: fakePerm,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Kamera'));
    await tester.pumpAndSettle();

    expect(find.text('Izin Kamera Diperlukan'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(find.text('Izin Kamera Ditolak'), findsOneWidget);
    expect(find.text('Izinkan Kamera'), findsOneWidget);
  });

  testWidgets('AttendanceScreen menangani izin ditolak permanen dan membuka pengaturan', (
    tester,
  ) async {
    final fakePerm = _FakePermissionService(
      CameraPermissionResult.permanentlyDenied,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: Scaffold(
          body: AttendanceScreen(
            todayRecord: null,
            userId: 'u1',
            permissionService: fakePerm,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Kamera'));
    await tester.pumpAndSettle();

    expect(find.text('Izin Kamera Ditolak Permanen'), findsWidgets);
    await tester.tap(find.text('Buka Pengaturan').last);
    await tester.pumpAndSettle();

    expect(fakePerm.openSettingsCalled, isTrue);
  });

  testWidgets('AttendanceScreen menangani daftar kamera kosong tanpa crash', (
    tester,
  ) async {
    final fakePerm = _FakePermissionService(CameraPermissionResult.granted);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: Scaffold(
          body: AttendanceScreen(
            todayRecord: null,
            userId: 'u1',
            permissionService: fakePerm,
            camerasLoader: () async => <CameraDescription>[],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Kamera'));
    await tester.pumpAndSettle();

    expect(find.text('Kamera Tidak Tersedia'), findsOneWidget);
    expect(
      find.text('Tidak ada kamera yang tersedia di perangkat ini.'),
      findsOneWidget,
    );
  });

  testWidgets('AttendanceScreen menangani error saat memuat kamera', (
    tester,
  ) async {
    final fakePerm = _FakePermissionService(CameraPermissionResult.granted);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: Scaffold(
          body: AttendanceScreen(
            todayRecord: null,
            userId: 'u1',
            permissionService: fakePerm,
            camerasLoader: () async => throw StateError('Kamera sibuk'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Kamera'));
    await tester.pumpAndSettle();

    expect(find.text('Kamera Tidak Tersedia'), findsOneWidget);
    expect(find.textContaining('Kamera sibuk'), findsOneWidget);
  });
}
