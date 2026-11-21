/// Theme của ứng dụng Flutter Quizizz.
library;

import 'package:flutter/material.dart';

/// Hàm tạo theme sáng và tối cho ứng dụng.
class AppTheme {
  const AppTheme._();

  /// Màu nhấn chính.
  static const Color primary = Color(0xFF2962FF);

  /// Màu nhấn phụ.
  static const Color secondary = Color(0xFF00BFA5);

  /// Màu nền sáng.
  static const Color background = Color(0xFFF5F7FA);

  /// Màu đúng.
  static const Color correct = Color(0xFF2E7D32);

  /// Màu sai.
  static const Color wrong = Color(0xFFC62828);

  /// Chiều cao tối thiểu cho mọi nút bấm (48dp theo Material guidelines).
  static const double minButtonHeight = 48;

  /// Chiều cao tối thiểu cho vùng chạm (48dp).
  static const double minTapTarget = 48;

  /// Theme sáng.
  static ThemeData light() {
    return _buildTheme(Brightness.light);
  }

  /// Theme tối.
  static ThemeData dark() {
    return _buildTheme(Brightness.dark);
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          brightness == Brightness.light ? background : scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(minButtonHeight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(minButtonHeight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, minButtonHeight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        minVerticalPadding: 12,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
