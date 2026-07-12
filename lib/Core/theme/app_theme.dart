import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zewail_community/Core/constants/app_colors.dart';
import 'package:zewail_community/Core/constants/app_sizes.dart';

class AppTheme {
  AppTheme._();

  // ── Text Theme (Cairo — Arabic + Latin) ───────────────────────────
  static TextTheme _buildTextTheme(Color textColor, Color subTextColor) {
    final base = GoogleFonts.cairoTextTheme();
    return base.copyWith(
      displayLarge: GoogleFonts.cairo(
        fontSize: AppSizes.fontHero,
        fontWeight: FontWeight.w800,
        color: textColor,
        letterSpacing: -0.5,
      ),
      displayMedium: GoogleFonts.cairo(
        fontSize: AppSizes.fontXxl,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      headlineLarge: GoogleFonts.cairo(
        fontSize: AppSizes.fontXl,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      headlineMedium: GoogleFonts.cairo(
        fontSize: AppSizes.fontLg,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleLarge: GoogleFonts.cairo(
        fontSize: AppSizes.fontLg,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleMedium: GoogleFonts.cairo(
        fontSize: AppSizes.fontMd,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: GoogleFonts.cairo(
        fontSize: AppSizes.fontMd,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      bodyMedium: GoogleFonts.cairo(
        fontSize: AppSizes.fontSm,
        fontWeight: FontWeight.w400,
        color: subTextColor,
      ),
      bodySmall: GoogleFonts.cairo(
        fontSize: AppSizes.fontXs,
        fontWeight: FontWeight.w400,
        color: subTextColor,
      ),
      labelLarge: GoogleFonts.cairo(
        fontSize: AppSizes.fontMd,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.5,
      ),
    );
  }

  // ── Input Decoration Theme ─────────────────────────────────────────
  static InputDecorationTheme _inputDecorationTheme(
    Color enabledBorder,
    Color focusedBorder,
    Color fillColor,
    Color hintColor,
    Color iconColor,
  ) {
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.md,
      ),
      hintStyle: GoogleFonts.cairo(
        color: hintColor,
        fontSize: AppSizes.fontSm,
      ),
      prefixIconColor: iconColor,
      suffixIconColor: iconColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        borderSide: BorderSide(color: enabledBorder, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        borderSide: BorderSide(color: enabledBorder, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        borderSide: BorderSide(color: focusedBorder, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
    );
  }

  // ── Elevated Button Theme ──────────────────────────────────────────
  static ElevatedButtonThemeData _elevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: AppSizes.fontLg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ── Outlined Button Theme ──────────────────────────────────────────
  static OutlinedButtonThemeData _outlinedButtonTheme(Color borderColor) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: BorderSide(color: borderColor, width: 1.5),
        minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: AppSizes.fontLg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ── Card Theme ─────────────────────────────────────────────────────
  static CardThemeData _cardTheme(Color cardColor) {
    return CardThemeData(
      color: cardColor,
      elevation: AppSizes.cardElevation,
      shadowColor: Colors.black.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
    );
  }

  // ── AppBar Theme ───────────────────────────────────────────────────
  static AppBarTheme _appBarTheme(
    Color background,
    Color foreground,
    Color shadowColor,
  ) {
    return AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: shadowColor,
      centerTitle: true,
      titleTextStyle: GoogleFonts.cairo(
        fontSize: AppSizes.fontLg,
        fontWeight: FontWeight.w700,
        color: foreground,
      ),
      iconTheme: IconThemeData(color: foreground, size: AppSizes.iconMd),
    );
  }

  // ── Bottom Navigation Bar Theme ────────────────────────────────────
  static BottomNavigationBarThemeData _bottomNavTheme(
    Color bg,
    Color selectedColor,
    Color unselectedColor,
  ) {
    return BottomNavigationBarThemeData(
      backgroundColor: bg,
      selectedItemColor: selectedColor,
      unselectedItemColor: unselectedColor,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: GoogleFonts.cairo(
        fontSize: AppSizes.fontXs,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: GoogleFonts.cairo(
        fontSize: AppSizes.fontXs,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  // ── Chip Theme ─────────────────────────────────────────────────────
  static ChipThemeData _chipTheme(Color bg, Color textColor) {
    return ChipThemeData(
      backgroundColor: bg,
      labelStyle: GoogleFonts.cairo(
        fontSize: AppSizes.fontSm,
        color: textColor,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // LIGHT THEME
  // ══════════════════════════════════════════════════════════════════
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        primaryContainer: AppColors.primaryLight,
        secondary: AppColors.accent,
        secondaryContainer: AppColors.accentLight,
        surface: AppColors.lightSurface,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.lightText,
        onError: Colors.white,
        outline: AppColors.lightBorder,
        tertiary: AppColors.accent,
        onTertiary: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.lightBackground,
      textTheme:
          _buildTextTheme(AppColors.lightText, AppColors.lightSubText),
      inputDecorationTheme: _inputDecorationTheme(
        AppColors.lightBorder,
        AppColors.primary,
        AppColors.lightSurface,
        AppColors.lightSubText,
        AppColors.lightIcon,
      ),
      elevatedButtonTheme: _elevatedButtonTheme(),
      outlinedButtonTheme: _outlinedButtonTheme(AppColors.lightBorder),
      cardTheme: _cardTheme(AppColors.lightCard),
      appBarTheme: _appBarTheme(
        AppColors.lightSurface,
        AppColors.lightText,
        Colors.black.withOpacity(0.05),
      ),
      bottomNavigationBarTheme: _bottomNavTheme(
        AppColors.navBarLight,
        AppColors.navItemActive,
        AppColors.navItemInactive,
      ),
      chipTheme: _chipTheme(AppColors.primaryLight.withOpacity(0.12),
          AppColors.primary),
      dividerColor: AppColors.lightDivider,
      dividerTheme: const DividerThemeData(
        color: AppColors.lightDivider,
        thickness: 1,
        space: 0,
      ),
      iconTheme: const IconThemeData(color: AppColors.lightIcon),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        contentTextStyle: GoogleFonts.cairo(fontSize: AppSizes.fontSm),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // DARK THEME
  // ══════════════════════════════════════════════════════════════════
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryLight,
        primaryContainer: AppColors.primary,
        secondary: AppColors.accent,
        secondaryContainer: AppColors.accentLight,
        surface: AppColors.darkSurface,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.darkText,
        onError: Colors.white,
        outline: AppColors.darkBorder,
        tertiary: AppColors.accent,
        onTertiary: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme:
          _buildTextTheme(AppColors.darkText, AppColors.darkSubText),
      inputDecorationTheme: _inputDecorationTheme(
        AppColors.darkBorder,
        AppColors.accent,
        AppColors.darkCard,
        AppColors.darkSubText,
        AppColors.darkIcon,
      ),
      elevatedButtonTheme: _elevatedButtonTheme(),
      outlinedButtonTheme: _outlinedButtonTheme(AppColors.darkBorder),
      cardTheme: _cardTheme(AppColors.darkCard),
      appBarTheme: _appBarTheme(
        AppColors.darkSurface,
        AppColors.darkText,
        Colors.black.withOpacity(0.3),
      ),
      bottomNavigationBarTheme: _bottomNavTheme(
        AppColors.navBarDark,
        AppColors.accent,
        AppColors.navItemInactive,
      ),
      chipTheme: _chipTheme(AppColors.darkCard, AppColors.darkSubText),
      dividerColor: AppColors.darkDivider,
      dividerTheme: const DividerThemeData(
        color: AppColors.darkDivider,
        thickness: 1,
        space: 0,
      ),
      iconTheme: const IconThemeData(color: AppColors.darkIcon),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.accent;
          return Colors.transparent;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        contentTextStyle: GoogleFonts.cairo(
          fontSize: AppSizes.fontSm,
          color: AppColors.darkText,
        ),
      ),
    );
  }
}
