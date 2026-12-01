import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF1A2F6E);
  static const blue = Color(0xFF2650B8);
  static const blueLight = Color(0xFFE6ECF8);
  static const pink = Color(0xFFEC4899);
  static const pinkLight = Color(0xFFFDEAF3);
  static const bg = Color(0xFFF3F5FA);
  static const text = Color(0xFF1B2440);
  static const muted = Color(0xFF7A849C);
  static const border = Color(0xFFE3E7F0);
  static const success = Color(0xFF16A34A);
  static const successLight = Color(0xFFDCFCE7);
  static const warning = Color(0xFFEA580C);
  static const warningLight = Color(0xFFFFEDD5);
  static const danger = Color(0xFFDC2626);

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2650B8), Color(0xFF1A2F6E)],
  );
}

class AppTheme {
  static ThemeData get light {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy).copyWith(
        primary: AppColors.navy,
        secondary: AppColors.pink,
      ),
      scaffoldBackgroundColor: AppColors.bg,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bg,
        hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13.5),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.navy),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger),
      ),
    );
  }
}
