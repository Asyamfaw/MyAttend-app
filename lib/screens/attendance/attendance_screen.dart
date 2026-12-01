import 'dart:async';

import 'package:attendance_app/models/attendance_record.dart';
import 'package:attendance_app/screens/attendance/widgets/camera_controls.dart';
import 'package:attendance_app/screens/attendance/widgets/camera_preview_widget.dart';
import 'package:attendance_app/screens/attendance/widgets/captured_photo_preview.dart';
import 'package:attendance_app/services/attendance_service.dart';
import 'package:attendance_app/services/auth_services.dart';
import 'package:attendance_app/services/permission_service.dart';
import 'package:attendance_app/services/storage_services.dart';
import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:attendance_app/widgets/neo_brutalist_components.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum _CameraStage {
  idle,
  initializing,
  permissionDenied,
  permissionPermanentlyDenied,
  unavailable,
  error,
  livePreview,
  captured,
}

/// Layar interaksi presensi foto menggunakan kamera langsung di dalam aplikasi.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    super.key,
    required this.todayRecord,
    this.userId,
    this.isActiveTab = true,
    this.onAttendanceSaved,
    this.permissionService,
    this.photoStorage,
    this.attendanceService,
    this.camerasLoader,
  });

  final AttendanceRecord? todayRecord;
  final String? userId;
  final bool isActiveTab;
  final VoidCallback? onAttendanceSaved;
  final PermissionService? permissionService;
  final PhotoStorage? photoStorage;
  final AttendanceService? attendanceService;
  final Future<List<CameraDescription>> Function()? camerasLoader;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _selectedCameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;
  bool _isFlashSupported = false;

  _CameraStage _stage = _CameraStage.idle;
  XFile? _capturedPhoto;
  DateTime? _capturedAt;
  String? _errorMessage;
  bool _isCapturing = false;
  bool _isSubmitting = false;

  PermissionService get _permissionService =>
      widget.permissionService ?? PermissionService();
  PhotoStorage get _photoStorage => widget.photoStorage ?? StorageServices();
  AttendanceService get _attendanceService =>
      widget.attendanceService ?? AttendanceService();

  bool get _isCompletedToday => widget.todayRecord?.checkOutTime != null;
  bool get _isCheckOut =>
      widget.todayRecord != null && widget.todayRecord?.checkOutTime == null;
  String get _photoType => _isCheckOut ? 'checkout' : 'checkin';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(covariant AttendanceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Lepas resource kamera saat pengguna berpindah ke tab lain.
    if (oldWidget.isActiveTab && !widget.isActiveTab) {
      _releaseCamera(resetToIdle: _stage == _CameraStage.livePreview);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _releaseCamera(resetToIdle: _stage == _CameraStage.livePreview);
    } else if (state == AppLifecycleState.resumed &&
        widget.isActiveTab &&
        _stage == _CameraStage.permissionPermanentlyDenied) {
      // Cek ulang izin jika pengguna baru kembali dari Pengaturan.
      _openCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeControllerSync();
    super.dispose();
  }

  void _disposeControllerSync() {
    final ctrl = _controller;
    _controller = null;
    ctrl?.dispose();
  }

  Future<void> _releaseCamera({bool resetToIdle = true}) async {
    final ctrl = _controller;
    _controller = null;
    await ctrl?.dispose();
    if (!mounted) return;
    if (resetToIdle) {
      setState(() {
        _stage = _CameraStage.idle;
        _errorMessage = null;
      });
    }
  }

  Future<void> _openCamera() async {
    if (_isCompletedToday || _isSubmitting) return;

    setState(() {
      _stage = _CameraStage.initializing;
      _errorMessage = null;
    });

    try {
      final permission = await _permissionService.requestCameraPermission();
      if (!mounted) return;

      if (permission == CameraPermissionResult.denied) {
        setState(() => _stage = _CameraStage.permissionDenied);
        await _showPermissionDeniedDialog();
        return;
      }

      if (permission == CameraPermissionResult.permanentlyDenied) {
        setState(() => _stage = _CameraStage.permissionPermanentlyDenied);
        await _showPermanentlyDeniedDialog();
        return;
      }

      final loader = widget.camerasLoader ?? availableCameras;
      final cameras = await loader();
      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() {
          _cameras = const [];
          _stage = _CameraStage.unavailable;
          _errorMessage = 'Tidak ada kamera yang tersedia di perangkat ini.';
        });
        return;
      }

      _cameras = cameras;
      // Prioritaskan kamera depan untuk swafoto presensi bila tersedia.
      final frontIndex = cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      _selectedCameraIndex = frontIndex != -1 ? frontIndex : 0;

      await _initializeController(_cameras[_selectedCameraIndex]);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _CameraStage.error;
        _errorMessage = 'Gagal membuka kamera: $e';
      });
    }
  }

  Future<void> _initializeController(CameraDescription description) async {
    await _controller?.dispose();
    final controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _controller = controller;

    try {
      await controller.initialize();
      bool flashSupported = false;
      try {
        await controller.setFlashMode(FlashMode.off);
        flashSupported = true;
      } catch (_) {
        flashSupported = false;
      }

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _flashMode = FlashMode.off;
        _isFlashSupported = flashSupported;
        _stage = _CameraStage.livePreview;
        _errorMessage = null;
      });
    } catch (e) {
      await controller.dispose();
      if (_controller == controller) {
        _controller = null;
      }
      if (!mounted) return;
      setState(() {
        _stage = _CameraStage.error;
        _errorMessage = 'Gagal menginisialisasi pratinjau kamera: $e';
      });
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _isCapturing) return;
    final nextIndex = (_selectedCameraIndex + 1) % _cameras.length;
    setState(() {
      _selectedCameraIndex = nextIndex;
      _stage = _CameraStage.initializing;
    });
    await _initializeController(_cameras[nextIndex]);
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    final nextMode = _flashMode == FlashMode.off
        ? FlashMode.auto
        : _flashMode == FlashMode.auto
            ? FlashMode.always
            : FlashMode.off;

    try {
      await controller.setFlashMode(nextMode);
      if (!mounted) return;
      setState(() => _flashMode = nextMode);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isFlashSupported = false);
    }
  }

  Future<void> _capturePhoto() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _isCapturing ||
        controller.value.isTakingPicture) {
      return;
    }

    setState(() => _isCapturing = true);
    try {
      final file = await controller.takePicture();
      if (!mounted) return;
      setState(() {
        _capturedPhoto = file;
        _capturedAt = DateTime.now();
        _stage = _CameraStage.captured;
      });
      await _releaseCamera(resetToIdle: false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isCapturing = false);
      }
    }
  }

  Future<void> _retakePhoto() async {
    setState(() {
      _capturedPhoto = null;
      _capturedAt = null;
    });
    await _openCamera();
  }

  Future<void> _cancelCapture() async {
    await _releaseCamera(resetToIdle: false);
    if (!mounted) return;
    setState(() {
      _capturedPhoto = null;
      _capturedAt = null;
      _stage = _CameraStage.idle;
      _errorMessage = null;
    });
  }

  Future<void> _confirmAndSave() async {
    final photo = _capturedPhoto;
    if (photo == null || _isSubmitting || _isCompletedToday) return;

    final uid = widget.userId ?? AuthServices().currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi pengguna berakhir. Silakan masuk kembali.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final savedPath = await _photoStorage.savePhoto(photo.path, _photoType);
      final now = DateTime.now();

      if (_isCheckOut) {
        final current = widget.todayRecord!;
        final updated = current.copyWith(
          checkOutTime: now,
          checkOutPhotoPath: savedPath,
        );
        await _attendanceService.updateAttendanceRecord(updated);
      } else {
        final today = DateTime(now.year, now.month, now.day);
        final record = AttendanceRecord(
          id: '',
          userId: uid,
          checkInTime: now,
          date: today,
          checkInPhotoPath: savedPath,
        );
        await _attendanceService.createAttendanceRecord(record);
      }

      if (!mounted) return;
      final successMessage = _isCheckOut
          ? 'Presensi pulang berhasil dicatat.'
          : 'Presensi masuk berhasil dicatat.';

      setState(() {
        _capturedPhoto = null;
        _capturedAt = null;
        _stage = _CameraStage.idle;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
      widget.onAttendanceSaved?.call();
    } catch (e) {
      if (!mounted) return;
      final prefix = _isCheckOut
          ? 'Gagal mencatat presensi pulang'
          : 'Gagal mencatat presensi masuk';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$prefix: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _showPermissionDeniedDialog() async {
    final retry = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izin Kamera Diperlukan'),
        content: const Text(
          'Aplikasi memerlukan akses kamera untuk mengambil foto presensi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
    if (retry == true && mounted) {
      await _openCamera();
    }
  }

  Future<void> _showPermanentlyDeniedDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izin Kamera Ditolak Permanen'),
        content: const Text(
          'Aktifkan izin kamera melalui pengaturan aplikasi agar dapat melakukan presensi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await _permissionService.openSettings();
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }

  String get _activeLensLabel {
    if (_cameras.isEmpty || _selectedCameraIndex >= _cameras.length) {
      return 'Kamera';
    }
    final dir = _cameras[_selectedCameraIndex].lensDirection;
    return dir == CameraLensDirection.front
        ? 'Kamera Depan'
        : 'Kamera Belakang';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateText = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now);
    final timeFormat = DateFormat('HH:mm', 'id_ID');

    final modeBadgeText = _isCompletedToday
        ? 'Presensi Hari Ini Selesai'
        : _isCheckOut
            ? 'Presensi Pulang (Check-Out)'
            : 'Presensi Masuk (Check-In)';
    final modeBadgeColor = _isCompletedToday
        ? AppColors.mintGreen
        : _isCheckOut
            ? AppColors.butterYellow
            : AppColors.softPeach;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spaceLg,
        AppDimensions.spaceSm,
        AppDimensions.spaceLg,
        AppDimensions.spaceXxl,
      ),
      children: [
        // Kartu info jenis presensi dan waktu saat ini
        NeoBrutalistCard(
          backgroundColor: AppColors.white,
          padding: const EdgeInsets.all(AppDimensions.spaceLg),
          shadowOffset: AppDimensions.shadowOffsetMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceMd,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: modeBadgeColor,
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
                      _isCompletedToday
                          ? Icons.check_circle_outline
                          : Icons.camera_alt_outlined,
                      size: 16,
                      color: AppColors.inkBlack,
                    ),
                    const SizedBox(width: 6),
                    Text(modeBadgeText, style: AppTextStyles.labelMedium),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: AppColors.inkBlack,
                    width: AppDimensions.thinBorderWidth,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.butterYellow,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.inkBlack,
                          width: AppDimensions.thinBorderWidth,
                        ),
                      ),
                      child: const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dateText, style: AppTextStyles.bodySmall),
                          const _LiveClockInline(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceMd,
                  vertical: AppDimensions.spaceSm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warmCream,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                  border: Border.all(
                    color: AppColors.inkBlack,
                    width: AppDimensions.thinBorderWidth,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.inkBlack,
                    ),
                    const SizedBox(width: AppDimensions.spaceSm),
                    Expanded(
                      child: Text(
                        _isCompletedToday
                            ? 'Presensi masuk (${timeFormat.format(widget.todayRecord!.checkInTime)} WIB) dan pulang (${timeFormat.format(widget.todayRecord!.checkOutTime!)} WIB) telah tercatat.'
                            : 'Wajib lampirkan foto dokumentasi presensi.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.inkBlack,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spaceLg),
        if (_isCompletedToday)
          NeoBrutalistCard(
            backgroundColor: AppColors.mintGreen,
            padding: const EdgeInsets.all(AppDimensions.spaceXl),
            child: Column(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 44,
                  color: AppColors.inkBlack,
                ),
                const SizedBox(height: AppDimensions.spaceMd),
                const Text(
                  'Presensi Hari Ini Sudah Lengkap',
                  style: AppTextStyles.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  'Anda sudah mencatat presensi masuk dan pulang untuk hari ini.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          NeoBrutalistCard(
            backgroundColor: AppColors.white,
            padding: const EdgeInsets.all(AppDimensions.spaceLg),
            shadowOffset: AppDimensions.shadowOffsetMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.photo_camera_outlined,
                          size: 18,
                          color: AppColors.inkBlack,
                        ),
                        const SizedBox(width: AppDimensions.spaceSm),
                        const Text(
                          'Dokumentasi Foto',
                          style: AppTextStyles.titleMedium,
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceMd,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softPeach,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusPill,
                        ),
                        border: Border.all(
                          color: AppColors.inkBlack,
                          width: AppDimensions.thinBorderWidth,
                        ),
                      ),
                      child: Text(
                        _stage == _CameraStage.livePreview
                            ? _activeLensLabel
                            : _stage == _CameraStage.captured
                                ? 'Pratinjau Foto'
                                : 'Siap',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.inkBlack,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceMd),
                _buildCameraStageBody(),
              ],
            ),
          ),
        const SizedBox(height: AppDimensions.spaceLg),
        NeoBrutalistCard(
          backgroundColor: AppColors.lavender,
          padding: const EdgeInsets.all(AppDimensions.spaceMd),
          shadowOffset: AppDimensions.shadowOffsetSm,
          child: Row(
            children: [
              const Icon(
                Icons.folder_outlined,
                size: 18,
                color: AppColors.inkBlack,
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Expanded(
                child: Text(
                  'Foto dikompresi otomatis dan disimpan secara lokal di perangkat Anda.',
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

  Widget _buildCameraStageBody() {
    switch (_stage) {
      case _CameraStage.idle:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(
                  color: AppColors.inkBlack,
                  width: AppDimensions.borderWidth,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: AppDimensions.cardDecoration(
                      color: AppColors.skyBlue,
                      borderRadius: AppDimensions.radiusLg,
                      shadowOffset: AppDimensions.shadowOffsetSm,
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 30,
                      color: AppColors.inkBlack,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  const Text(
                    'Kamera belum aktif',
                    style: AppTextStyles.titleSmall,
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(
                    'Ketuk tombol di bawah untuk membuka kamera',
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            NeoBrutalistButton(
              label: 'Buka Kamera',
              icon: Icons.camera_alt_outlined,
              backgroundColor: AppColors.skyBlue,
              onPressed: _openCamera,
            ),
          ],
        );

      case _CameraStage.initializing:
        return Container(
          height: 240,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: AppColors.inkBlack,
              width: AppDimensions.borderWidth,
            ),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: AppDimensions.spaceMd),
              Text('Menyiapkan kamera...', style: AppTextStyles.bodyMedium),
            ],
          ),
        );

      case _CameraStage.permissionDenied:
        return _CameraStatusPanel(
          icon: Icons.no_photography_outlined,
          title: 'Izin Kamera Ditolak',
          message:
              'Aplikasi memerlukan izin kamera untuk mengambil foto dokumentasi presensi.',
          actionLabel: 'Izinkan Kamera',
          onAction: _openCamera,
        );

      case _CameraStage.permissionPermanentlyDenied:
        return _CameraStatusPanel(
          icon: Icons.settings_outlined,
          title: 'Izin Kamera Ditolak Permanen',
          message:
              'Aktifkan izin kamera pada pengaturan perangkat, lalu coba kembali.',
          actionLabel: 'Buka Pengaturan',
          onAction: () => _permissionService.openSettings(),
        );

      case _CameraStage.unavailable:
      case _CameraStage.error:
        return _CameraStatusPanel(
          icon: Icons.error_outline_rounded,
          title: 'Kamera Tidak Tersedia',
          message: _errorMessage ?? 'Terjadi kendala saat mengakses kamera.',
          actionLabel: 'Coba Lagi',
          onAction: _openCamera,
        );

      case _CameraStage.livePreview:
        final controller = _controller;
        if (controller == null || !controller.value.isInitialized) {
          return _CameraStatusPanel(
            icon: Icons.error_outline_rounded,
            title: 'Pratinjau Belum Siap',
            message: 'Silakan buka ulang kamera.',
            actionLabel: 'Buka Kamera',
            onAction: _openCamera,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CameraPreviewWidget(
              controller: controller,
              lensLabel: _activeLensLabel,
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            CameraControls(
              isCapturing: _isCapturing,
              canSwitchCamera: _cameras.length > 1,
              isFlashSupported: _isFlashSupported,
              flashMode: _flashMode,
              onCapture: _capturePhoto,
              onSwitchCamera: _switchCamera,
              onToggleFlash: _toggleFlash,
              onCancel: _cancelCapture,
            ),
          ],
        );

      case _CameraStage.captured:
        final photo = _capturedPhoto;
        if (photo == null) {
          return _CameraStatusPanel(
            icon: Icons.image_not_supported_outlined,
            title: 'Foto Tidak Ditemukan',
            message: 'Silakan ambil ulang foto presensi.',
            actionLabel: 'Buka Kamera',
            onAction: _openCamera,
          );
        }
        final timeStr = _capturedAt != null
            ? '${DateFormat('HH:mm:ss', 'id_ID').format(_capturedAt!)} WIB'
            : '';
        return CapturedPhotoPreview(
          photoPath: photo.path,
          captureTimeText: timeStr,
          isSubmitting: _isSubmitting,
          onRetake: _retakePhoto,
          onCancel: _cancelCapture,
          onConfirm: _confirmAndSave,
        );
    }
  }
}

class _CameraStatusPanel extends StatelessWidget {
  const _CameraStatusPanel({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimensions.spaceXl),
          decoration: BoxDecoration(
            color: AppColors.errorSoft,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: AppColors.inkBlack,
              width: AppDimensions.borderWidth,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 40, color: AppColors.inkBlack),
              const SizedBox(height: AppDimensions.spaceSm),
              Text(
                title,
                style: AppTextStyles.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceXs),
              Text(
                message,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.inkBlack,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        NeoBrutalistButton(
          label: actionLabel,
          icon: Icons.refresh_rounded,
          backgroundColor: AppColors.skyBlue,
          onPressed: onAction,
        ),
      ],
    );
  }
}

class _LiveClockInline extends StatefulWidget {
  const _LiveClockInline();

  @override
  State<_LiveClockInline> createState() => _LiveClockInlineState();
}

class _LiveClockInlineState extends State<_LiveClockInline> {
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
    return Text(
      '${DateFormat('HH:mm:ss', 'id_ID').format(_now)} WIB',
      style: AppTextStyles.titleLarge,
    );
  }
}
