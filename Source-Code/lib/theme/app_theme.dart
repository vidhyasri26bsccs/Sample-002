import 'package:material_ui/material_ui.dart';

import 'app_spacing.dart';

/// CaregiverCare design tokens and Material 3 themes (light + dark).
///
/// The palette is calming and professional: soft blues, gentle lavenders and
/// sage greens derived from a single seed, with consistent spacing, rounded
/// card shapes and clear button/icon treatment.
abstract final class AppTheme {
  /// Seed color for the Material 3 tonal palette.
  static const Color seedColor = Color(0xFF5B8DEF);

  /// Calming app surfaces for light and dark mode.
  static const Color lightBackground = Color(0xFFF7FAFC);
  static const Color darkBackground = Color(0xFF11151C);

  static ThemeData get light => _buildTheme(Brightness.light);

  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final colorScheme =
        ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);
    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);
    final baseTextTheme = base.textTheme;

    // Rework the default Material typography so headings are bold and
    // supporting text stays comfortable to read.
    final textTheme = baseTextTheme.copyWith(
          headlineSmall: baseTextTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          titleLarge: baseTextTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: baseTextTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          labelLarge: baseTextTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        );

    return base.copyWith(
      scaffoldBackgroundColor:
          brightness == Brightness.light ? lightBackground : darkBackground,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: AppSpacing.cardShape,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary),
          padding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.onSurfaceVariant,
        thickness: 1,
        space: AppSpacing.sm,
      ),
    );
  }
}
