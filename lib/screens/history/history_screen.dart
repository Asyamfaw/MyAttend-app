import 'package:attendance_app/models/attendance_record.dart';
import 'package:attendance_app/screens/history/widgets/record_card.dart';
import 'package:attendance_app/services/attendance_service.dart';
import 'package:attendance_app/services/auth_services.dart';
import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Layar riwayat presensi milik pengguna yang sedang masuk.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    this.embeddedInShell = false,
    this.userId,
  });

  /// Jika true, konten dirender langsung di dalam shell navigasi tanpa Scaffold terpisah.
  final bool embeddedInShell;

  /// Opsional untuk pengujian tanpa FirebaseAuth; default mengambil dari [AuthServices].
  final String? userId;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _attendanceService = AttendanceService();
  Stream<List<AttendanceRecord>>? _recordsStream;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _initStream();
  }

  @override
  void didUpdateWidget(covariant HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _initStream();
    }
  }

  void _initStream() {
    final uid = widget.userId ?? AuthServices().currentUser?.uid;
    if (uid != _userId) {
      _userId = uid;
      _recordsStream =
          uid != null ? _attendanceService.getAttendanceRecords(uid) : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = _recordsStream;

    final Widget content;
    if (stream == null) {
      content = const Center(
        child: Text('Sesi berakhir. Silakan masuk kembali.'),
      );
    } else {
      content = StreamBuilder<List<AttendanceRecord>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceXxl),
                child: Text(
                  'Gagal memuat riwayat presensi: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            );
          }

          final records = List<AttendanceRecord>.from(snapshot.data ?? []);
          if (records.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceXxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_toggle_off,
                      size: 48,
                      color: AppColors.mutedGray,
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),
                    Text(
                      'Belum ada riwayat presensi',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.mutedGray,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Urutan terbaru dulu berdasarkan checkInTime.
          records.sort((a, b) => b.checkInTime.compareTo(a.checkInTime));

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spaceLg,
              AppDimensions.spaceSm,
              AppDimensions.spaceLg,
              AppDimensions.spaceXxl,
            ),
            itemCount: records.length + 1,
            itemBuilder: (context, index) {
              if (index == records.length) {
                return Padding(
                  padding: const EdgeInsets.only(
                    top: AppDimensions.spaceMd,
                    bottom: AppDimensions.spaceSm,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.mintGreen,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.inkBlack,
                            width: AppDimensions.thinBorderWidth,
                          ),
                        ),
                        child: const Icon(
                          Icons.verified_outlined,
                          size: 20,
                          color: AppColors.inkBlack,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceSm),
                      Text(
                        'Semua Presensi Telah Ditampilkan',
                        style: AppTextStyles.titleSmall,
                      ),
                    ],
                  ),
                );
              }
              return RecordCard(record: records[index]);
            },
          );
        },
      );
    }

    if (widget.embeddedInShell) {
      return content;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Presensi')),
      body: content,
    );
  }
}
