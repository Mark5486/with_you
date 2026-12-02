import 'package:flutter/material.dart';
import 'package:with_you/core/constants/text_style.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData get lightHighContrast =>
      _build(Brightness.light, highContrast: true);

  static ThemeData get darkHighContrast =>
      _build(Brightness.dark, highContrast: true);

  static ColorScheme _colorScheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    return ColorScheme(
      brightness: brightness,
      primary: isLight ? AppColors.primary : AppColors.primaryLight,
      onPrimary: isLight ? Colors.white : AppColors.backgroundDark,
      primaryContainer:
          isLight ? AppColors.primaryLight : AppColors.primaryDark,
      onPrimaryContainer: isLight ? AppColors.backgroundDark : Colors.white,
      secondary: AppColors.accent,
      onSecondary: AppColors.backgroundDark,
      error: AppColors.error,
      onError: Colors.white,
      surface: isLight ? AppColors.surfaceLight : AppColors.surfaceDark,
      onSurface:
          isLight ? AppColors.textPrimaryLight : AppColors.textPrimaryDark,
      onSurfaceVariant:
          isLight ? AppColors.textSecondaryLight : AppColors.textSecondaryDark,
      outline: isLight ? AppColors.borderLight : AppColors.borderDark,
      outlineVariant: isLight ? AppColors.dividerLight : AppColors.dividerDark,
    );
  }

  static ColorScheme _highContrastScheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final foreground = isLight ? Colors.black : Colors.white;
    final background = isLight ? Colors.white : Colors.black;

    return ColorScheme(
      brightness: brightness,
      primary: isLight ? AppColors.primaryDark : AppColors.primaryLight,
      onPrimary: background,
      primaryContainer:
          isLight ? AppColors.primaryLight : AppColors.primaryDark,
      onPrimaryContainer: foreground,
      secondary: AppColors.accent,
      onSecondary: Colors.black,
      error: AppColors.error,
      onError: Colors.white,
      surface: background,
      onSurface: foreground,
      onSurfaceVariant: foreground,
      outline: foreground,
      outlineVariant: isLight ? Colors.black54 : Colors.white54,
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    return TextTheme(
      displayLarge: AppTextStyles.appName.copyWith(color: scheme.onSurface),
      displaySmall: AppTextStyles.screenTitle.copyWith(color: scheme.onSurface),
      headlineMedium: AppTextStyles.sectionTitle.copyWith(
        color: scheme.onSurface,
      ),
      bodyLarge: AppTextStyles.body.copyWith(color: scheme.onSurface),
      bodyMedium: AppTextStyles.bodySecondary.copyWith(color: scheme.onSurface),
      bodySmall: AppTextStyles.caption.copyWith(color: scheme.onSurfaceVariant),
      labelLarge: AppTextStyles.button,
    );
  }

  static ThemeData _build(Brightness brightness, {bool highContrast = false}) {
    final scheme =
        highContrast
            ? _highContrastScheme(brightness)
            : _colorScheme(brightness);
    final isLight = brightness == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          highContrast
              ? (isLight ? Colors.white : Colors.black)
              : (isLight
                  ? AppColors.backgroundLight
                  : AppColors.backgroundDark),
      fontFamily: AppFonts.primary,
      textTheme: _textTheme(scheme),

      materialTapTargetSize: MaterialTapTargetSize.padded,
      focusColor: (isLight ? AppColors.focusRingLight : AppColors.focusRingDark)
          .withValues(alpha: 0.15),

      appBarTheme: AppBarTheme(
        backgroundColor:
            isLight ? AppColors.backgroundLight : AppColors.backgroundDark,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.screenTitle.copyWith(
          color: scheme.onSurface,
        ),
        iconTheme: IconThemeData(
          color: scheme.onSurface,
          size: AppSizes.iconMedium,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isLight ? AppColors.surfaceDark : AppColors.surfaceLight,
        contentTextStyle: AppTextStyles.status.copyWith(
          color:
              isLight ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
        ),
        actionTextColor: AppColors.primaryLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor:
              isLight ? AppColors.borderLight : AppColors.borderDark,
          minimumSize: const Size(64, AppSizes.buttonHeight),
          textStyle: AppTextStyles.button,
          elevation: AppSizes.elevationLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(64, AppSizes.buttonHeight),
          textStyle: AppTextStyles.button,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.minTouchTarget,
          ),
          textStyle: AppTextStyles.button,
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurface,
          iconSize: AppSizes.iconMedium,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),

      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: AppSizes.elevationLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        ),
        titleTextStyle: AppTextStyles.sectionTitle.copyWith(
          color: scheme.onSurface,
        ),
        contentTextStyle: AppTextStyles.body.copyWith(color: scheme.onSurface),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            isLight
                ? AppColors.surfaceSecondaryLight
                : AppColors.surfaceSecondaryDark,
        hintStyle: AppTextStyles.bodySecondary.copyWith(
          color: isLight ? AppColors.textHintLight : AppColors.textHintDark,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingMedium,
          vertical: AppSizes.paddingSmall,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.outlineVariant,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: AppTextStyles.body.copyWith(color: scheme.onSurface),
        subtitleTextStyle: AppTextStyles.bodySecondary.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
      ),
    );
  }
}
