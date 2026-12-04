import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Exact color tokens from the SafePlate Design System.
class AppColors {
  AppColors._();

  // Brand & Semantic
  static const Color freshEmerald = Color(0xFF10B981);
  static const Color onFreshEmerald = Color(0xFF002113);
  static const Color emeraldText = Color(0xFF006C49);
  static const Color primaryTint = Color(0xFFECFDF5);
  static const Color onPrimaryTint = Color(0xFF005236);

  static const Color warning = Color(0xFFF59E0B);
  static const Color onWarning = Color(0xFF2A1700);
  static const Color warningTint = Color(0xFFFEF3C7);
  static const Color onWarningTint = Color(0xFF653E00);

  static const Color danger = Color(0xFFEF4444);
  static const Color onDanger = Color(0xFF410004);
  static const Color dangerTint = Color(0xFFFEF2F2);
  static const Color onDangerTint = Color(0xFF930013);
  static const Color dangerBorder = Color(0xFFDC2626);

  // Light Neutral Hierarchy
  static const Color background = Color(0xFFF8FAFC);
  static const Color onBackground = Color(0xFF0F172A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF0F172A);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color onSurfaceVariant = Color(0xFF475569);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color outline = Color(0xFFE2E8F0);
  static const Color outlineVariant = Color(0xFFCBD5E1);
}

/// 4px / 8px spacing rhythm from the SafePlate Design System.
class AppSpacing {
  AppSpacing._();

  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 20;
  static const double section = 24;
  static const double pageMargin = 16;
}

/// Three-tier radius hierarchy from the SafePlate Design System.
class AppRadii {
  AppRadii._();

  static const double sm = 8;
  static const double md = 12; // Buttons & text inputs
  static const double lg = 16; // Cards & containers
  static const double xl = 20;
  static const double full = 9999; // Pills & filter chips
}

/// Soft ambient shadow matching `0 4px 12px rgba(15, 23, 42, 0.04)`.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}

/// Motion durations from the SafePlate Design System.
class AppMotion {
  AppMotion._();

  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 240);
  static const Duration surfaceExit = Duration(milliseconds: 160);
}

/// Typography tokens pairing Plus Jakarta Sans (headings) and Inter (body/labels).
class AppTypography {
  AppTypography._();

  static TextStyle displayLgMobile({Color color = AppColors.onBackground}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle headlineLg({Color color = AppColors.onBackground}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle headlineMd({Color color = AppColors.onBackground}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 26 / 20,
        letterSpacing: -0.15,
        color: color,
      );

  static TextStyle titleLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle titleMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 21 / 14,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodySm({Color color = AppColors.textSecondary}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 18 / 12,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle labelMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: color,
      );

  static TextStyle labelSm({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0.3,
        color: color,
      );
}

class SafePlateTheme {
  SafePlateTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.freshEmerald,
        onPrimary: AppColors.onFreshEmerald,
        primaryContainer: AppColors.primaryTint,
        onPrimaryContainer: AppColors.onPrimaryTint,
        secondary: AppColors.emeraldText,
        onSecondary: AppColors.surface,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        surfaceContainerHighest: AppColors.surfaceVariant,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        error: AppColors.danger,
        onError: AppColors.onDanger,
        errorContainer: AppColors.dangerTint,
        onErrorContainer: AppColors.onDangerTint,
      ),
      textTheme: TextTheme(
        displaySmall: AppTypography.displayLgMobile(),
        headlineLarge: AppTypography.headlineLg(),
        headlineMedium: AppTypography.headlineMd(),
        titleLarge: AppTypography.titleLg(),
        titleMedium: AppTypography.titleMd(),
        bodyLarge: AppTypography.bodyLg(),
        bodyMedium: AppTypography.bodyMd(),
        bodySmall: AppTypography.bodySm(),
        labelLarge: AppTypography.labelLg(),
        labelMedium: AppTypography.labelMd(),
        labelSmall: AppTypography.labelSm(),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.freshEmerald;
          }
          return AppColors.surface;
        }),
        checkColor: WidgetStateProperty.all(AppColors.onFreshEmerald),
        side: const BorderSide(color: AppColors.outlineVariant, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.freshEmerald,
        inactiveTrackColor: AppColors.surfaceVariant,
        thumbColor: AppColors.freshEmerald,
        overlayColor: AppColors.freshEmerald.withValues(alpha: 0.15),
        trackHeight: 6,
      ),
    );
  }
}
