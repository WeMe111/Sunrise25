import 'package:flutter/material.dart';

class AppColors {
  // 단체복에서 가져온 색
  static const Color yellow = Color(0xFFFFC91F);
  static const Color orange = Color(0xFFF6852B);
  static const Color purple = Color(0xFF57298F);
  static const Color green = Color(0xFF8ACB45);
  static const Color blue = Color(0xFF1B4B9B);
  static const Color ink = Color(0xFF1A1A1A);

  /// 2026 With-us 사업 리플렛의 청록.
  static const Color teal = Color(0xFF0E6A5B);

  static const Color primary = ink;
  static const Color secondary = blue;
  static const Color secondaryDark = Color(0xFF153B7A);
  static const Color accent = purple;

  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Neutral
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF4A4A4A);
  static const Color textMuted = Color(0xFF6B6B6B);
  static const Color border = Color(0xFFD9D9D9);
  static const Color divider = Color(0xFFECECEC);
  static const Color background = Color(0xFFF6F6F6);
  static const Color surface = Colors.white;

  // Category
  static const Color categoryNotice = Color(0xFF3B82F6);
  static const Color categoryEducation = Color(0xFF10B981);
  static const Color categoryEvent = Color(0xFFF59E0B);
}

class AppShadows {
  static List<BoxShadow> get soft => [
    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4)),
    BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2)),
  ];
  static List<BoxShadow> get medium => [
    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 30, offset: const Offset(0, 8)),
    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2)),
  ];
  static List<BoxShadow> get elevated => [
    BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 40, offset: const Offset(0, 16)),
    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4)),
  ];
  static List<BoxShadow> glow(Color color) => [
    BoxShadow(color: color.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 4)),
  ];
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.secondary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
        useMaterial3: true,
        fontFamily: 'OnGothic',
        scaffoldBackgroundColor: AppColors.background,
      );
}
