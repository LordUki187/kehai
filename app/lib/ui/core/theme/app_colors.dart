import 'package:flutter/material.dart';

/// Shared color tokens for Kehai's ambient dark interface.
class AppColors {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.chrome,
    required this.chromeAlt,
    required this.accent,
    required this.accent2,
    required this.ink,
    required this.mutedInk,
    required this.border,
    required this.mint,
    required this.sky,
    required this.warn,
  });

  final Color bg;
  final Color surface;
  final Color chrome;
  final Color chromeAlt;
  final Color accent;
  final Color accent2;
  final Color ink;
  final Color mutedInk;
  final Color border;
  final Color mint;
  final Color sky;
  final Color warn;

  static const dark = AppColors(
    bg: Color(0xFF18141D),
    surface: Color(0xFF251F2B),
    chrome: Color(0xFF332A39),
    chromeAlt: Color(0xFF514158),
    accent: Color(0xFFD98BB8),
    accent2: Color(0xFFC7A6D1),
    ink: Color(0xFFF4EDF3),
    mutedInk: Color(0xFFBDAEBD),
    border: Color(0xFF473A4D),
    mint: Color(0xFF8FCBB4),
    sky: Color(0xFF93B8DE),
    warn: Color(0xFFE39BA0),
  );
}

extension AppColorsContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColorsTheme>()?.colors ?? AppColors.dark;
}

class AppColorsTheme extends ThemeExtension<AppColorsTheme> {
  const AppColorsTheme(this.colors);

  final AppColors colors;

  @override
  AppColorsTheme copyWith({AppColors? colors}) =>
      AppColorsTheme(colors ?? this.colors);

  @override
  AppColorsTheme lerp(ThemeExtension<AppColorsTheme>? other, double t) {
    if (other is! AppColorsTheme) return this;
    return t < 0.5 ? this : other;
  }
}
