import 'package:attendance_app/screens/auth/register_screen.dart';
import 'package:attendance_app/screens/auth/widgets/auth_text_field.dart';
import 'package:attendance_app/services/auth_services.dart';
import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:attendance_app/widgets/neo_brutalist_components.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Layar masuk menggunakan email dan kata sandi.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authServices = AuthServices();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      await _authServices.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal masuk: ${e.message ?? e.code}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal masuk: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _openRegister() {
    if (_isLoading) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceXl,
            vertical: AppDimensions.spaceXxl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ikon merek aplikasi
                const Center(child: _BrandLogoBadge()),
                const SizedBox(height: AppDimensions.spaceLg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('MyAttend', style: AppTextStyles.headlineLarge),
                    const SizedBox(width: AppDimensions.spaceSm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceMd,
                        vertical: AppDimensions.spaceXs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softPeach,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusPill,
                        ),
                        border: Border.all(
                          color: AppColors.inkBlack,
                          width: AppDimensions.borderWidth,
                        ),
                      ),
                      child: const Text(
                        'APP',
                        style: AppTextStyles.labelSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  'Presensi Digital Praktis & Cepat',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.mutedGray,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimensions.spaceXl),
                // Kartu sambutan pastel biru
                _WelcomeBannerCard(),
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
                  helperBadge: 'KUNCI',
                  hintText: 'Masukkan kata sandi Anda',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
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
                    if (value == null || value.isEmpty) {
                      return 'Kata sandi tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                // Kartu info autentikasi
                NeoBrutalistCard(
                  backgroundColor: AppColors.butterYellow,
                  padding: const EdgeInsets.all(AppDimensions.spaceMd),
                  shadowOffset: AppDimensions.shadowOffsetSm,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.inkBlack,
                            width: AppDimensions.thinBorderWidth,
                          ),
                        ),
                        child: const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppColors.inkBlack,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Autentikasi Terverifikasi',
                              style: AppTextStyles.labelMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Gunakan akun Firebase Authentication terdaftar untuk mengakses presensi Anda.',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.inkBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXl),
                NeoBrutalistButton(
                  label: 'Masuk ke Akun',
                  trailingIcon: Icons.arrow_forward,
                  backgroundColor: AppColors.softPeach,
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _submit,
                ),
                const SizedBox(height: AppDimensions.spaceXl),
                // Kartu ajakan daftar akun
                NeoBrutalistCard(
                  backgroundColor: AppColors.white,
                  padding: const EdgeInsets.all(AppDimensions.spaceMd),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.butterYellow,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.inkBlack,
                            width: AppDimensions.thinBorderWidth,
                          ),
                        ),
                        child: const Icon(
                          Icons.person_add_alt_1_outlined,
                          size: 20,
                          color: AppColors.inkBlack,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Belum punya akun?',
                              style: AppTextStyles.bodySmall,
                            ),
                            const Text(
                              'Daftarkan Akun Baru',
                              style: AppTextStyles.titleSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceSm),
                      SizedBox(
                        width: 124,
                        child: NeoBrutalistButton(
                          label: 'Daftar',
                          height: 40,
                          backgroundColor: AppColors.skyBlue,
                          onPressed: _isLoading ? null : _openRegister,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                // Catatan penyimpanan lokal
                NeoBrutalistCard(
                  backgroundColor: AppColors.white,
                  borderRadius: AppDimensions.radiusPill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceMd,
                    vertical: AppDimensions.spaceSm,
                  ),
                  shadowOffset: AppDimensions.shadowOffsetSm,
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: AppColors.skyBlue,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.inkBlack,
                            width: AppDimensions.thinBorderWidth,
                          ),
                        ),
                        child: const Icon(
                          Icons.verified_user_outlined,
                          size: 14,
                          color: AppColors.inkBlack,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceSm),
                      Expanded(
                        child: Text(
                          'Data presensi & swafoto disimpan di perangkat.',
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

class _BrandLogoBadge extends StatelessWidget {
  const _BrandLogoBadge();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: AppDimensions.cardDecoration(
            color: AppColors.skyBlue,
            borderRadius: AppDimensions.radiusLg,
            shadowOffset: AppDimensions.shadowOffsetMd,
          ),
          child: const Icon(
            Icons.how_to_reg_rounded,
            size: 34,
            color: AppColors.inkBlack,
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AppColors.butterYellow,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.inkBlack,
                width: AppDimensions.borderWidth,
              ),
            ),
            child: const Icon(
              Icons.verified_outlined,
              size: 14,
              color: AppColors.inkBlack,
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomeBannerCard extends StatelessWidget {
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
                      'SESI PRESENSI',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.inkBlack,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.butterYellow,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.inkBlack,
                    width: AppDimensions.thinBorderWidth,
                  ),
                ),
                child: const Icon(
                  Icons.star_outline_rounded,
                  size: 18,
                  color: AppColors.inkBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          Text('Selamat Datang! 👋', style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            'Masuk dengan akun email yang telah terdaftar untuk mulai mencatat kehadiran hari ini.',
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}
