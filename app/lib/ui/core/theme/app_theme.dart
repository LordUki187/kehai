import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData dark() {
    const c = AppColors.dark;
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: c.bg,
      colorScheme: ColorScheme(
        brightness: Brightness.dark,
        primary: c.accent,
        onPrimary: c.bg,
        secondary: c.accent2,
        onSecondary: c.bg,
        surface: c.surface,
        onSurface: c.ink,
        error: c.warn,
        onError: c.bg,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: c.border,
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: c.border),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      textTheme: const TextTheme(
        titleLarge: AppTextStyles.heading,
        bodyLarge: AppTextStyles.body1,
        bodyMedium: AppTextStyles.body2,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.button,
      ).apply(bodyColor: c.ink, displayColor: c.ink),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.accent, width: 2),
        ),
        labelStyle: AppTextStyles.body2.copyWith(color: c.mutedInk),
        hintStyle: AppTextStyles.body2.copyWith(color: c.mutedInk),
      ),
      focusColor: c.accent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent2.withValues(alpha: 0.3),
        selectionHandleColor: c.accent,
      ),
    );

    return base.copyWith(extensions: const [AppColorsTheme(c)]);
  }
}
