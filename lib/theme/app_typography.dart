import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  static TextStyle _interStyle({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
  }) {
    if (kIsWeb) {
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle get heading1 => _interStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textBlack,
    letterSpacing: 0.5,
  );

  static TextStyle get heading2 => _interStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textBlack,
  );

  static TextStyle get appBarTitle => _interStyle(
    fontSize: 24,
    fontWeight: FontWeight.w900,
    color: Colors.white,
  );

  static TextStyle get bodyLarge => _interStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get bodyMedium =>
      _interStyle(fontSize: 15, color: AppColors.textSecondary);

  static TextStyle get labelMedium => _interStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textBlack,
  );

  static TextStyle get buttonText => _interStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
}
