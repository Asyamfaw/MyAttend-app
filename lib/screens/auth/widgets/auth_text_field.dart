import 'package:attendance_app/widgets/neo_brutalist_components.dart';
import 'package:flutter/material.dart';

/// Kolom input teks standar untuk layar autentikasi bergaya Neo-Brutalist.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.textInputAction,
    this.enabled = true,
    this.helperBadge,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final bool enabled;
  final String? helperBadge;

  @override
  Widget build(BuildContext context) {
    return NeoBrutalistTextField(
      controller: controller,
      label: label,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      textInputAction: textInputAction,
      enabled: enabled,
      helperBadge: helperBadge,
    );
  }
}
