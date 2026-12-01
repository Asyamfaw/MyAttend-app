import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/widgets/neo_brutalist_components.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Baris kontrol kamera: flash, tombol jepret, ganti kamera, dan tutup.
class CameraControls extends StatelessWidget {
  const CameraControls({
    super.key,
    required this.isCapturing,
    required this.canSwitchCamera,
    required this.isFlashSupported,
    required this.flashMode,
    required this.onCapture,
    required this.onSwitchCamera,
    required this.onToggleFlash,
    required this.onCancel,
  });

  final bool isCapturing;
  final bool canSwitchCamera;
  final bool isFlashSupported;
  final FlashMode flashMode;
  final VoidCallback onCapture;
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleFlash;
  final VoidCallback onCancel;

  IconData get _flashIcon {
    switch (flashMode) {
      case FlashMode.off:
        return Icons.flash_off_rounded;
      case FlashMode.auto:
        return Icons.flash_auto_rounded;
      case FlashMode.always:
      case FlashMode.torch:
        return Icons.flash_on_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (isFlashSupported) ...[
              NeoBrutalistIconButton(
                icon: _flashIcon,
                tooltip: 'Ubah Flash',
                backgroundColor: flashMode == FlashMode.off
                    ? AppColors.white
                    : AppColors.butterYellow,
                onPressed: isCapturing ? null : onToggleFlash,
              ),
              const SizedBox(width: AppDimensions.spaceSm),
            ],
            Expanded(
              child: NeoBrutalistButton(
                label: 'Ambil Foto',
                icon: Icons.camera_alt_outlined,
                backgroundColor: AppColors.softPeach,
                isLoading: isCapturing,
                onPressed: isCapturing ? null : onCapture,
              ),
            ),
            if (canSwitchCamera) ...[
              const SizedBox(width: AppDimensions.spaceSm),
              NeoBrutalistIconButton(
                icon: Icons.cameraswitch_outlined,
                tooltip: 'Ganti Kamera',
                backgroundColor: AppColors.skyBlue,
                onPressed: isCapturing ? null : onSwitchCamera,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSm),
        NeoBrutalistOutlinedButton(
          label: 'Batal',
          icon: Icons.close_rounded,
          height: 44,
          onPressed: isCapturing ? null : onCancel,
        ),
      ],
    );
  }
}
