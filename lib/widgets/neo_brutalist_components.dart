import 'package:attendance_app/theme/app_colors.dart';
import 'package:attendance_app/theme/app_dimensions.dart';
import 'package:attendance_app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Kartu bergaya Neo-Brutalist dengan garis tepi 2px dan bayangan keras.
class NeoBrutalistCard extends StatelessWidget {
  const NeoBrutalistCard({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.white,
    this.padding = const EdgeInsets.all(AppDimensions.spaceLg),
    this.borderRadius = AppDimensions.radiusLg,
    this.shadowOffset = AppDimensions.shadowOffsetMd,
    this.onTap,
  });

  final Widget child;
  final Color backgroundColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Offset shadowOffset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final container = Container(
      padding: padding,
      decoration: AppDimensions.cardDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
        shadowOffset: shadowOffset,
      ),
      child: child,
    );

    if (onTap == null) return container;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: container,
      ),
    );
  }
}

/// Tombol utama berbentuk pil dengan latar pastel dan bayangan keras.
class NeoBrutalistButton extends StatelessWidget {
  const NeoBrutalistButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = AppColors.softPeach,
    this.foregroundColor = AppColors.inkBlack,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.height = AppDimensions.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;
    final effectiveBg = isEnabled ? backgroundColor : AppColors.surfaceMuted;
    final effectiveFg = isEnabled ? foregroundColor : AppColors.mutedGray;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(
          color: isEnabled ? AppColors.inkBlack : AppColors.mutedGray,
          width: AppDimensions.borderWidth,
        ),
        boxShadow: isEnabled
            ? AppDimensions.hardShadow(offset: AppDimensions.shadowOffsetMd)
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceXl),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: effectiveFg,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 18, color: effectiveFg),
                          const SizedBox(width: AppDimensions.spaceSm),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: effectiveFg,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (trailingIcon != null) ...[
                          const SizedBox(width: AppDimensions.spaceSm),
                          Icon(trailingIcon, size: 18, color: effectiveFg),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol sekunder bergaya outline dengan latar putih/krim dan bayangan keras.
class NeoBrutalistOutlinedButton extends StatelessWidget {
  const NeoBrutalistOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = AppColors.white,
    this.foregroundColor = AppColors.inkBlack,
    this.icon,
    this.isLoading = false,
    this.height = AppDimensions.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) {
    return NeoBrutalistButton(
      label: label,
      onPressed: onPressed,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      icon: icon,
      isLoading: isLoading,
      height: height,
    );
  }
}

/// Kolom input teks bergaya Neo-Brutalist dengan border tegas dan bayangan keras.
class NeoBrutalistTextField extends StatelessWidget {
  const NeoBrutalistTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.validator,
    this.textInputAction,
    this.enabled = true,
    this.helperBadge,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final bool enabled;
  final String? helperBadge;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (prefixIcon != null) ...[
              Icon(prefixIcon, size: 16, color: AppColors.inkBlack),
              const SizedBox(width: AppDimensions.spaceXs),
            ],
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelLarge,
              ),
            ),
            if (helperBadge != null)
              Text(
                helperBadge!,
                style: AppTextStyles.labelSmall,
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSm),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            boxShadow: AppDimensions.hardShadow(
              offset: AppDimensions.shadowOffsetSm,
            ),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            textInputAction: textInputAction,
            enabled: enabled,
            validator: validator,
            style: AppTextStyles.bodyMedium,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, size: 20, color: AppColors.mutedGray)
                  : null,
              suffixIcon: suffixIcon,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tombol ikon seragam dengan border 2px dan bayangan keras kecil.
class NeoBrutalistIconButton extends StatelessWidget {
  const NeoBrutalistIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor = AppColors.white,
    this.iconColor = AppColors.inkBlack,
    this.size = AppDimensions.iconButtonSize,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color backgroundColor;
  final Color iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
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
          customBorder: const CircleBorder(),
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Header halaman standar dengan judul, subjudul opsional, dan aksi kanan.
class NeoBrutalistPageHeader extends StatelessWidget {
  const NeoBrutalistPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: AppDimensions.spaceMd),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppDimensions.spaceMd),
          trailing!,
        ],
      ],
    );
  }
}
