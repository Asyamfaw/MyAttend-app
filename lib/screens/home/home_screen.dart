import 'dart:async';

import 'package:attendance_app/models/attendance_record.dart';
import 'package:attendance_app/screens/attendance/attendance_screen.dart';
import 'package:attendance_app/screens/history/history_screen.dart';
import 'package:attendance_app/screens/home/widgets/attendance_card.dart';
import 'package:attendance_app/services/attendance_service.dart';
import 'package:attendance_app/services/auth_services.dart';
import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:attendance_app/widgets/neo_brutalist_components.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Dialog konfirmasi keluar akun yang dapat diuji secara terpisah.
class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceXxl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: NeoBrutalistCard(
          backgroundColor: AppColors.warmCream,
          padding: const EdgeInsets.all(AppDimensions.spaceXl),
          shadowOffset: AppDimensions.shadowOffsetLg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.softPeach,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.inkBlack,
                    width: AppDimensions.borderWidth,
                  ),
                  boxShadow: AppDimensions.hardShadow(
                    offset: AppDimensions.shadowOffsetSm,
                  ),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  size: 24,
                  color: AppColors.inkBlack,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              const Text(
                'Keluar',
                style: AppTextStyles.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceXs),
              Text(
                'Keluar dari akun?',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.mutedGray,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceXl),
              Row(
                children: [
                  Expanded(
                    child: NeoBrutalistOutlinedButton(
                      label: 'Batal',
                      height: 46,
                      backgroundColor: AppColors.white,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceMd),
                  Expanded(
                    child: NeoBrutalistButton(
                      label: 'Keluar',
                      height: 46,
                      backgroundColor: AppColors.softPeach,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Layar utama aplikasi dengan navigasi 3 tab: Beranda, Presensi, dan Riwayat.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _authServices = AuthServices();
  final _attendanceService = AttendanceService();

  StreamSubscription<AttendanceRecord?>? _todaySubscription;
  StreamSubscription<List<AttendanceRecord>>? _recordsSubscription;
  AttendanceRecord? _todayRecord;
  List<AttendanceRecord> _records = const [];
  Object? _streamError;
  Object? _recordsError;
  bool _isStreamLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subscribeStreams();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _todaySubscription?.cancel();
    _recordsSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Langgan ulang stream saat aplikasi kembali aktif agar pergantian tanggal terbaca.
    if (state == AppLifecycleState.resumed) {
      _subscribeStreams();
    }
  }

  void _subscribeStreams() {
    final user = _authServices.currentUser;
    if (user == null) {
      return;
    }

    _todaySubscription?.cancel();
    _recordsSubscription?.cancel();
    setState(() {
      _isStreamLoading = true;
      _streamError = null;
      _recordsError = null;
    });

    _todaySubscription = _attendanceService
        .getTodayRecordStream(user.uid)
        .listen(
          (record) {
            if (!mounted) return;
            setState(() {
              _todayRecord = record;
              _isStreamLoading = false;
              _streamError = null;
            });
          },
          onError: (Object error) {
            if (!mounted) return;
            setState(() {
              _isStreamLoading = false;
              _streamError = error;
            });
          },
        );

    _recordsSubscription = _attendanceService
        .getAttendanceRecords(user.uid)
        .listen(
          (records) {
            if (!mounted) return;
            setState(() {
              _records = records;
              _recordsError = null;
            });
          },
          onError: (Object error) {
            if (!mounted) return;
            setState(() {
              _recordsError = error;
            });
          },
        );
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const LogoutDialog(),
    );
    if (confirmed == true) {
      await _authServices.signOut();
    }
  }

  void _switchTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  String get _tabLabel {
    switch (_currentIndex) {
      case 0:
        return 'Beranda';
      case 1:
        return 'Presensi';
      case 2:
        return 'Riwayat';
      default:
        return 'Beranda';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authServices.currentUser;
    final email = user?.email ?? '-';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header aplikasi konsisten di seluruh tab
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.spaceLg,
                AppDimensions.spaceMd,
                AppDimensions.spaceLg,
                AppDimensions.spaceSm,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: AppDimensions.cardDecoration(
                      color: AppColors.skyBlue,
                      borderRadius: AppDimensions.radiusMd,
                      shadowOffset: AppDimensions.shadowOffsetSm,
                    ),
                    child: const Icon(
                      Icons.how_to_reg_rounded,
                      size: 22,
                      color: AppColors.inkBlack,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MyAttend', style: AppTextStyles.titleLarge),
                        Text(
                          _tabLabel,
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  _LogoutHeaderButton(onPressed: _confirmSignOut),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  DashboardView(
                    email: email,
                    records: _records,
                    recordsError: _recordsError,
                    todayRecord: _todayRecord,
                    isStreamLoading: _isStreamLoading,
                    streamError: _streamError,
                    onRetryToday: _subscribeStreams,
                    onOpenPresensi: () => _switchTab(1),
                    onOpenRiwayat: () => _switchTab(2),
                  ),
                  AttendanceScreen(
                    todayRecord: _todayRecord,
                    userId: user?.uid,
                    isActiveTab: _currentIndex == 1,
                    onAttendanceSaved: () => _switchTab(0),
                  ),
                  const HistoryScreen(embeddedInShell: true),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spaceLg,
            AppDimensions.spaceXs,
            AppDimensions.spaceLg,
            AppDimensions.spaceMd,
          ),
          child: _NeoBrutalistBottomNav(
            currentIndex: _currentIndex,
            onTap: _switchTab,
          ),
        ),
      ),
    );
  }
}

class _LogoutHeaderButton extends StatelessWidget {
  const _LogoutHeaderButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softPeach,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(
          color: AppColors.inkBlack,
          width: AppDimensions.borderWidth,
        ),
        boxShadow: AppDimensions.hardShadow(
          offset: AppDimensions.shadowOffsetSm,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceMd,
              vertical: AppDimensions.spaceSm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.logout_rounded,
                  size: 16,
                  color: AppColors.inkBlack,
                ),
                const SizedBox(width: 6),
                Text('Keluar', style: AppTextStyles.labelMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NeoBrutalistBottomNav extends StatelessWidget {
  const _NeoBrutalistBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: AppDimensions.cardDecoration(
        color: AppColors.white,
        borderRadius: AppDimensions.radiusPill,
        shadowOffset: AppDimensions.shadowOffsetMd,
      ),
      child: Row(
        children: [
          _NavItem(
            label: 'Beranda',
            icon: Icons.grid_view_rounded,
            isActive: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavItem(
            label: 'Presensi',
            icon: Icons.check_circle_outline_rounded,
            isActive: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          _NavItem(
            label: 'Riwayat',
            icon: Icons.history_rounded,
            isActive: currentIndex == 2,
            onTap: () => onTap(2),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? AppColors.softPeach : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              border: isActive
                  ? Border.all(
                      color: AppColors.inkBlack,
                      width: AppDimensions.thinBorderWidth,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive ? AppColors.inkBlack : AppColors.mutedGray,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isActive ? AppColors.inkBlack : AppColors.mutedGray,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tampilan konten tab Beranda (Dashboard) yang menerima data terkelola dari [HomeScreen].
class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.email,
    required this.records,
    required this.recordsError,
    required this.todayRecord,
    required this.isStreamLoading,
    required this.streamError,
    required this.onRetryToday,
    required this.onOpenPresensi,
    required this.onOpenRiwayat,
  });

  final String email;
  final List<AttendanceRecord> records;
  final Object? recordsError;
  final AttendanceRecord? todayRecord;
  final bool isStreamLoading;
  final Object? streamError;
  final VoidCallback onRetryToday;
  final VoidCallback onOpenPresensi;
  final VoidCallback onOpenRiwayat;

  @override
  Widget build(BuildContext context) {
    final dateText =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());
    final timeFormat = DateFormat('HH:mm', 'id_ID');
    final isDone = todayRecord?.checkOutTime != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spaceLg,
        AppDimensions.spaceSm,
        AppDimensions.spaceLg,
        AppDimensions.spaceXxl,
      ),
      children: [
        // Sapaan pengguna berdasarkan email aktif
        Text('Halo, $email 👋', style: AppTextStyles.headlineSmall),
        const SizedBox(height: AppDimensions.spaceXs),
        Text(
          'Akun aktif terhubung ke Firebase Authentication',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceMd,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.mintGreen,
              borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              border: Border.all(
                color: AppColors.inkBlack,
                width: AppDimensions.thinBorderWidth,
              ),
              boxShadow: AppDimensions.hardShadow(
                offset: AppDimensions.shadowOffsetSm,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.inkBlack,
                ),
                const SizedBox(width: 6),
                Text(
                  dateText.toUpperCase(),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.inkBlack,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spaceLg),
        if (isStreamLoading)
          const NeoBrutalistCard(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(AppDimensions.spaceXl),
                child: CircularProgressIndicator(),
              ),
            ),
          )
        else if (streamError != null)
          NeoBrutalistCard(
            backgroundColor: AppColors.errorSoft,
            child: Column(
              children: [
                Text(
                  'Gagal memuat presensi hari ini: $streamError',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppDimensions.spaceMd),
                NeoBrutalistOutlinedButton(
                  label: 'Muat Ulang',
                  onPressed: onRetryToday,
                ),
              ],
            ),
          )
        else ...[
          AttendanceCard(record: todayRecord),
          const SizedBox(height: AppDimensions.spaceLg),
          if (!isDone)
            NeoBrutalistButton(
              label: todayRecord == null
                  ? 'Rekam Presensi Masuk'
                  : 'Rekam Presensi Pulang',
              icon: Icons.camera_alt_outlined,
              trailingIcon: Icons.arrow_forward,
              backgroundColor: AppColors.softPeach,
              onPressed: onOpenPresensi,
            )
          else
            NeoBrutalistCard(
              backgroundColor: AppColors.mintGreen,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceLg,
                vertical: AppDimensions.spaceMd,
              ),
              shadowOffset: AppDimensions.shadowOffsetSm,
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: AppColors.inkBlack,
                  ),
                  const SizedBox(width: AppDimensions.spaceSm),
                  const Expanded(
                    child: Text(
                      'Presensi hari ini selesai',
                      style: AppTextStyles.titleSmall,
                    ),
                  ),
                  Text(
                    '${timeFormat.format(todayRecord!.checkOutTime!)} WIB',
                    style: AppTextStyles.labelMedium,
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: AppDimensions.spaceXl),
        // Ringkasan riwayat berdasarkan data lokal aktual
        if (recordsError != null)
          NeoBrutalistCard(
            backgroundColor: AppColors.errorSoft,
            child: Text(
              'Gagal memuat ringkasan riwayat: $recordsError',
              style: AppTextStyles.bodyMedium,
            ),
          )
        else
          _DashboardHistorySummary(
            records: records,
            onOpenRiwayat: onOpenRiwayat,
          ),
        const SizedBox(height: AppDimensions.spaceMd),
        NeoBrutalistCard(
          backgroundColor: AppColors.lavender,
          padding: const EdgeInsets.all(AppDimensions.spaceMd),
          shadowOffset: AppDimensions.shadowOffsetSm,
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.inkBlack,
                    width: AppDimensions.thinBorderWidth,
                  ),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: AppColors.inkBlack,
                ),
              ),
              const SizedBox(width: AppDimensions.spaceMd),
              Expanded(
                child: Text(
                  'Data presensi dan foto tersimpan aman di penyimpanan lokal perangkat.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkBlack,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardHistorySummary extends StatelessWidget {
  const _DashboardHistorySummary({
    required this.records,
    required this.onOpenRiwayat,
  });

  final List<AttendanceRecord> records;
  final VoidCallback onOpenRiwayat;

  @override
  Widget build(BuildContext context) {
    final sorted = List<AttendanceRecord>.from(records)
      ..sort((a, b) => b.checkInTime.compareTo(a.checkInTime));
    final completedCount = sorted.where((r) => r.checkOutTime != null).length;
    final activeCount = sorted.where((r) => r.checkOutTime == null).length;
    final recentRecords = sorted.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Ringkasan Riwayat', style: AppTextStyles.titleLarge),
            Text('Lokal', style: AppTextStyles.bodySmall),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Total',
                value: '${sorted.length}',
                unit: 'Catatan',
                color: AppColors.mintGreen,
              ),
            ),
            const SizedBox(width: AppDimensions.spaceSm),
            Expanded(
              child: _StatTile(
                label: 'Selesai',
                value: '$completedCount',
                unit: 'Hari',
                color: AppColors.butterYellow,
              ),
            ),
            const SizedBox(width: AppDimensions.spaceSm),
            Expanded(
              child: _StatTile(
                label: 'Berjalan',
                value: '$activeCount',
                unit: 'Hari',
                color: AppColors.lavender,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceXl),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Riwayat Terbaru', style: AppTextStyles.titleLarge),
            GestureDetector(
              onTap: onOpenRiwayat,
              child: Text(
                'Lihat Semua',
                style: AppTextStyles.labelMedium.copyWith(
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        if (recentRecords.isEmpty)
          NeoBrutalistCard(
            backgroundColor: AppColors.white,
            shadowOffset: AppDimensions.shadowOffsetSm,
            child: Row(
              children: [
                const Icon(
                  Icons.history_toggle_off,
                  size: 22,
                  color: AppColors.mutedGray,
                ),
                const SizedBox(width: AppDimensions.spaceMd),
                Expanded(
                  child: Text(
                    'Belum ada riwayat presensi',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.mutedGray,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (final item in recentRecords)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spaceSm),
              child: _RecentRecordRow(record: item, onTap: onOpenRiwayat),
            ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return NeoBrutalistCard(
      backgroundColor: color,
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      borderRadius: AppDimensions.radiusMd,
      shadowOffset: AppDimensions.shadowOffsetSm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.labelMedium),
          const SizedBox(height: AppDimensions.spaceSm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: AppTextStyles.headlineSmall),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  unit,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkBlack,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentRecordRow extends StatelessWidget {
  const _RecentRecordRow({
    required this.record,
    required this.onTap,
  });

  final AttendanceRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dayNumber = DateFormat('d', 'id_ID').format(record.date);
    final dateTitle = DateFormat('EEEE, d MMM', 'id_ID').format(record.date);
    final timeFormat = DateFormat('HH:mm', 'id_ID');
    final checkOut = record.checkOutTime;
    final isDone = checkOut != null;
    final timeRange = checkOut != null
        ? '${timeFormat.format(record.checkInTime)} — ${timeFormat.format(checkOut)} WIB'
        : '${timeFormat.format(record.checkInTime)} WIB — Belum pulang';

    return NeoBrutalistCard(
      backgroundColor: AppColors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceMd,
        vertical: AppDimensions.spaceMd,
      ),
      borderRadius: AppDimensions.radiusPill,
      shadowOffset: AppDimensions.shadowOffsetSm,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDone ? AppColors.mintGreen : AppColors.butterYellow,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.inkBlack,
                width: AppDimensions.thinBorderWidth,
              ),
            ),
            alignment: Alignment.center,
            child: Text(dayNumber, style: AppTextStyles.titleSmall),
          ),
          const SizedBox(width: AppDimensions.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dateTitle, style: AppTextStyles.titleSmall),
                Text(
                  timeRange,
                  style: AppTextStyles.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spaceSm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: isDone ? AppColors.mintGreen : AppColors.butterYellow,
              borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              border: Border.all(
                color: AppColors.inkBlack,
                width: AppDimensions.thinBorderWidth,
              ),
            ),
            child: Text(
              isDone ? 'SELESAI' : 'MASUK',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.inkBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
