import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Widget pratinjau kamera langsung di dalam bingkai Neo-Brutalist.
class CameraPreviewWidget extends StatelessWidget {
  const CameraPreviewWidget({
    super.key,
    required this.controller,
    required this.lensLabel,
  });

  final CameraController controller;
  final String lensLabel;

  @override
  Widget build(BuildContext context) {
    final aspectRatio = controller.value.isInitialized &&
            controller.value.aspectRatio > 0
        ? controller.value.aspectRatio
        : 3 / 4;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.inkBlack,
          border: Border.all(
            color: AppColors.inkBlack,
            width: AppDimensions.borderWidth,
          ),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: 100,
                  height: 100 * aspectRatio,
                  child: CameraPreview(controller),
                ),
              ),
              // Penanda sudut viewfinder bergaya Neo-Brutalist
              const Positioned(
                top: 12,
                left: 12,
                child: _CornerBracket(isTop: true, isLeft: true),
              ),
              const Positioned(
                top: 12,
                right: 12,
                child: _CornerBracket(isTop: true, isLeft: false),
              ),
              const Positioned(
                bottom: 12,
                left: 12,
                child: _CornerBracket(isTop: false, isLeft: true),
              ),
              const Positioned(
                bottom: 12,
                right: 12,
                child: _CornerBracket(isTop: false, isLeft: false),
              ),
              // Lencana status kamera aktif
              Positioned(
                bottom: 12,
                left: 12,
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.errorRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        lensLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.inkBlack,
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
    );
  }
}

class _CornerBracket extends StatelessWidget {
  const _CornerBracket({required this.isTop, required this.isLeft});

  final bool isTop;
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        border: Border(
          top: isTop
              ? const BorderSide(color: AppColors.butterYellow, width: 3)
              : BorderSide.none,
          bottom: !isTop
              ? const BorderSide(color: AppColors.butterYellow, width: 3)
              : BorderSide.none,
          left: isLeft
              ? const BorderSide(color: AppColors.butterYellow, width: 3)
              : BorderSide.none,
          right: !isLeft
              ? const BorderSide(color: AppColors.butterYellow, width: 3)
              : BorderSide.none,
        ),
      ),
    );
  }
}
