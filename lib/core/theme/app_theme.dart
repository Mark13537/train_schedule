import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:train_schedule/core/constants/app_constants.dart';
import 'package:train_schedule/core/constants/station_constants.dart';

class AppTheme {
  static final _fontFamily = GoogleFonts.inter().fontFamily;

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        fontFamily: _fontFamily,
        scaffoldBackgroundColor: AppColors.background,
        cardColor: AppColors.surface,
        dividerColor: AppColors.border,
        extensions: const [BerthColors.light],
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        fontFamily: _fontFamily,
        extensions: const [BerthColors.dark],
      );
}

@immutable
class BerthColors extends ThemeExtension<BerthColors> {
  const BerthColors({
    required this.lower,
    required this.middle,
    required this.upper,
    required this.sideLower,
    required this.sideUpper,
    required this.unknown,
  });

  final Color lower;
  final Color middle;
  final Color upper;
  final Color sideLower;
  final Color sideUpper;
  final Color unknown;

  static const light = BerthColors(
    lower: AppColors.available,
    middle: AppColors.warning,
    upper: Color(0xFFEA580C),
    sideLower: Color(0xFF1877CF),
    sideUpper: Color(0xFF7C3AED),
    unknown: AppColors.textSecondary,
  );

  static const dark = BerthColors(
    lower: Color(0xFF4ADE80),
    middle: Color(0xFFFBBF24),
    upper: Color(0xFFFB923C),
    sideLower: Color(0xFF60A5FA),
    sideUpper: Color(0xFFA78BFA),
    unknown: Color(0xFF94A3B8),
  );

  Color forTypeCode(String? code) => switch (berthTypeCode(code)) {
        'L' => lower,
        'M' => middle,
        'U' => upper,
        'R' => sideLower,
        'P' => sideUpper,
        _ => unknown,
      };

  @override
  BerthColors copyWith({
    Color? lower,
    Color? middle,
    Color? upper,
    Color? sideLower,
    Color? sideUpper,
    Color? unknown,
  }) =>
      BerthColors(
        lower: lower ?? this.lower,
        middle: middle ?? this.middle,
        upper: upper ?? this.upper,
        sideLower: sideLower ?? this.sideLower,
        sideUpper: sideUpper ?? this.sideUpper,
        unknown: unknown ?? this.unknown,
      );

  @override
  BerthColors lerp(BerthColors? other, double t) {
    if (other == null) return this;
    return BerthColors(
      lower: Color.lerp(lower, other.lower, t)!,
      middle: Color.lerp(middle, other.middle, t)!,
      upper: Color.lerp(upper, other.upper, t)!,
      sideLower: Color.lerp(sideLower, other.sideLower, t)!,
      sideUpper: Color.lerp(sideUpper, other.sideUpper, t)!,
      unknown: Color.lerp(unknown, other.unknown, t)!,
    );
  }
}
