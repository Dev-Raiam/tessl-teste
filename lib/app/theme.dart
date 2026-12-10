import 'package:material_ui/material_ui.dart';

/// Paleta da identidade visual do SojaVitrine.
abstract final class AppColors {
  static const forest = Color(0xFF245C3A);
  static const leaf = Color(0xFF70A85A);
  static const natural = Color(0xFFF5F5EB);
  static const harvestGold = Color(0xFFD5A85A);
  static const graphite = Color(0xFF333D32);
  static const mist = Color(0xFFE8EDE5);
}

abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      primary: AppColors.forest,
      onPrimary: Colors.white,
      secondary: AppColors.leaf,
      tertiary: AppColors.harvestGold,
      surface: AppColors.natural,
      onSurface: AppColors.graphite,
      surfaceContainerHighest: AppColors.mist,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.natural,
      textTheme: base.textTheme.apply(bodyColor: AppColors.graphite, displayColor: AppColors.graphite),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.natural,
        foregroundColor: AppColors.graphite,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.mist),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.mist)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.mist)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.forest, width: 1.5)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.forest,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: rounded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forest,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.forest),
          shape: rounded,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.mist,
        selectedColor: AppColors.leaf.withValues(alpha: 0.25),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.leaf.withValues(alpha: 0.25),
      ),
    );
  }
}
