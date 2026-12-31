import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color navy = Color(0xFF0B2545);
  static const Color navyLight = Color(0xFF163A6B);
  static const Color navyDark = Color(0xFF071426);
  static const Color navySurface = Color(0xFF0F233F);
  static const Color navyContainer = Color(0xFFE3EAF4);

  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF6F8FB);
  static const Color borderLight = Color(0xFFDCE3EE);
  static const Color borderDark = Color(0xFF213A5C);

  static const Color saffron = Color(0xFFFF9933);
  static const Color saffronDark = Color(0xFFB85D00);
  static const Color saffronLight = Color(0xFFFFB366);
  static const Color saffronContainer = Color(0xFFFFF1E0);
  static const Color saffronDarkContainer = Color(0xFF472B0E);

  static const Color green = Color(0xFF138808);
  static const Color greenLight = Color(0xFF34A853);
  static const Color greenContainer = Color(0xFFE6F4E5);
  static const Color greenDarkContainer = Color(0xFF113514);

  static const Color mutedLight = Color(0xFF526071);
  static const Color mutedDark = Color(0xFFA7B7CB);
}

abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.navy,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.navyContainer,
      onPrimaryContainer: AppColors.navy,
      secondary: AppColors.saffron,
      onSecondary: AppColors.navy,
      secondaryContainer: AppColors.saffronContainer,
      onSecondaryContainer: AppColors.navy,
      tertiary: AppColors.green,
      onTertiary: AppColors.white,
      tertiaryContainer: AppColors.greenContainer,
      onTertiaryContainer: Color(0xFF0A4D04),
      error: Color(0xFFBA1A1A),
      onError: AppColors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: AppColors.white,
      onSurface: AppColors.navy,
      onSurfaceVariant: AppColors.mutedLight,
      outline: Color(0xFF7D8FA6),
      outlineVariant: AppColors.borderLight,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.offWhite,
      surfaceContainer: Color(0xFFEEF2F8),
      surfaceContainerHigh: Color(0xFFE6ECF5),
      surfaceContainerHighest: AppColors.navyContainer,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.offWhite,
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        thickness: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderLight),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.greenContainer,
        labelStyle: const TextStyle(
          color: AppColors.green,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: Color(0xFFB7DFB4)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.saffron,
          foregroundColor: AppColors.navy,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.navy, width: 1.25),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.green,
        linearTrackColor: AppColors.navyContainer,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.saffronContainer,
        elevation: 2,
        shadowColor: AppColors.navy.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.navy);
          }
          return const IconThemeData(color: AppColors.mutedLight);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: AppColors.mutedLight,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.saffronLight,
      onPrimary: AppColors.navyDark,
      primaryContainer: AppColors.navyLight,
      onPrimaryContainer: AppColors.white,
      secondary: AppColors.saffron,
      onSecondary: AppColors.navyDark,
      secondaryContainer: AppColors.saffronDarkContainer,
      onSecondaryContainer: AppColors.saffronLight,
      tertiary: AppColors.greenLight,
      onTertiary: AppColors.navyDark,
      tertiaryContainer: AppColors.greenDarkContainer,
      onTertiaryContainer: Color(0xFFA6E5A3),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: AppColors.navySurface,
      onSurface: AppColors.white,
      onSurfaceVariant: AppColors.mutedDark,
      outline: Color(0xFF557093),
      outlineVariant: AppColors.borderDark,
      surfaceContainerLowest: AppColors.navyDark,
      surfaceContainerLow: Color(0xFF0C1B31),
      surfaceContainer: AppColors.navySurface,
      surfaceContainerHigh: Color(0xFF132B4C),
      surfaceContainerHighest: AppColors.navyLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.navyDark,
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDark,
        thickness: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navySurface,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.navySurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderDark),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.greenDarkContainer,
        labelStyle: const TextStyle(
          color: Color(0xFFA6E5A3),
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: AppColors.greenLight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.saffron,
          foregroundColor: AppColors.navyDark,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.saffronLight, width: 1.25),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.greenLight,
        linearTrackColor: AppColors.navyLight,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navySurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.saffronDarkContainer,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.saffronLight);
          }
          return const IconThemeData(color: AppColors.mutedDark);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: AppColors.saffronLight,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: AppColors.mutedDark,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
    );
  }
}
