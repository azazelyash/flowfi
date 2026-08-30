import 'package:flutter/material.dart';
import 'app_colors.dart';

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color incomeGreen;
  final Color expenseRed;
  final Color savingsIndigo;
  final Color cardBorder;
  final Color textMuted;

  const AppThemeColors({
    required this.incomeGreen,
    required this.expenseRed,
    required this.savingsIndigo,
    required this.cardBorder,
    required this.textMuted,
  });

  @override
  AppThemeColors copyWith({
    Color? incomeGreen,
    Color? expenseRed,
    Color? savingsIndigo,
    Color? cardBorder,
    Color? textMuted,
  }) {
    return AppThemeColors(
      incomeGreen: incomeGreen ?? this.incomeGreen,
      expenseRed: expenseRed ?? this.expenseRed,
      savingsIndigo: savingsIndigo ?? this.savingsIndigo,
      cardBorder: cardBorder ?? this.cardBorder,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      incomeGreen: Color.lerp(incomeGreen, other.incomeGreen, t)!,
      expenseRed: Color.lerp(expenseRed, other.expenseRed, t)!,
      savingsIndigo: Color.lerp(savingsIndigo, other.savingsIndigo, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.incomeGreen,
        secondary: AppColors.expenseRed,
        tertiary: AppColors.savingsIndigo,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
      extensions: const [
        AppThemeColors(
          incomeGreen: AppColors.incomeGreen,
          expenseRed: AppColors.expenseRed,
          savingsIndigo: AppColors.savingsIndigo,
          cardBorder: AppColors.cardBorder,
          textMuted: AppColors.textMuted,
        ),
      ],
    );
  }
}

extension AppThemeX on BuildContext {
  AppThemeColors get appColors =>
      Theme.of(this).extension<AppThemeColors>() ??
      const AppThemeColors(
        incomeGreen: AppColors.incomeGreen,
        expenseRed: AppColors.expenseRed,
        savingsIndigo: AppColors.savingsIndigo,
        cardBorder: AppColors.cardBorder,
        textMuted: AppColors.textMuted,
      );
}
