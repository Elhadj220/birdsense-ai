import 'package:flutter/material.dart';

/// Palette nature / forêt : verts profonds pour les accents (identification,
/// validation), neutre chaud pour les fonds, alerte réservée aux espèces
/// rares et aux erreurs de synchronisation. Sombre par défaut (usage terrain,
/// moins de reflet en plein soleil, meilleure autonomie).
class AppColors {
  static const forestDeep = Color(0xFF10261E);
  static const forestPrimary = Color(0xFF1F6B4A);
  static const forestAccent = Color(0xFF3FA672);
  static const warmNeutralDark = Color(0xFF1B1B18);
  static const warmNeutralLight = Color(0xFFF3EFE6);
  static const alert = Color(0xFFD9863A);
  static const error = Color(0xFFC1433C);
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.forestAccent,
        secondary: AppColors.forestPrimary,
        surface: AppColors.warmNeutralDark,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.forestDeep,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.forestDeep,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(backgroundColor: AppColors.forestAccent),
      ),
    );
  }

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.forestPrimary,
        secondary: AppColors.forestAccent,
        surface: AppColors.warmNeutralLight,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.warmNeutralLight,
    );
  }
}
