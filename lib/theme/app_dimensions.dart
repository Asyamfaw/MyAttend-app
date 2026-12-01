import 'package:attendance_app/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Konstanta jarak, radius, garis tepi, dan bayangan keras Neo-Brutalism.
abstract final class AppDimensions {
  // Jarak (spacing)
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 20;
  static const double spaceXxl = 24;

  // Ketebalan garis tepi
  static const double borderWidth = 2.0;
  static const double thinBorderWidth = 1.5;

  // Radius sudut
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 24;
  static const double radiusPill = 999;

  // Ukuran komponen standar
  static const double buttonHeight = 52;
  static const double iconButtonSize = 42;

  // Bayangan keras (hard offset shadow)
  static const Offset shadowOffsetSm = Offset(2, 2);
  static const Offset shadowOffsetMd = Offset(3, 3);
  static const Offset shadowOffsetLg = Offset(4, 4);

  /// Menghasilkan daftar [BoxShadow] bergaya Neo-Brutalist tanpa blur.
  static List<BoxShadow> hardShadow({
    Offset offset = shadowOffsetMd,
    Color color = AppColors.inkBlack,
  }) {
    return [
      BoxShadow(
        color: color,
        offset: offset,
        blurRadius: 0,
        spreadRadius: 0,
      ),
    ];
  }

  /// Dekorasi standar kartu Neo-Brutalist.
  static BoxDecoration cardDecoration({
    Color color = AppColors.white,
    double borderRadius = radiusLg,
    Offset shadowOffset = shadowOffsetMd,
    Color borderColor = AppColors.inkBlack,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: hardShadow(offset: shadowOffset, color: borderColor),
    );
  }
}
