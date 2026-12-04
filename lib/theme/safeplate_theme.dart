import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum SafePlateThemeMode {
  emeraldLight,
  midnightDark,
  highContrast,
  floral,
  oceanBreeze,
}

extension SafePlateThemeModeX on SafePlateThemeMode {
  String get label {
    switch (this) {
      case SafePlateThemeMode.emeraldLight:
        return 'Emerald Light';
      case SafePlateThemeMode.midnightDark:
        return 'Midnight Dark';
      case SafePlateThemeMode.highContrast:
        return 'High Contrast';
      case SafePlateThemeMode.floral:
        return 'Botanical Floral';
      case SafePlateThemeMode.oceanBreeze:
        return 'Ocean Breeze';
    }
  }

  String get subtitle {
    switch (this) {
      case SafePlateThemeMode.emeraldLight:
        return 'Clean light mode';
      case SafePlateThemeMode.midnightDark:
        return 'Calm low-glare dark';
      case SafePlateThemeMode.highContrast:
        return 'Maximum readability';
      case SafePlateThemeMode.floral:
        return 'Soft rose & plum';
      case SafePlateThemeMode.oceanBreeze:
        return 'Crisp coastal blue';
    }
  }

  bool get isDark =>
      this == SafePlateThemeMode.midnightDark ||
      this == SafePlateThemeMode.highContrast;
}

class SafePlatePalette extends ThemeExtension<SafePlatePalette> {
  const SafePlatePalette({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.accentText,
    required this.primaryTint,
    required this.onPrimaryTint,
    required this.warning,
    required this.onWarning,
    required this.warningTint,
    required this.onWarningTint,
    required this.danger,
    required this.onDanger,
    required this.dangerTint,
    required this.onDangerTint,
    required this.dangerBorder,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.textSecondary,
    required this.outline,
    required this.outlineVariant,
    required this.cardShadow,
  });

  final Brightness brightness;
  final Color primary;
  final Color onPrimary;
  final Color accentText;
  final Color primaryTint;
  final Color onPrimaryTint;

  final Color warning;
  final Color onWarning;
  final Color warningTint;
  final Color onWarningTint;

  final Color danger;
  final Color onDanger;
  final Color dangerTint;
  final Color onDangerTint;
  final Color dangerBorder;

  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color surfaceVariant;
  final Color onSurfaceVariant;
  final Color textSecondary;
  final Color outline;
  final Color outlineVariant;
  final List<BoxShadow> cardShadow;

