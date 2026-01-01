import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF8B5CF6); // Softer, more vibrant purple (simulating gradient start)
  static const Color secondary = Color(0xFF6D28D9); // Darker purple for gradients
  static const Color background = Color(0xFFF8F7FC); // Very light grey-purple background
  
  static const Color darkBackground = Color(0xFF1E1E2C);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF2D2D3A);
  
  // Soft shadows for "soft card" look
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withAlpha(10), // 0.04 opacity equivalent
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];
}
