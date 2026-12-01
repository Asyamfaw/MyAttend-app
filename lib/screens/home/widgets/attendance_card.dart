import 'dart:async';

import 'package:attendance_app/models/attendance_record.dart';
import 'package:attendance_app/screens/home/widgets/photo_viewer.dart';
import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:attendance_app/widgets/neo_brutalist_components.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Kartu status presensi hari ini bergaya Playful Pastel Neo-Brutalism.
class AttendanceCard extends StatelessWidget {
  const AttendanceCard({
    super.key,
    required this.record,
  });

  final AttendanceRecord? record;

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '$hours jam $minutes menit';
  }

  void _openPhoto(BuildContext context, String? path, String title) {
    if (path == null || path.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PhotoViewer(photoPath: path, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm', 'id_ID');
    final current = record;
    final checkOut = current?.checkOutTime;
    final isDone = checkOut != null;
    final duration = current?.totalHours;

    final statusText = current == null
        ? 'BELUM PRESENSI'
        : isDone
            ? 'SELESAI'
            : 'SUDAH MASUK';
    final statusColor = current == null
        ? AppColors.white
        : isDone
            ? AppColors.mintGreen
            : AppColors.butterYellow;

    return NeoBrutalistCard(
      backgroundColor: AppColors.skyBlue,
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      shadowOffset: AppDimensions.shadowOffsetLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Baris label waktu real-time & status
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceMd,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusPill,
                    ),
                    border: Border.all(
                      color: AppColors.inkBlack,
                      width: AppDimensions.thinBorderWidth,
                    ),
                  ),
                  child: Text(
                    'WAKTU SAAT INI',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.inkBlack,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceMd,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                  border: Border.all(
                    color: AppColors.inkBlack,
                    width: AppDimensions.thinBorderWidth,
                  ),
                ),
                child: Text(
                  statusText,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.inkBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          // Kotak jam berjalan terisolasi agar tidak memicu rebuild satu halaman
          const _LiveClockPill(),
          const SizedBox(height: AppDimensions.spaceLg),
          // Dua kotak status Masuk & Pulang
          Row(
            children: [
              Expanded(
                child: _TodaySlotTile(
                  title: 'MASUK',
                  icon: Icons.login_rounded,
                  timeText: current != null
                      ? '${timeFormat.format(current.checkInTime)} WIB'
                      : '--:--',
                  hasPhoto: current?.checkInPhotoPath != null,
                  backgroundColor: current != null
                      ? AppColors.lavender
                      : AppColors.white,
                  onTapPhoto: current?.checkInPhotoPath != null
                      ? () => _openPhoto(
                            context,
                            current!.checkInPhotoPath,
                            'Foto Masuk',
                          )
                      : null,
                ),
              ),
              const SizedBox(width: AppDimensions.spaceMd),
              Expanded(
                child: _TodaySlotTile(
                  title: 'PULANG',
                  icon: Icons.logout_rounded,
                  timeText: checkOut != null
                      ? '${timeFormat.format(checkOut)} WIB'
                      : '--:--',
                  hasPhoto: current?.checkOutPhotoPath != null,
                  backgroundColor: isDone
                      ? AppColors.mintGreen
                      : AppColors.white,
                  onTapPhoto: current?.checkOutPhotoPath != null
                      ? () => _openPhoto(
                            context,
                            current!.checkOutPhotoPath,
                            'Foto Pulang',
                          )
                      : null,
                ),
              ),
            ],
          ),
          if (duration != null) ...[
            const SizedBox(height: AppDimensions.spaceMd),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceMd,
                vertical: AppDimensions.spaceSm,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(
                  color: AppColors.inkBlack,
                  width: AppDimensions.thinBorderWidth,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Durasi Hari Ini',
                    style: AppTextStyles.labelMedium,
                  ),
                  Text(
                    _formatDuration(duration),
                    style: AppTextStyles.titleSmall,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TodaySlotTile extends StatelessWidget {
  const _TodaySlotTile({
    required this.title,
    required this.icon,
    required this.timeText,
    required this.hasPhoto,
    required this.backgroundColor,
    this.onTapPhoto,
  });

  final String title;
  final IconData icon;
  final String timeText;
  final bool hasPhoto;
  final Color backgroundColor;
  final VoidCallback? onTapPhoto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: AppDimensions.cardDecoration(
        color: backgroundColor,
        borderRadius: AppDimensions.radiusMd,
        shadowOffset: AppDimensions.shadowOffsetSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.inkBlack,
                ),
              ),
              Icon(icon, size: 16, color: AppColors.inkBlack),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          Text(timeText, style: AppTextStyles.titleLarge),
          const SizedBox(height: AppDimensions.spaceSm),
          InkWell(
            onTap: onTapPhoto,
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceSm,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: hasPhoto ? AppColors.mintGreen : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                border: Border.all(
                  color: AppColors.inkBlack,
                  width: AppDimensions.thinBorderWidth,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    hasPhoto
                        ? Icons.check_circle_outline
                        : Icons.radio_button_unchecked,
                    size: 12,
                    color: AppColors.inkBlack,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      hasPhoto ? 'Lihat Foto' : 'Belum Tercatat',
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.inkBlack,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveClockPill extends StatefulWidget {
  const _LiveClockPill();

  @override
  State<_LiveClockPill> createState() => _LiveClockPillState();
}

class _LiveClockPillState extends State<_LiveClockPill> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liveClockFormat = DateFormat('HH:mm:ss', 'id_ID');

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceLg,
        vertical: AppDimensions.spaceMd,
      ),
      decoration: AppDimensions.cardDecoration(
        color: AppColors.butterYellow,
        borderRadius: AppDimensions.radiusPill,
        shadowOffset: AppDimensions.shadowOffsetSm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.errorRed,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.inkBlack,
                width: 1.2,
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMd),
          Text(
            liveClockFormat.format(_now),
            style: AppTextStyles.headlineLarge.copyWith(
              fontSize: 30,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceSm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSm,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(
                AppDimensions.radiusPill,
              ),
              border: Border.all(
                color: AppColors.inkBlack,
                width: AppDimensions.thinBorderWidth,
              ),
            ),
            child: const Text('WIB', style: AppTextStyles.labelSmall),
          ),
        ],
      ),
    );
  }
}
