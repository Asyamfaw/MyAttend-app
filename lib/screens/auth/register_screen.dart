import 'package:attendance_app/screens/auth/widgets/auth_text_field.dart';
import 'package:attendance_app/services/auth_services.dart';
import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:attendance_app/widgets/neo_brutalist_components.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Layar pendaftaran akun baru dengan email dan kata sandi.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _authServices = AuthServices();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      await _authServices.registerWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      // Kembali ke rute awal agar AuthWrapper menampilkan HomeScreen.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mendaftar: ${e.message ?? e.code}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mendaftar: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceXl,
            vertical: AppDimensions.spaceLg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Baris tombol kembali dan lencana aplikasi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 118,
                      child: NeoBrutalistOutlinedButton(
                        label: 'Kembali',
                        icon: Icons.arrow_back,
                        height: 40,
                        onPressed:
                            _isLoading ? null : () => Navigator.of(context).pop(),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceMd,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.butterYellow,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusPill,
                        ),
                        border: Border.all(
                          color: AppColors.inkBlack,
                          width: AppDimensions.borderWidth,
                        ),
                        boxShadow: AppDimensions.hardShadow(
                          offset: AppDimensions.shadowOffsetSm,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.stars_outlined,
                            size: 14,
                            color: AppColors.inkBlack,
                          ),
                          const SizedBox(width: AppDimensions.spaceXs),
                          Text(
                            'MyAttend',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.inkBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                // Kartu sambutan pendaftaran
                _RegisterBannerCard(),
                const SizedBox(height: AppDimensions.spaceXl),
                AuthTextField(
                  controller: _emailController,
                  label: 'Alamat Email',
                  helperBadge: 'WAJIB',
                  hintText: 'contoh@email.com',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                AuthTextField(
                  controller: _passwordController,
                  label: 'Kata Sandi',
                  helperBadge: 'Min. 6 karakter',
                  hintText: 'Minimal 6 karakter',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  suffixIcon: IconButton(
                    onPressed: _isLoading
                        ? null
                        : () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.inkBlack,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Kata sandi minimal 6 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                AuthTextField(
                  controller: _confirmController,
                  label: 'Konfirmasi Kata Sandi',
                  hintText: 'Ulangi kata sandi Anda',
                  prefixIcon: Icons.lock_reset,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  enabled: !_isLoading,
                  suffixIcon: IconButton(
                    onPressed: _isLoading
                        ? null
                        : () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.inkBlack,
                    ),
                  ),
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return 'Konfirmasi kata sandi tidak cocok';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                // Kartu info verifikasi Firebase
                NeoBrutalistCard(
                  backgroundColor: AppColors.softPeach,
                  padding: const EdgeInsets.all(AppDimensions.spaceMd),
                  shadowOffset: AppDimensions.shadowOffsetSm,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 20,
                        color: AppColors.inkBlack,
                      ),
                      const SizedBox(width: AppDimensions.spaceMd),
                      Expanded(
                        child: Text(
                          'Akun akan diverifikasi via Firebase Authentication dengan protokol aman.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.inkBlack,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXl),
                NeoBrutalistButton(
                  label: 'Daftar Sekarang',
                  trailingIcon: Icons.arrow_forward,
                  backgroundColor: AppColors.butterYellow,
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _submit,
                ),
                const SizedBox(height: AppDimensions.spaceXl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Sudah memiliki akun? ',
                      style: AppTextStyles.bodyMedium,
                    ),
                    GestureDetector(
                      onTap:
                          _isLoading ? null : () => Navigator.of(context).pop(),
                      child: Text(
                        'Masuk di sini',
                        style: AppTextStyles.labelLarge.copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                NeoBrutalistCard(
                  backgroundColor: AppColors.surfaceMuted,
                  borderRadius: AppDimensions.radiusPill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceMd,
                    vertical: AppDimensions.spaceSm,
                  ),
                  shadowOffset: AppDimensions.shadowOffsetSm,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.smartphone_outlined,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                      const SizedBox(width: AppDimensions.spaceSm),
                      Expanded(
                        child: Text(
                          'Akun aktif langsung dapat digunakan untuk presensi lokal.',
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
        ),
      ),
    );
  }
}

class _RegisterBannerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NeoBrutalistCard(
      backgroundColor: AppColors.skyBlue,
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      shadowOffset: AppDimensions.shadowOffsetLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceMd,
                  vertical: AppDimensions.spaceXs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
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
                        color: AppColors.inkBlack,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceXs),
                    Text(
                      'PENDAFTARAN AKUN',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.inkBlack,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.butterYellow,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.inkBlack,
                    width: AppDimensions.thinBorderWidth,
                  ),
                ),
                child: const Icon(
                  Icons.badge_outlined,
                  size: 18,
                  color: AppColors.inkBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          Text('Buat Akun Baru ✨', style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            'Daftarkan diri Anda untuk mencatat kehadiran harian secara mandiri dan praktis.',
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}
