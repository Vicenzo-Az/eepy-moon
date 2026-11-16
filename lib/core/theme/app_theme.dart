import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_palette.dart';
import 'app_text.dart';
import 'app_tokens.dart';

/// Superfície de diálogos, snackbar e seletores: `surface` com um véu branco de
/// 3% (mais que isso, o texto secundário cai abaixo de 4,5:1 em alguns presets).
Color raisedSurface(AppPalette p) =>
    Color.alphaBlend(const Color(0x08FFFFFF), p.surface);

/// Fundo do item selecionado nos seletores (hora, período): accent a 6% sobre
/// [raisedSurface], baixo para o texto `accent2` manter 4,5:1.
Color selectedTint(AppPalette p) =>
    Color.alphaBlend(p.accent.withValues(alpha: 0.06), raisedSurface(p));

/// Tema escuro do app para o preset [p]. Trocar de tema é chamar de novo com
/// outro preset; o [AppPalette] ativo fica disponível por
/// `Theme.of(context).extension<AppPalette>()!`.
ThemeData buildTheme(AppPalette p) {
  final base = ThemeData(brightness: Brightness.dark);
  final textTheme = (AppText.useGoogleFonts
          ? GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
          : base.textTheme)
      .apply(bodyColor: AppPalette.text, displayColor: AppPalette.text);

  // Superfície "elevada" (diálogos, seletores, snackbar): a do tema com um véu
  // branco, para se destacar do fundo sem sair da paleta.
  final raised = raisedSurface(p);
  final accentTint = selectedTint(p);

  final textButtonStyle = TextButton.styleFrom(
    foregroundColor: p.accent2,
    minimumSize: const Size(Sizes.minTap, Sizes.minTap),
    textStyle: textTheme.labelLarge,
  );

  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.dark(
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accent,
      onSecondary: p.onAccent,
      secondaryContainer: Color.alphaBlend(p.accent.withValues(alpha: 0.28), p.surface),
      onSecondaryContainer: p.accent2,
      tertiary: p.accent2,
      surface: p.surface,
      onSurface: AppPalette.text,
      error: AppPalette.danger,
    ),
    textTheme: textTheme,
    textButtonTheme: TextButtonThemeData(style: textButtonStyle),
    dialogTheme: DialogThemeData(
      backgroundColor: raised,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: Radii.r16),
      titleTextStyle: textTheme.titleLarge?.copyWith(color: AppPalette.text),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppPalette.text),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: raised,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppPalette.text),
      actionTextColor: p.accent2,
      shape: const RoundedRectangleBorder(
        borderRadius: Radii.r12,
        side: BorderSide(color: AppPalette.line),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: raised,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: raised,
      shape: const RoundedRectangleBorder(borderRadius: Radii.r16),
      hourMinuteShape: const RoundedRectangleBorder(borderRadius: Radii.r12),
      hourMinuteColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accentTint : AppPalette.field,
      ),
      hourMinuteTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.accent2 : AppPalette.text,
      ),
      dayPeriodColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accentTint : Colors.transparent,
      ),
      dayPeriodTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.accent2 : AppPalette.muted,
      ),
      dayPeriodBorderSide: const BorderSide(color: AppPalette.line),
      dialBackgroundColor: AppPalette.field,
      dialHandColor: p.accent,
      dialTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.onAccent : AppPalette.text,
      ),
      entryModeIconColor: p.accent2,
      helpTextStyle: textTheme.labelMedium?.copyWith(color: AppPalette.muted),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: raised,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: Radii.r16),
      headerBackgroundColor: raised,
      headerForegroundColor: AppPalette.text,
      dayForegroundColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? p.onAccent
            : s.contains(WidgetState.disabled)
                ? AppPalette.muted.withValues(alpha: 0.5)
                : AppPalette.text,
      ),
      dayBackgroundColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.accent : Colors.transparent,
      ),
      todayForegroundColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.onAccent : p.accent2,
      ),
      todayBorder: BorderSide(color: p.accent2),
    ),
    extensions: <ThemeExtension<dynamic>>[p],
  );
}
