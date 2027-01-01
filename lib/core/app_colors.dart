import 'package:material_ui/material_ui.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  final Color primary;
  final Color primaryButton;
  final Color primaryLight;
  final Color primaryBorder;
  final Color background;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color carbsOrange;
  final Color carbsLight;
  final Color waterBlue;
  final Color waterButton;
  final Color waterLight;
  final Color dangerRed;
  final Color dangerLight;

  const AppPalette({
    required this.primary,
    required this.primaryButton,
    required this.primaryLight,
    required this.primaryBorder,
    required this.background,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.carbsOrange,
    required this.carbsLight,
    required this.waterBlue,
    required this.waterButton,
    required this.waterLight,
    required this.dangerRed,
    required this.dangerLight,
  });

  static const AppPalette light = AppPalette(
    primary: Color(0xFF0B6E3D),
    primaryButton: Color(0xFF0B6E3D),
    primaryLight: Color(0xFFE8F5EE),
    primaryBorder: Color(0xFFB7E1CB),
    background: Color(0xFFF8FAF9),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE5E9E7),
    textPrimary: Color(0xFF1A1D1E),
    textSecondary: Color(0xFF5A6369),
    textHint: Color(0xFF8A949A),
    carbsOrange: Color(0xFF92400E),
    carbsLight: Color(0xFFFEF3C7),
    waterBlue: Color(0xFF0369A1),
    waterButton: Color(0xFF0369A1),
    waterLight: Color(0xFFE0F2FE),
    dangerRed: Color(0xFFB91C1C),
    dangerLight: Color(0xFFFEE2E2),
  );

  static const AppPalette dark = AppPalette(
    primary: Color(0xFF34D399),
    primaryButton: Color(0xFF0E7A45),
    primaryLight: Color(0xFF163126),
    primaryBorder: Color(0xFF23523F),
    background: Color(0xFF0F1714),
    surface: Color(0xFF182420),
    border: Color(0xFF283A33),
    textPrimary: Color(0xFFEFF5F2),
    textSecondary: Color(0xFFAABCB4),
    textHint: Color(0xFF7D9289),
    carbsOrange: Color(0xFFFBBF24),
    carbsLight: Color(0xFF332712),
    waterBlue: Color(0xFF38BDF8),
    waterButton: Color(0xFF0369A1),
    waterLight: Color(0xFF112B3A),
    dangerRed: Color(0xFFF87171),
    dangerLight: Color(0xFF3A1919),
  );

  @override
  AppPalette copyWith({
    Color? primary,
    Color? primaryButton,
    Color? primaryLight,
    Color? primaryBorder,
    Color? background,
    Color? surface,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textHint,
    Color? carbsOrange,
    Color? carbsLight,
    Color? waterBlue,
    Color? waterButton,
    Color? waterLight,
    Color? dangerRed,
    Color? dangerLight,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      primaryButton: primaryButton ?? this.primaryButton,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryBorder: primaryBorder ?? this.primaryBorder,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      carbsOrange: carbsOrange ?? this.carbsOrange,
      carbsLight: carbsLight ?? this.carbsLight,
      waterBlue: waterBlue ?? this.waterBlue,
      waterButton: waterButton ?? this.waterButton,
      waterLight: waterLight ?? this.waterLight,
      dangerRed: dangerRed ?? this.dangerRed,
      dangerLight: dangerLight ?? this.dangerLight,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryButton: Color.lerp(primaryButton, other.primaryButton, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryBorder: Color.lerp(primaryBorder, other.primaryBorder, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      carbsOrange: Color.lerp(carbsOrange, other.carbsOrange, t)!,
      carbsLight: Color.lerp(carbsLight, other.carbsLight, t)!,
      waterBlue: Color.lerp(waterBlue, other.waterBlue, t)!,
      waterButton: Color.lerp(waterButton, other.waterButton, t)!,
      waterLight: Color.lerp(waterLight, other.waterLight, t)!,
      dangerRed: Color.lerp(dangerRed, other.dangerRed, t)!,
      dangerLight: Color.lerp(dangerLight, other.dangerLight, t)!,
    );
  }
}

class AppColors {
  // Warna tema statis (Light default — gunakan AppColors.of(context) agar otomatis adaptif Light/Dark)
  static const Color primary = Color(0xFF0B6E3D);
  static const Color primaryLight = Color(0xFFE8F5EE);
  static const Color primaryBorder = Color(0xFFB7E1CB);

  static const Color background = Color(0xFFF8FAF9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E9E7);

  static const Color textPrimary = Color(0xFF1A1D1E);
  static const Color textSecondary = Color(0xFF5A6369);
  static const Color textHint = Color(0xFF8A949A);

  static const Color carbsOrange = Color(0xFFD97706);
  static const Color carbsLight = Color(0xFFFEF3C7);
  static const Color waterBlue = Color(0xFF0284C7);
  static const Color waterLight = Color(0xFFE0F2FE);
  static const Color dangerRed = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEE2E2);

  static AppPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}