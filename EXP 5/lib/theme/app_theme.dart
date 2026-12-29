import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// IdeaSphere Editorial Design System:
/// Palette: Obsidian Black (#000000), Flame Red (#B71C1C),
/// Magma Dark Red (#780206), Midnight Blue (#061161),
/// Warm Ivory (#F5F3F0), Pure White (#FFFFFF).
/// Typography: Big Shoulders Display (Display/Titles), Manrope (UI/Body).
class AppTheme {
  // Core Brand Palette
  static const Color obsidianBlack = Color(0xFF000000);
  static const Color flameRed = Color(0xFFB71C1C);
  static const Color magmaDarkRed = Color(0xFF780206);
  static const Color midnightBlue = Color(0xFF061161);
  static const Color warmIvory = Color(0xFFF5F3F0);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Editorial Surface & Neutral Hierarchy
  static const Color bgPage = warmIvory;
  static const Color bgSurface = pureWhite;
  static const Color surfaceTint = Color(0xFFECE8E2);
  static const Color charcoalSurface = Color(0xFF141414);
  static const Color borderSoft = Color(0xFFDCD6CE);
  static const Color borderStrong = Color(0xFF1E1E1E);

  static const Color textPrimary = obsidianBlack;
  static const Color textSecondary = Color(0xFF3E3B37);
  static const Color textMuted = Color(0xFF706A63);

  // Backward-compatible semantic aliases (mapped strictly to the new palette)
  static const Color deepIndigo = obsidianBlack;
  static const Color electricViolet = flameRed;
  static const Color violetBright = magmaDarkRed;
  static const Color softLavender = surfaceTint;
  static const Color coralAccent = flameRed;

  static const Color pinkSoft = Color(0xFFF7EAEA);
  static const Color pinkAccent = flameRed;
  static const Color pinkDark = obsidianBlack;
  static const Color violetAccent = midnightBlue;

  // Editorial Badge Palettes (high contrast, zero generic pastels)
  static const Color lavenderBg = Color(0xFFECEFF8);
  static const Color lavenderText = midnightBlue;
  static const Color peachBg = Color(0xFFF8EAEA);
  static const Color peachText = magmaDarkRed;
  static const Color mintBg = Color(0xFFE7EFEA);
  static const Color mintText = Color(0xFF14532D);
  static const Color yellowBg = Color(0xFFF4EFE6);
  static const Color yellowText = Color(0xFF78350F);
  static const Color roseBg = Color(0xFFF9E5E5);
  static const Color roseText = flameRed;
  static const Color dangerBg = Color(0xFFFBEAEA);
  static const Color dangerText = flameRed;

