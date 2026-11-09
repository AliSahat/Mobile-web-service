import 'package:flutter/material.dart';

class AppPalette {
  const AppPalette({required this.isDark});

  final bool isDark;

  static const Color netflixRed = Color(0xFFE50914);
  static const Color netflixRedDark = Color(0xFFB20710);
  static const Color accentGold = Color(0xFFFFB800);

  Color get background =>
      isDark ? const Color(0xFF0F0F14) : const Color(0xFFF6F7FB);

  Color get surface =>
      isDark ? const Color(0xFF1A1A24) : const Color(0xFFFFFFFF);

  Color get surfaceElevated =>
      isDark ? const Color(0xFF242432) : const Color(0xFFEEF0F8);

  Color get textPrimary =>
      isDark ? const Color(0xFFF5F5F7) : const Color(0xFF14141F);

  Color get textSecondary =>
      isDark ? const Color(0xFFA0A0B2) : const Color(0xFF646478);

  Color get border =>
      isDark ? const Color(0xFF2E2E40) : const Color(0xFFE2E4F0);
}
