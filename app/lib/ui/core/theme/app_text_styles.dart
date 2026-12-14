import 'package:flutter/material.dart';

/// Platform-native typography with a compact scale for desktop and mobile.
class AppTextStyles {
  const AppTextStyles._();

  static const TextStyle titleBar = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body1 = TextStyle(fontSize: 16, height: 1.35);

  static const TextStyle body2 = TextStyle(fontSize: 14, height: 1.35);

  static const TextStyle caption = TextStyle(fontSize: 12, height: 1.3);

  static const TextStyle symbolLarge = TextStyle(fontSize: 40, height: 1.1);

  static const TextStyle symbolMedium = TextStyle(fontSize: 26, height: 1.1);
}