  // Gradient 1 – Obsidian Flame: #000000 → #B71C1C
  static const LinearGradient obsidianFlameGradient = LinearGradient(
    colors: [obsidianBlack, flameRed],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gradient 2 – Magma Rise: #780206 → #061161
  static const LinearGradient magmaRiseGradient = LinearGradient(
    colors: [magmaDarkRed, midnightBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Primary aliases used throughout screens
  static const LinearGradient primaryGradient = obsidianFlameGradient;
  static const LinearGradient actionGradient = magmaRiseGradient;

  // Typography helpers: Big Shoulders Display + Manrope
  static TextStyle displayStyle({
    double size = 34,
    Color color = obsidianBlack,
    FontWeight weight = FontWeight.w800,
    double letterSpacing = 0.8,
    double height = 1.02,
  }) =>
      GoogleFonts.bigShoulders(
        fontSize: size,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        fontWeight: weight,
      );

  static TextStyle headingStyle({
    double size = 17,
    Color color = obsidianBlack,
    FontWeight weight = FontWeight.w700,
    double letterSpacing = -0.1,
  }) =>
      GoogleFonts.manrope(
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing,
      );

  static TextStyle bodyStyle({
    double size = 13.5,
    Color color = textSecondary,
    FontWeight weight = FontWeight.w400,
    double height = 1.48,
  }) =>
      GoogleFonts.manrope(
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
      );

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.manropeTextTheme();
    final editorialTextTheme = baseTextTheme.copyWith(
      displayLarge: displayStyle(
        size: 46,
        color: obsidianBlack,
        weight: FontWeight.w800,
      ),
      displayMedium: displayStyle(
        size: 38,
        color: obsidianBlack,
        weight: FontWeight.w800,
      ),
      displaySmall: displayStyle(
        size: 30,
        color: obsidianBlack,
        weight: FontWeight.w700,
      ),
      headlineLarge: displayStyle(
        size: 28,
        color: obsidianBlack,
        weight: FontWeight.w700,
      ),
      headlineMedium: headingStyle(
        size: 21,
        color: obsidianBlack,
        weight: FontWeight.w800,
      ),
      headlineSmall: headingStyle(
        size: 18,
        color: obsidianBlack,
        weight: FontWeight.w700,
      ),
      titleLarge: headingStyle(
        size: 17,
        color: obsidianBlack,
        weight: FontWeight.w700,
      ),
      titleMedium: headingStyle(
        size: 15,
        color: obsidianBlack,
        weight: FontWeight.w600,
      ),
      titleSmall: headingStyle(
        size: 13.5,
        color: textSecondary,
        weight: FontWeight.w600,
      ),
      bodyLarge: bodyStyle(
        size: 15,
        color: textPrimary,
        weight: FontWeight.w400,
      ),
      bodyMedium: bodyStyle(
        size: 13.5,
        color: textSecondary,
        weight: FontWeight.w400,
      ),
      bodySmall: bodyStyle(
        size: 12,
        color: textMuted,
        weight: FontWeight.w400,
      ),
      labelLarge: headingStyle(
        size: 14,
        color: pureWhite,
        weight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      labelMedium: headingStyle(
        size: 12,
        color: textSecondary,
        weight: FontWeight.w600,
      ),
      labelSmall: bodyStyle(
        size: 11,
        color: textMuted,
        weight: FontWeight.w500,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bgPage,
      textTheme: editorialTextTheme,
      colorScheme: const ColorScheme.light(
        primary: flameRed,
        onPrimary: pureWhite,
        secondary: midnightBlue,
        onSecondary: pureWhite,
        tertiary: magmaDarkRed,
        onTertiary: pureWhite,
        surface: pureWhite,
        onSurface: obsidianBlack,
        error: flameRed,
        onError: pureWhite,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: pureWhite,
        foregroundColor: obsidianBlack,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: displayStyle(
          size: 24,
          color: obsidianBlack,
          weight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
        iconTheme: const IconThemeData(color: obsidianBlack),
        shape: const Border(
          bottom: BorderSide(color: borderSoft, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: pureWhite,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderSoft),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderSoft,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pureWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        labelStyle: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: textSecondary,
        ),
        hintStyle: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: textMuted,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderSoft),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: flameRed, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: magmaDarkRed, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: flameRed, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: flameRed,
          foregroundColor: pureWhite,
          disabledBackgroundColor: borderSoft,
          disabledForegroundColor: textMuted,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: headingStyle(
            size: 14,
            color: pureWhite,
            weight: FontWeight.w600,
            letterSpacing: 0.9,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: obsidianBlack,
          side: const BorderSide(color: obsidianBlack, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: headingStyle(
            size: 13.5,
            color: obsidianBlack,
            weight: FontWeight.w600,
            letterSpacing: 0.7,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: flameRed,
          textStyle: headingStyle(
            size: 13,
            color: flameRed,
            weight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: flameRed,
        foregroundColor: pureWhite,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: pureWhite,
        selectedColor: obsidianBlack,
        labelStyle: headingStyle(
          size: 12.5,
          color: textSecondary,
          weight: FontWeight.w500,
          letterSpacing: 0.4,
        ),
        secondaryLabelStyle: headingStyle(
          size: 12.5,
          color: pureWhite,
          weight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
        side: const BorderSide(color: borderSoft),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: pureWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderSoft),
        ),
        titleTextStyle: headingStyle(
          size: 20,
          color: obsidianBlack,
          weight: FontWeight.w700,
        ),
        contentTextStyle: bodyStyle(size: 13.5, color: textSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: obsidianBlack,
        contentTextStyle: bodyStyle(size: 13, color: pureWhite),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: obsidianBlack,
        surfaceTintColor: Colors.transparent,
        indicatorColor: flameRed,
        height: 66,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? pureWhite : const Color(0xFFB3ADA6),
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return headingStyle(
            size: 11.5,
            color: isSelected ? pureWhite : const Color(0xFFB3ADA6),
            weight: isSelected ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.2,
          );
        }),
      ),
    );
  }
}
