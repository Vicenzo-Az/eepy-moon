import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_palette.dart';
import 'app_text.dart';

/// Tema escuro do app para o preset [p]. Trocar de tema é chamar de novo com
/// outro preset; o [AppPalette] ativo fica disponível por
/// `Theme.of(context).extension<AppPalette>()!`.
ThemeData buildTheme(AppPalette p) {
  final base = ThemeData(brightness: Brightness.dark);
  final textTheme = (AppText.useGoogleFonts
          ? GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
          : base.textTheme)
      .apply(bodyColor: AppPalette.text, displayColor: AppPalette.text);

  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.dark(
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accent,
      onSecondary: p.onAccent,
      secondaryContainer:
          Color.alphaBlend(p.accent.withValues(alpha: 0.28), p.surface),
      onSecondaryContainer: p.accent2,
      tertiary: p.accent2,
      surface: p.surface,
      onSurface: AppPalette.text,
      error: AppPalette.danger,
    ),
    textTheme: textTheme,
    extensions: <ThemeExtension<dynamic>>[p],
  );
}
