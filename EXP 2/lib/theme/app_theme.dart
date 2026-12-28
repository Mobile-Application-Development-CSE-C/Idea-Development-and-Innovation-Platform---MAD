import 'package:material_ui/material_ui.dart';

/// IdeaForge visual identity:
/// Deep Indigo branding, Electric Violet actions, Warm Off-White backgrounds,
/// Soft Lavender surfaces, Coral highlights, and Dark Charcoal typography.
class AppTheme {
  static const Color deepIndigo = Color(0xFF1E1B4B);
  static const Color electricViolet = Color(0xFF6D28D9);
  static const Color violetBright = Color(0xFF7C3AED);
  static const Color bgPage = Color(0xFFFAF9F6); // Warm off-white
  static const Color bgSurface = Color(0xFFFFFFFF);
  static const Color softLavender = Color(0xFFF3EEFF);
  static const Color coralAccent = Color(0xFFFF6B6B);
  static const Color textPrimary = Color(0xFF18181B); // Dark charcoal
  static const Color textSecondary = Color(0xFF52525B);
  static const Color textMuted = Color(0xFF8B8B99);
  static const Color borderSoft = Color(0xFFE7E2F3);

  // Backward-compatible aliases used across existing screens
  static const Color pinkSoft = softLavender;
  static const Color pinkAccent = electricViolet;
  static const Color pinkDark = deepIndigo;
  static const Color violetAccent = violetBright;

  // Soft pastel badge palettes
  static const Color lavenderBg = softLavender;
  static const Color lavenderText = electricViolet;
  static const Color peachBg = Color(0xFFFFF1E6);
  static const Color peachText = Color(0xFFE06D3B);
  static const Color mintBg = Color(0xFFE9F9F1);
  static const Color mintText = Color(0xFF1E8E5A);
  static const Color yellowBg = Color(0xFFFFF8DF);
  static const Color yellowText = Color(0xFFC98A12);
  static const Color roseBg = Color(0xFFFFEEEE);
  static const Color roseText = coralAccent;
  static const Color dangerBg = Color(0xFFFFF1F2);
  static const Color dangerText = Color(0xFFBE123C);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [deepIndigo, electricViolet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient actionGradient = LinearGradient(
    colors: [violetBright, electricViolet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bgPage,
      colorScheme: ColorScheme.fromSeed(
        seedColor: electricViolet,
        primary: electricViolet,
        secondary: coralAccent,
        surface: bgSurface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bgSurface,
        foregroundColor: deepIndigo,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: deepIndigo,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderSoft),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSoft),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: electricViolet, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: electricViolet,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: deepIndigo,
          side: const BorderSide(color: borderSoft),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bgSurface,
        indicatorColor: softLavender,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? electricViolet : textSecondary,
          );
        }),
      ),
    );
  }
}
