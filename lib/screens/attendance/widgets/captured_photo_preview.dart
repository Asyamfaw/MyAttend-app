import 'dart:io';

import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:attendance_app/widgets/neo_brutalist_components.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Pratinjau foto hasil tangkapan beserta tombol ambil ulang, batal, dan konfirmasi.
class CapturedPhotoPreview extends StatelessWidget {
  const CapturedPhotoPreview({
    super.key,
    required this.photoPath,
    required this.captureTimeText,
    required this.isSubmitting,
    required this.onRetake,
    required this.onCancel,
    required this.onConfirm,
  });

  final String photoPath;
  final String captureTimeText;
  final bool isSubmitting;
  final VoidCallback onRetake;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(
                color: AppColors.inkBlack,
                width: AppDimensions.borderWidth,
              ),
            ),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  kIsWeb
                      ? Image.network(
                          photoPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(Icons.broken_image_outlined, size: 48),
                          ),
                        )
                      : Image.file(
                          File(photoPath),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(Icons.broken_image_outlined, size: 48),
                          ),
                        ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceMd,
                        vertical: AppDimensions.spaceSm,
                      ),
                      decoration: AppDimensions.cardDecoration(
                        color: AppColors.butterYellow,
                        borderRadius: AppDimensions.radiusPill,
                        shadowOffset: AppDimensions.shadowOffsetSm,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 16,
                            color: AppColors.inkBlack,
                          ),
                          const SizedBox(width: AppDimensions.spaceSm),
                          Expanded(
                            child: Text(
                              'Siap disimpan • $captureTimeText',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.inkBlack,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        Row(
          children: [
            Expanded(
              child: NeoBrutalistOutlinedButton(
                label: 'Ambil Ulang',
                icon: Icons.refresh_rounded,
                height: 48,
                onPressed: isSubmitting ? null : onRetake,
              ),
            ),
            const SizedBox(width: AppDimensions.spaceSm),
            Expanded(
              child: NeoBrutalistOutlinedButton(
                label: 'Batal',
                icon: Icons.close_rounded,
                height: 48,
                backgroundColor: AppColors.surfaceMuted,
                onPressed: isSubmitting ? null : onCancel,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        NeoBrutalistButton(
          label: 'Konfirmasi & Simpan Presensi',
          trailingIcon: Icons.arrow_forward_rounded,
          backgroundColor: AppColors.butterYellow,
          isLoading: isSubmitting,
          onPressed: isSubmitting ? null : onConfirm,
        ),
      ],
    );
  }
}
