import 'package:flutter/material.dart';

/// Rozewail — Brand Color Palette
/// Primary: Teal (#00AEC7) | Accent: Orange (#F07020)
class AppColors {
  AppColors._();

  // ── Brand / Primary (Teal) ───────────────────────────────────────
  static const Color primary      = Color(0xFF00AEC7);
  static const Color primaryDark  = Color(0xFF006F85);
  static const Color primaryLight = Color(0xFF4DD4E8);

  // ── Brand / Accent (Orange) ──────────────────────────────────────
  static const Color accent       = Color(0xFFF07020);
  static const Color accentLight  = Color(0xFFFF9F5C);

  // ── Light Theme ───────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF4F8FA);
  static const Color lightSurface    = Color(0xFFFFFFFF);
  static const Color lightCard       = Color(0xFFFFFFFF);
  static const Color lightBorder     = Color(0xFFDDE8ED);
  static const Color lightText       = Color(0xFF0D2030);
  static const Color lightSubText    = Color(0xFF5A7383);
  static const Color lightIcon       = Color(0xFF3D5A6C);
  static const Color lightDivider    = Color(0xFFE8F0F3);

  // ── Dark Theme ────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0A1520);
  static const Color darkSurface    = Color(0xFF121E28);
  static const Color darkCard       = Color(0xFF182534);
  static const Color darkBorder     = Color(0xFF263545);
  static const Color darkText       = Color(0xFFDDEEF5);
  static const Color darkSubText    = Color(0xFF7A99A8);
  static const Color darkIcon       = Color(0xFF7A99A8);
  static const Color darkDivider    = Color(0xFF1E2F3E);

  // ── Semantic ──────────────────────────────────────────────────────
  static const Color success = Color(0xFF1FAF6E);
  static const Color error   = Color(0xFFE03A3A);
  static const Color warning = Color(0xFFF07020);
  static const Color info    = Color(0xFF00AEC7);

  // ── Glass / Overlay ───────────────────────────────────────────────
  static const Color glassLight  = Color(0x40FFFFFF);
  static const Color glassDark   = Color(0x26000000);
  static const Color overlayDark = Color(0x80000000);

  // ── Navigation ────────────────────────────────────────────────────
  static const Color navBarLight      = Color(0xFFFFFFFF);
  static const Color navBarDark       = Color(0xFF121E28);
  static const Color navItemActive    = primary;
  static const Color navItemInactive  = Color(0xFF7A99A8);

  // ── Gradients ─────────────────────────────────────────────────────

  /// Header / AppBar hero — dark teal → teal
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary],
  );

  /// Brand signature — teal → orange (matches the logo split)
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, accent],
  );

  /// Buttons / highlights — teal diagonal
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  /// Card background fallback — teal shades
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF007A92), Color(0xFF00AEC7)],
  );

  /// Accent / CTA — orange shades
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accentLight],
  );
}
