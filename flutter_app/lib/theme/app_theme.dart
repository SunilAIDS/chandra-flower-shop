import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for Chandra Flower Shop (design system v2).
/// Royal Cobalt + Violet + Marigold Orange, Gelasio/Lato/Spline Sans Mono.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF2457D6);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFDCE1FF);
  static const onPrimaryContainer = Color(0xFF00164D);

  static const secondary = Color(0xFF7952C7);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFEADDFF);
  static const onSecondaryContainer = Color(0xFF25005A);

  static const accentOrange = Color(0xFFFF8A35);
  static const onAccentOrange = Color(0xFF321300);
  static const accentOrangeContainer = Color(0xFFFFEDE5);
  static const onAccentOrangeContainer = Color(0xFF743500);

  static const background = Color(0xFFF8F9FF);
  static const onBackground = Color(0xFF20243A);
  static const surface = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFF20243A);
  static const surfaceSubtle = Color(0xFFF0F0FB);
  static const onSurfaceSubtle = Color(0xFF5D6172);

  static const textPrimary = Color(0xFF20243A);
  static const textSecondary = Color(0xFF5D6172);
  static const border = Color(0xFFE8EAF3);

  static const success = Color(0xFF22A06B);
  static const successContainer = Color(0xFFE3F6ED);
  static const onSuccessContainer = Color(0xFF003822);

  static const error = Color(0xFFE5484D);
  static const errorContainer = Color(0xFFFFEDEB);
  static const onErrorContainer = Color(0xFF92011A);

  static const whatsapp = Color(0xFF25D366);

  /// Signature gradient — hero banners, CTA press states, splash logo ring only.
  static const signatureGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const festivalGradient = LinearGradient(
    colors: [Color(0xFFFFEDE5), Color(0x33FF8A35), Color(0x4DFF8A35)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Blue-tinted ambient shadows — never neutral gray.
class AppShadow {
  AppShadow._();

  static List<BoxShadow> get card => const [
        BoxShadow(color: Color(0x142457D6), blurRadius: 24, offset: Offset(0, 8)),
      ];

  static List<BoxShadow> get cardSoft => const [
        BoxShadow(color: Color(0x0F2457D6), blurRadius: 24, offset: Offset(0, 8)),
      ];

  static List<BoxShadow> get elevatedCta => const [
        BoxShadow(color: Color(0x332457D6), blurRadius: 24, offset: Offset(0, 8)),
      ];

  static List<BoxShadow> get floatingNav => const [
        BoxShadow(color: Color(0x1F2457D6), blurRadius: 24, offset: Offset(0, 8)),
      ];

  static List<BoxShadow> get upward => const [
        BoxShadow(color: Color(0x142457D6), blurRadius: 24, offset: Offset(0, -8)),
      ];

  static List<BoxShadow> get whatsappFab => const [
        BoxShadow(color: Color(0x5225D366), blurRadius: 24, offset: Offset(0, 8)),
      ];
}

/// Corner radii (petal-soft).
class AppRadius {
  AppRadius._();

  static const sm = 8.0;
  static const md = 14.0;
  static const card = 18.0;
  static const sheet = 24.0;
  static const nav = 24.0;
  static const full = 999.0;
}

class AppSpacing {
  AppSpacing._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const pagePadding = 16.0;
  static const sectionGap = 24.0;
  static const cardPadding = 14.0;
}

/// Typography helpers.
class AppText {
  AppText._();

  static TextStyle display({Color? color, double? fontSize}) => GoogleFonts.gelasio(
        fontSize: fontSize ?? 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.3,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle headlineLg({Color? color}) => GoogleFonts.gelasio(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.2,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle headlineMd({Color? color}) => GoogleFonts.gelasio(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 26 / 20,
        letterSpacing: -0.1,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle titleLg({Color? color}) => GoogleFonts.lato(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 24 / 18,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle body({Color? color, double fontSize = 15}) => GoogleFonts.lato(
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        height: 22 / 15,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle bodyBold({Color? color, double fontSize = 15}) => GoogleFonts.lato(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 22 / 15,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle label({Color? color, double fontSize = 13}) => GoogleFonts.lato(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 18 / 13,
        letterSpacing: 0.2,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle caption({Color? color, double fontSize = 12, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.lato(
        fontSize: fontSize,
        fontWeight: weight,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: color ?? AppColors.textSecondary,
      );

  /// Order IDs, OTP codes, timestamps.
  static TextStyle mono({Color? color, double fontSize = 13, FontWeight weight = FontWeight.w500}) =>
      GoogleFonts.splineSansMono(
        fontSize: fontSize,
        fontWeight: weight,
        height: 18 / 13,
        letterSpacing: 0.3,
        color: color ?? AppColors.textPrimary,
      );

  /// Hero ₹ price (Gelasio 700).
  static TextStyle price({Color? color, double fontSize = 17}) => GoogleFonts.gelasio(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

/// Motion durations.
class AppMotion {
  AppMotion._();

  static const stateChange = Duration(milliseconds: 120);
  static const pressScale = Duration(milliseconds: 90);
  static const surfaceEnter = Duration(milliseconds: 240);
  static const surfaceExit = Duration(milliseconds: 160);
}

/// Size-type chip colors: SMALL / BIG / BULK.
class SizeTypeColors {
  SizeTypeColors._();

  static Color bg(String sizeType) {
    switch (sizeType.toLowerCase()) {
      case 'big':
        return AppColors.secondaryContainer;
      case 'bulk':
        return AppColors.accentOrangeContainer;
      default:
        return AppColors.primaryContainer;
    }
  }

  static Color fg(String sizeType) {
    switch (sizeType.toLowerCase()) {
      case 'big':
        return AppColors.onSecondaryContainer;
      case 'bulk':
        return AppColors.onAccentOrangeContainer;
      default:
        return AppColors.onPrimaryContainer;
    }
  }
}

/// Order status badge colors.
class StatusColors {
  StatusColors._();

  static Color bg(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.primaryContainer;
      case 'shipped':
        return AppColors.secondaryContainer;
      case 'delivered':
        return AppColors.successContainer;
      case 'cancelled':
        return AppColors.errorContainer;
      default: // pending
        return AppColors.accentOrangeContainer;
    }
  }

  static Color fg(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.onPrimaryContainer;
      case 'shipped':
        return AppColors.onSecondaryContainer;
      case 'delivered':
        return AppColors.onSuccessContainer;
      case 'cancelled':
        return AppColors.onErrorContainer;
      default:
        return AppColors.onAccentOrangeContainer;
    }
  }
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: InkRipple.splashFactory,
  );

  return base.copyWith(
    textTheme: GoogleFonts.latoTextTheme(base.textTheme).copyWith(
      displayLarge: AppText.display(),
      headlineLarge: AppText.headlineLg(),
      headlineMedium: AppText.headlineMd(),
      titleLarge: AppText.titleLg(),
      bodyLarge: AppText.body(),
      bodyMedium: AppText.body(fontSize: 14),
      bodySmall: AppText.caption(),
      labelLarge: AppText.label(),
      labelMedium: AppText.label(fontSize: 12),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.headlineMd(),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceSubtle,
      hintStyle: AppText.body(color: AppColors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: AppText.body(color: Colors.white, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
    ),
  );
}
