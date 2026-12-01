import 'package:attendance_app/models/attendance_record.dart';
import 'package:attendance_app/screens/attendance/attendance_screen.dart';
import 'package:attendance_app/screens/history/history_screen.dart';
import 'package:attendance_app/screens/home/home_screen.dart';
import 'package:attendance_app/services/attendance_service.dart';
import 'package:attendance_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('DashboardView merender daftar presensi tanpa error', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 21, 8, 15);
    final record = AttendanceRecord(
      id: '1',
      userId: 'u1',
      checkInTime: now,
      date: DateTime(2026, 11, 21),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: Scaffold(
          body: DashboardView(
            email: 'user@example.com',
            records: [record],
            recordsError: null,
            todayRecord: record,
            isStreamLoading: false,
            streamError: null,
            onRetryToday: () {},
            onOpenPresensi: () {},
            onOpenRiwayat: () {},
          ),
        ),
      ),
    );

    expect(find.text('Halo, user@example.com 👋'), findsOneWidget);
    expect(find.text('Ringkasan Riwayat'), findsOneWidget);
    expect(find.text('Belum ada riwayat presensi'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('DashboardView merender daftar kosong dengan rapi', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: Scaffold(
          body: DashboardView(
            email: 'user@example.com',
            records: const [],
            recordsError: null,
            todayRecord: null,
            isStreamLoading: false,
            streamError: null,
            onRetryToday: () {},
            onOpenPresensi: () {},
            onOpenRiwayat: () {},
          ),
        ),
      ),
    );

    expect(find.text('Belum ada riwayat presensi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('AttendanceService mendukung banyak konsumen tanpa single-subscription error dan dispose bersih', () async {
    final service = AttendanceService();
    final receivedA = <List<AttendanceRecord>>[];
    final receivedB = <List<AttendanceRecord>>[];

    final subA = service.getAttendanceRecords('u_multi').listen(receivedA.add);
    final subB = service.getAttendanceRecords('u_multi').listen(receivedB.add);
    final subToday = service.getTodayRecordStream('u_multi').listen((_) {});

    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(receivedA, isNotEmpty);
    expect(receivedB, isNotEmpty);

    await subA.cancel();
    await subB.cancel();
    await subToday.cancel();
  });

  testWidgets('DashboardView dan HistoryScreen di dalam IndexedStack menerima data & berpindah tab tanpa error stream', (
    tester,
  ) async {
    final service = AttendanceService();
    final now = DateTime(2026, 11, 21, 8, 15);
    final record = AttendanceRecord(
      id: '1',
      userId: 'u_tabs',
      checkInTime: now,
      date: DateTime(2026, 11, 21),
    );
    await service.createAttendanceRecord(record);

    int currentIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Color(0xFF001735)),
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: IndexedStack(
                index: currentIndex,
                children: [
                  DashboardView(
                    email: 'user@example.com',
                    records: [record],
                    recordsError: null,
                    todayRecord: record,
                    isStreamLoading: false,
                    streamError: null,
                    onRetryToday: () {},
                    onOpenPresensi: () => setState(() => currentIndex = 1),
                    onOpenRiwayat: () => setState(() => currentIndex = 2),
                  ),
                  AttendanceScreen(
                    todayRecord: record,
                    userId: 'u_tabs',
                    isActiveTab: currentIndex == 1,
                    onAttendanceSaved: () => setState(() => currentIndex = 0),
                  ),
                  const HistoryScreen(
                    embeddedInShell: true,
                    userId: 'u_tabs',
                  ),
                ],
              ),
              bottomNavigationBar: Row(
                children: [
                  TextButton(
                    onPressed: () => setState(() => currentIndex = 0),
                    child: const Text('Beranda'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => currentIndex = 1),
                    child: const Text('Presensi'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => currentIndex = 2),
                    child: const Text('Riwayat'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Presensi'));
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Riwayat'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      if (i == 0) {
        expect(find.text('Semua Presensi Telah Ditampilkan'), findsOneWidget);
      }

      await tester.tap(find.text('Beranda'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    // Pastikan dispose widget tree berjalan bersih tanpa exception.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
