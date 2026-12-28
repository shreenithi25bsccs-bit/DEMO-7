import 'package:material_ui/material_ui.dart';

/// Friendly, calm Material 3 palette shared across HobbyHunt.
abstract final class AppTheme {
  static const Color seed = Color(0xFF2E9E8B);
  static const Color cream = Color(0xFFF7F3EB);
  static const Color ink = Color(0xFF24303B);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? const Color(0xFF14191F) : cream,
      visualDensity: VisualDensity.comfortable,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF1F262E) : Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE8E2D7),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 74,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF1B222A) : Colors.white,
        indicatorColor: scheme.primary.withValues(alpha: 0.16),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
              color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
            )),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      extensions: const <ThemeExtension<dynamic>>[],
    );
  }
}

/// Paper tones and cheerful drawing colors used by the Drawing Studio.
abstract final class StudioPalette {
  static const List<({String name, Color color})> papers = [
    (name: 'Warm', color: Color(0xFFFDFBF5)),
    (name: 'White', color: Color(0xFFFFFFFF)),
    (name: 'Night', color: Color(0xFF1E242C)),
  ];

  static const List<Color> swatches = [
    Color(0xFF2B2D42), // ink
    Color(0xFFF26D6D), // coral
    Color(0xFFF7A54B), // tangerine
    Color(0xFFF2C94C), // sunshine
    Color(0xFF5CB88A), // sage
    Color(0xFF2E9E8B), // teal
    Color(0xFF55A7E8), // sky
    Color(0xFF9B7BE8), // lavender
    Color(0xFFE87FB3), // rose
    Color(0xFFA66B4B), // cedar
  ];
}
