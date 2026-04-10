import 'package:flutter/material.dart';

/// Figma Variables から変換したデザイントークン
class AppColors {
  // Primary（録音ボタン）
  static const primaryLight = Color(0xFFEF4444);
  static const primaryDark = Color(0xFFF87171);

  // Background
  static const backgroundLight = Color(0xFFFFFFFF);
  static const backgroundDark = Color(0xFF0A0A0A);

  // Surface（カード・BottomSheet）
  static const surfaceLight = Color(0xFFF5F5F5);
  static const surfaceDark = Color(0xFF1C1C1E);

  // Surface 2（フローティングボタン背景など）
  static const surface2Light = Color(0xFFEBEBEB);
  static const surface2Dark = Color(0xFF2C2C2E);

  // On Surface（テキスト）
  static const onSurfaceLight = Color(0xFF1A1A1A);
  static const onSurfaceDark = Color(0xFFF5F5F5);

  // Secondary Text
  static const secondaryTextLight = Color(0xFF6B7280);
  static const secondaryTextDark = Color(0xFF9CA3AF);

  // Border
  static const borderLight = Color(0xFFE5E7EB);
  static const borderDark = Color(0xFF2C2C2E);

  // Success（トグル ON）
  static const success = Color(0xFF10B981);
  static const successDark = Color(0xFF34D399);
}

class AppSpacing {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
  static const double s56 = 56;
  static const double s64 = 64;
  static const double s80 = 80;
  static const double s96 = 96;
}

class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double full = 9999;
}

class AppTheme {
  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: isLight ? AppColors.primaryLight : AppColors.primaryDark,
      onPrimary: Colors.white,
      secondary: isLight ? AppColors.primaryLight : AppColors.primaryDark,
      onSecondary: Colors.white,
      surface: isLight ? AppColors.surfaceLight : AppColors.surfaceDark,
      onSurface: isLight ? AppColors.onSurfaceLight : AppColors.onSurfaceDark,
      error: const Color(0xFFEF4444),
      onError: Colors.white,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isLight ? AppColors.backgroundLight : AppColors.backgroundDark,
      fontFamily: 'Inter',
      useMaterial3: true,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor:
            isLight ? AppColors.backgroundLight : AppColors.backgroundDark,
        foregroundColor:
            isLight ? AppColors.onSurfaceLight : AppColors.onSurfaceDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: isLight ? AppColors.onSurfaceLight : AppColors.onSurfaceDark,
        ),
      ),

      // 入力フィールド
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? AppColors.surfaceLight : AppColors.surfaceDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s14,
        ),
        hintStyle: TextStyle(
          color: isLight
              ? AppColors.secondaryTextLight
              : AppColors.secondaryTextDark,
          fontSize: 15,
        ),
      ),

      // ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isLight ? AppColors.primaryLight : AppColors.primaryDark,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: isLight ? AppColors.borderLight : AppColors.borderDark,
        thickness: 1,
        space: 0,
      ),
    );
  }
}

// テキストスタイル定数（Figma text styles に対応）
class AppTextStyles {
  static const titleLarge = TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.29);
  static const titleMedium = TextStyle(fontSize: 22, fontWeight: FontWeight.w600, height: 1.27);
  static const titleSmall = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.33);
  static const bodyLarge = TextStyle(fontSize: 17, fontWeight: FontWeight.w400, height: 1.53);
  static const bodyRegular = TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.47);
  static const bodySmall = TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 1.38);
  static const labelLarge = TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.33);
  static const labelMedium = TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.38);
  static const labelSmall = TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 1.27);
  static const caption = TextStyle(fontSize: 11, fontWeight: FontWeight.w400, height: 1.27);

  // AppSpacing に s14 が存在しないため補完
  static const double _s14 = 14;
}

extension _SpacingFix on AppSpacing {
  // ignore: unused_element
  static const double s14 = 14;
}
