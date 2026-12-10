import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../brand/brand_config.dart';

/// Brand + semantic colors.
///
/// Delivery used to run its own deep-indigo palette, deliberately distinct
/// from Admin/Client's green so the three apps didn't read as reskins of
/// each other. Product direction changed that: all three should now share
/// one primary green, so `primary`/`primaryDark` are the exact same seed
/// values Client already ships (`Multi-Store-Client-App/lib/themes/
/// app_theme.dart`'s `brandSeed`/`brandSeedDark`) rather than a new green
/// invented here.
///
/// `primary`, `danger`, `success`, `accent` are fixed constants usable in
/// `const` contexts and in both themes - Client's own theme does the same
/// simplification for `error` (one value shared by both ColorSchemes), and
/// a mid-tone semantic color reads fine on both a white and a near-black
/// surface. `textPrimary`/`textSecondary`/`surface`/`background`/`divider`
/// do need to flip with brightness, so those are resolved through
/// `Theme.of(context)` via the `*Of(context)` helpers below instead of
/// being static constants - see `AppTheme.light`/`AppTheme.dark`.
class AppColors {
  AppColors._();

  // Brand colours come from brand.json via tool/brand/apply_brand.dart.
  static const Color primary = BrandConfig.primary;
  static const Color primaryDark = BrandConfig.primaryDark;
  static const Color accent = BrandConfig.accent;
  static const Color success = Color(0xFF1FAE5E);
  static const Color danger = Color(0xFFE5484D);
  static const Color neutral = Color(0xFF8A8F98);

  static Color primaryOf(BuildContext context) => Theme.of(context).colorScheme.primary;
  static Color textPrimaryOf(BuildContext context) => Theme.of(context).colorScheme.onSurface;
  static Color textSecondaryOf(BuildContext context) =>
      Theme.of(context).colorScheme.onSurfaceVariant;
  static Color surfaceOf(BuildContext context) => Theme.of(context).colorScheme.surface;
  static Color backgroundOf(BuildContext context) => Theme.of(context).scaffoldBackgroundColor;
  static Color dividerOf(BuildContext context) => Theme.of(context).dividerColor;
}

class _LightSurface {
  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF14162B);
  static const Color onSurfaceVariant = Color(0xFF6B6F8C);
  static const Color divider = Color(0xFFE7E8F1);
}

class _DarkSurface {
  static const Color background = Color(0xFF101418);
  static const Color surface = Color(0xFF191E23);
  static const Color onSurface = Color(0xFFF2F3F5);
  static const Color onSurfaceVariant = Color(0xFFA0A7B0);
  static const Color divider = Color(0xFF2A3038);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(
        brightness: Brightness.light,
        seed: AppColors.primary,
        background: _LightSurface.background,
        surface: _LightSurface.surface,
        onSurface: _LightSurface.onSurface,
        onSurfaceVariant: _LightSurface.onSurfaceVariant,
        divider: _LightSurface.divider,
        buttonForegroundOnPrimary: Colors.white,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        seed: AppColors.primaryDark,
        background: _DarkSurface.background,
        surface: _DarkSurface.surface,
        onSurface: _DarkSurface.onSurface,
        onSurfaceVariant: _DarkSurface.onSurfaceVariant,
        divider: _DarkSurface.divider,
        // Dark-mode primary is a bright mint - white text on it reads low
        // contrast, dark background color reads correctly instead.
        buttonForegroundOnPrimary: _DarkSurface.background,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color seed,
    required Color background,
    required Color surface,
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color divider,
    required Color buttonForegroundOnPrimary,
  }) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final colorScheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness).copyWith(
      primary: seed,
      secondary: AppColors.accent,
      error: AppColors.danger,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
    );
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: onSurface,
      displayColor: onSurface,
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      canvasColor: background,
      primaryColor: seed,
      colorScheme: colorScheme,
      textTheme: textTheme,
      dividerColor: divider,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          color: onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: divider),
        ),
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: buttonForegroundOnPrimary,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: seed,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: divider),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: seed,
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? seed : null,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? seed : onSurfaceVariant,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? seed : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? seed.withValues(alpha: 0.4) : null,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: seed, width: 1.5),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: seed,
        unselectedItemColor: onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}

/// Status pill color — used on order cards and the order-detail header.
/// Fixed per-status semantic colors, same reasoning as [AppColors.danger]
/// etc. - readable on both a light and a dark surface without needing a
/// BuildContext, so callers that don't have easy context access (data
/// mapping, not widgets) can still use it.
Color statusColor(String status) {
  switch (status) {
    case 'ready_for_pickup':
      return AppColors.accent;
    case 'rider_assigned':
    case 'picked_up':
    case 'out_for_delivery':
      return AppColors.primary;
    case 'delivered':
      return AppColors.success;
    case 'cancelled':
      return AppColors.danger;
    default:
      return AppColors.neutral;
  }
}
