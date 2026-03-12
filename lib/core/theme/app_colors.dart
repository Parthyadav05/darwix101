import 'package:flutter/material.dart';

class AppColors {
  static const Color primarySeed = Color(0xFF0EA5E9);

  static const Color userBubbleLight = Color(0xFF0284C7);
  static const Color userBubbleLightEnd = Color(0xFF0EA5E9);
  static const Color userBubbleDark = Color(0xFF0369A1);
  static const Color userBubbleDarkEnd = Color(0xFF0284C7);

  static const Color aiBubbleLight = Color(0xFFF8FAFC);
  static const Color aiBubbleDark = Color(0xFF1E293B);

  static const Color errorColor = Color(0xFFEF4444);

  static const Color aiAccent = Color(0xFFF59E0B);
  static const Color userAccent = Color(0xFF0EA5E9);

  static const Color chatBgLight = Color(0xFFF0F9FF);
  static const Color chatBgDark = Color(0xFF0F172A);

  static const Color inputBgLight = Color(0xFFFFFFFF);
  static const Color inputBgDark = Color(0xFF1E293B);

  static const Color gradientStart = Color(0xFF0EA5E9);
  static const Color gradientEnd = Color(0xFF06B6D4);

  static Gradient get userBubbleGradientLight => const LinearGradient(
        colors: [Color(0xFF0284C7), Color(0xFF0EA5E9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static Gradient get userBubbleGradientDark => const LinearGradient(
        colors: [Color(0xFF0369A1), Color(0xFF0284C7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static Gradient get appBarGradient => const LinearGradient(
        colors: [Color(0xFF0369A1), Color(0xFF0EA5E9), Color(0xFF06B6D4)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
}
