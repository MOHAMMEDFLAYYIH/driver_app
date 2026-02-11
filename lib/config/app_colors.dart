import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primary = Color(0xFF1A1A2E);        // Deep navy
  static const Color primaryLight = Color(0xFF16213E);    // Lighter navy
  static const Color accent = Color(0xFF0F3460);          // Royal blue
  static const Color accentBright = Color(0xFF00D2FF);    // Cyan accent

  // Status Colors
  static const Color online = Color(0xFF00C853);          // Bright green
  static const Color offline = Color(0xFF9E9E9E);         // Grey
  static const Color error = Color(0xFFFF1744);           // Red
  static const Color warning = Color(0xFFFF9100);         // Orange
  static const Color success = Color(0xFF00E676);         // Green

  // Background
  static const Color background = Color(0xFFF8F9FA);      // Light grey
  static const Color surface = Color(0xFFFFFFFF);          // White
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color textHint = Color(0xFFADB5BD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Misc
  static const Color divider = Color(0xFFE9ECEF);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient onlineGradient = LinearGradient(
    colors: [Color(0xFF00C853), Color(0xFF00E676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