  static const emeraldLight = SafePlatePalette(
    brightness: Brightness.light,
    primary: Color(0xFF10B981),
    onPrimary: Color(0xFF002113),
    accentText: Color(0xFF006C49),
    primaryTint: Color(0xFFECFDF5),
    onPrimaryTint: Color(0xFF005236),
    warning: Color(0xFFF59E0B),
    onWarning: Color(0xFF2A1700),
    warningTint: Color(0xFFFEF3C7),
    onWarningTint: Color(0xFF653E00),
    danger: Color(0xFFEF4444),
    onDanger: Color(0xFFFFFFFF),
    dangerTint: Color(0xFFFEF2F2),
    onDangerTint: Color(0xFF930013),
    dangerBorder: Color(0xFFDC2626),
    background: Color(0xFFF8FAFC),
    onBackground: Color(0xFF0F172A),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    surfaceVariant: Color(0xFFF1F5F9),
    onSurfaceVariant: Color(0xFF475569),
    textSecondary: Color(0xFF64748B),
    outline: Color(0xFFE2E8F0),
    outlineVariant: Color(0xFFCBD5E1),
    cardShadow: [
      BoxShadow(
        color: Color(0x0A0F172A),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );

  static const midnightDark = SafePlatePalette(
    brightness: Brightness.dark,
    primary: Color(0xFF34D399),
    onPrimary: Color(0xFF002113),
    accentText: Color(0xFF6EE7B7),
    primaryTint: Color(0xFF064E3B),
    onPrimaryTint: Color(0xFFD1FAE5),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF291800),
    warningTint: Color(0xFF451A03),
    onWarningTint: Color(0xFFFDE68A),
    danger: Color(0xFFF87171),
    onDanger: Color(0xFF450A0A),
    dangerTint: Color(0xFF450A0A),
    onDangerTint: Color(0xFFFECACA),
    dangerBorder: Color(0xFFF87171),
    background: Color(0xFF0B1120),
    onBackground: Color(0xFFF1F5F9),
    surface: Color(0xFF162032),
    onSurface: Color(0xFFF1F5F9),
    surfaceVariant: Color(0xFF1E293B),
    onSurfaceVariant: Color(0xFFCBD5E1),
    textSecondary: Color(0xFF94A3B8),
    outline: Color(0xFF334155),
    outlineVariant: Color(0xFF475569),
    cardShadow: [
      BoxShadow(
        color: Color(0x33000000),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );

  static const highContrast = SafePlatePalette(
    brightness: Brightness.dark,
    primary: Color(0xFF00E676),
    onPrimary: Color(0xFF000000),
    accentText: Color(0xFF69F0AE),
    primaryTint: Color(0xFF003820),
    onPrimaryTint: Color(0xFFE0FFE9),
    warning: Color(0xFFFFD54F),
    onWarning: Color(0xFF000000),
    warningTint: Color(0xFF3E2700),
    onWarningTint: Color(0xFFFFF3C4),
    danger: Color(0xFFFF6E6E),
    onDanger: Color(0xFF000000),
    dangerTint: Color(0xFF4A000A),
    onDangerTint: Color(0xFFFFE5E8),
    dangerBorder: Color(0xFFFF8A8A),
    background: Color(0xFF000000),
    onBackground: Color(0xFFFFFFFF),
    surface: Color(0xFF121212),
    onSurface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFF1F1F1F),
    onSurfaceVariant: Color(0xFFE2E8F0),
    textSecondary: Color(0xFFD1D5DB),
    outline: Color(0xFF6B7280),
    outlineVariant: Color(0xFF9CA3AF),
    cardShadow: [],
  );

  static const floral = SafePlatePalette(
    brightness: Brightness.light,
    primary: Color(0xFFDB2777),
    onPrimary: Color(0xFFFFFFFF),
    accentText: Color(0xFF9D174D),
    primaryTint: Color(0xFFFDF2F8),
    onPrimaryTint: Color(0xFF831843),
    warning: Color(0xFFD97706),
    onWarning: Color(0xFFFFFFFF),
    warningTint: Color(0xFFFEF3C7),
    onWarningTint: Color(0xFF78350F),
    danger: Color(0xFFE11D48),
    onDanger: Color(0xFFFFFFFF),
    dangerTint: Color(0xFFFFF1F2),
    onDangerTint: Color(0xFF881337),
    dangerBorder: Color(0xFFE11D48),
    background: Color(0xFFFDF7FA),
    onBackground: Color(0xFF2D1622),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF2D1622),
    surfaceVariant: Color(0xFFF5E9EF),
    onSurfaceVariant: Color(0xFF5C3848),
    textSecondary: Color(0xFF734D5E),
    outline: Color(0xFFEBD6E0),
    outlineVariant: Color(0xFFD8B8C7),
    cardShadow: [
      BoxShadow(
        color: Color(0x0D831843),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );

  static const oceanBreeze = SafePlatePalette(
    brightness: Brightness.light,
    primary: Color(0xFF0284C7),
    onPrimary: Color(0xFFFFFFFF),
    accentText: Color(0xFF0369A1),
    primaryTint: Color(0xFFE0F2FE),
    onPrimaryTint: Color(0xFF0C4A6E),
    warning: Color(0xFFD97706),
    onWarning: Color(0xFFFFFFFF),
    warningTint: Color(0xFFFEF3C7),
    onWarningTint: Color(0xFF78350F),
    danger: Color(0xFFDC2626),
    onDanger: Color(0xFFFFFFFF),
    dangerTint: Color(0xFFFEF2F2),
    onDangerTint: Color(0xFF991B1B),
    dangerBorder: Color(0xFFDC2626),
    background: Color(0xFFF0F9FF),
    onBackground: Color(0xFF0F172A),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    surfaceVariant: Color(0xFFE0F2FE),
    onSurfaceVariant: Color(0xFF334155),
    textSecondary: Color(0xFF475569),
    outline: Color(0xFFBAE6FD),
    outlineVariant: Color(0xFF7DD3FC),
    cardShadow: [
      BoxShadow(
        color: Color(0x0A0369A1),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );

  static SafePlatePalette ofMode(SafePlateThemeMode mode) {
    switch (mode) {
      case SafePlateThemeMode.emeraldLight:
        return emeraldLight;
      case SafePlateThemeMode.midnightDark:
        return midnightDark;
      case SafePlateThemeMode.highContrast:
        return highContrast;
      case SafePlateThemeMode.floral:
        return floral;
      case SafePlateThemeMode.oceanBreeze:
        return oceanBreeze;
    }
  }

  @override
  SafePlatePalette copyWith({Brightness? brightness}) => this;

  @override
  SafePlatePalette lerp(ThemeExtension<SafePlatePalette>? other, double t) {
    if (other is! SafePlatePalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension SafePlateThemeContext on BuildContext {
  SafePlatePalette get palette =>
      Theme.of(this).extension<SafePlatePalette>() ??
      SafePlatePalette.emeraldLight;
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

/// Typography tokens pairing Plus Jakarta Sans (headings) and Inter (body/labels).
class AppTypography {
  AppTypography._();

  static TextStyle displayLgMobile({Color? color}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle headlineLg({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle headlineMd({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 26 / 20,
        letterSpacing: -0.15,
        color: color,
      );

  static TextStyle titleLg({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle titleMd({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyLg({Color? color}) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyMd({Color? color}) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 21 / 14,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodySm({Color? color}) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 18 / 12,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelLg({Color? color}) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle labelMd({Color? color}) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: color,
      );

  static TextStyle labelSm({Color? color}) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0.3,
        color: color,
      );
}

class SafePlateTheme {
  SafePlateTheme._();

  static ThemeData fromMode(SafePlateThemeMode mode) {
    final p = SafePlatePalette.ofMode(mode);
    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      scaffoldBackgroundColor: p.background,
      extensions: [p],
      colorScheme: ColorScheme(
        brightness: p.brightness,
        primary: p.primary,
        onPrimary: p.onPrimary,
        primaryContainer: p.primaryTint,
        onPrimaryContainer: p.onPrimaryTint,
        secondary: p.accentText,
        onSecondary: p.surface,
        surface: p.surface,
        onSurface: p.onSurface,
        surfaceContainerHighest: p.surfaceVariant,
        onSurfaceVariant: p.onSurfaceVariant,
        outline: p.outline,
        outlineVariant: p.outlineVariant,
        error: p.danger,
        onError: p.onDanger,
        errorContainer: p.dangerTint,
        onErrorContainer: p.onDangerTint,
      ),
      textTheme: TextTheme(
        displaySmall: AppTypography.displayLgMobile(color: p.onBackground),
        headlineLarge: AppTypography.headlineLg(color: p.onBackground),
        headlineMedium: AppTypography.headlineMd(color: p.onBackground),
        titleLarge: AppTypography.titleLg(color: p.onSurface),
        titleMedium: AppTypography.titleMd(color: p.onSurface),
        bodyLarge: AppTypography.bodyLg(color: p.onSurface),
        bodyMedium: AppTypography.bodyMd(color: p.onSurface),
        bodySmall: AppTypography.bodySm(color: p.textSecondary),
        labelLarge: AppTypography.labelLg(color: p.onSurface),
        labelMedium: AppTypography.labelMd(color: p.onSurface),
        labelSmall: AppTypography.labelSm(color: p.onSurface),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.surfaceVariant,
        contentTextStyle: AppTypography.bodyMd(color: p.onSurface),
        actionTextColor: p.accentText,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return p.primary;
          }
          return p.surface;
        }),
        checkColor: WidgetStateProperty.all(p.onPrimary),
        side: BorderSide(color: p.outlineVariant, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        inactiveTrackColor: p.surfaceVariant,
        thumbColor: p.primary,
        overlayColor: p.primary.withValues(alpha: 0.15),
        trackHeight: 6,
      ),
    );
  }
}
