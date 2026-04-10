import 'package:flutter/material.dart';

/// Premium dark-first color palette for UPI Pay App.
/// Gen-Z inspired — deep purples, vibrant teals, glassmorphism-ready.
class AppColors {
  AppColors._();

  // ─── Backgrounds ───────────────────────────────────────────
  static const Color bgPrimary = Color(0xFF0A0A0F);
  static const Color bgSecondary = Color(0xFF0F0F1A);
  static const Color bgCard = Color(0xFF14141F);
  static const Color bgElevated = Color(0xFF1E1E2E);
  static const Color bgSurface = Color(0xFF1A1A2E);

  // ─── Accents ───────────────────────────────────────────────
  static const Color accent1 = Color(0xFF7C6EF5); // Purple
  static const Color accent2 = Color(0xFF00D2A0); // Teal
  static const Color accentGold = Color(0xFFFFD700); // Gold highlights

  // ─── Gradients ─────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accent1, accent2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF0A0A0F), Color(0xFF1A1035)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E1E3F), Color(0xFF14142A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Status Colors ─────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color danger = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  static const Color pending = Color(0xFFF59E0B);

  // ─── Text ──────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF8F8FF);
  static const Color textSecondary = Color(0xFF9898B0);
  static const Color textTertiary = Color(0xFF6B6B80);
  static const Color textHint = Color(0xFF4A4A5F);

  // ─── Borders & Dividers ────────────────────────────────────
  static const Color border = Color(0xFF2A2A3F);
  static const Color divider = Color(0xFF1F1F30);
  static const Color borderFocus = Color(0xFF7C6EF5);

  // ─── Glassmorphism ─────────────────────────────────────────
  static Color glassWhite = Colors.white.withValues(alpha: 0.05);
  static Color glassBorder = Colors.white.withValues(alpha: 0.1);
  static Color glassOverlay = Colors.white.withValues(alpha: 0.02);

  // ─── Light Mode (alternate) ────────────────────────────────
  static const Color lightBg = Color(0xFFF5F5FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1A1A2E);
  static const Color lightTextSecondary = Color(0xFF6B6B80);

  // ─── Bank Brand Colors ─────────────────────────────────────
  static const Map<String, Color> bankColors = {
    'sbi': Color(0xFF0078D4),
    'hdfc': Color(0xFF004B8D),
    'icici': Color(0xFFFF6600),
    'axis': Color(0xFF97144D),
    'kotak': Color(0xFFED1C24),
    'bob': Color(0xFFF47920),
    'pnb': Color(0xFF1B3A6B),
    'paytm': Color(0xFF00BAF2),
    'gpay': Color(0xFF4285F4),
    'phonepe': Color(0xFF5F259F),
  };
}
