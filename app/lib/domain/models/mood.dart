import 'package:flutter/material.dart';

import '../../ui/core/theme/app_colors.dart';

@immutable
class Mood {
  const Mood({
    required this.id,
    required this.icon,
    required this.label,
    required this.colorOf,
  });

  final String id;
  final IconData icon;
  final String label;
  final Color Function(AppColors colors) colorOf;
}

class MoodCatalog {
  const MoodCatalog._();

  static const List<Mood> all = [
    Mood(
      id: 'happy',
      icon: Icons.sentiment_satisfied_alt,
      label: 'happy',
      colorOf: _mint,
    ),
    Mood(
      id: 'sleepy',
      icon: Icons.bedtime_outlined,
      label: 'sleepy',
      colorOf: _accent2,
    ),
    Mood(
      id: 'excited',
      icon: Icons.celebration_outlined,
      label: 'excited',
      colorOf: _accent,
    ),
    Mood(
      id: 'sad',
      icon: Icons.sentiment_dissatisfied_outlined,
      label: 'sad',
      colorOf: _sky,
    ),
    Mood(
      id: 'hungry',
      icon: Icons.restaurant_outlined,
      label: 'hungry',
      colorOf: _warn,
    ),
    Mood(
      id: 'gaming',
      icon: Icons.sports_esports_outlined,
      label: 'gaming',
      colorOf: _accent,
    ),
    Mood(
      id: 'working',
      icon: Icons.work_outline,
      label: 'working',
      colorOf: _chromeAlt,
    ),
    Mood(
      id: 'missing_you',
      icon: Icons.people_outline,
      label: 'missing you',
      colorOf: _warn,
    ),
    Mood(id: 'cozy', icon: Icons.home_outlined, label: 'cozy', colorOf: _mint),
    Mood(
      id: 'meh',
      icon: Icons.sentiment_neutral,
      label: 'meh',
      colorOf: _chromeAlt,
    ),
  ];

  static Mood byId(String? id) {
    return all.firstWhere((m) => m.id == id, orElse: () => all.first);
  }

  static Color _mint(AppColors c) => c.mint;
  static Color _sky(AppColors c) => c.sky;
  static Color _warn(AppColors c) => c.warn;
  static Color _accent(AppColors c) => c.accent;
  static Color _accent2(AppColors c) => c.accent2;
  static Color _chromeAlt(AppColors c) => c.chromeAlt;
}
