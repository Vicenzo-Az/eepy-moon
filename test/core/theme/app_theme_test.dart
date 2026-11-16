import 'package:eepy_moon/core/theme/app_palette.dart';
import 'package:eepy_moon/core/theme/app_text.dart';
import 'package:eepy_moon/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palette_contrast_test.dart' show contrast;

void main() {
  // Os corpos dos `group` rodam já na declaração, antes de qualquer setUpAll:
  // a chave precisa estar desligada aqui, ou o google_fonts tenta a rede.
  AppText.useGoogleFonts = false;

  for (final p in AppPalette.all) {
    group('tema ${p.name}', () {
      final theme = buildTheme(p);
      final raised = raisedSurface(p);
      final tint = selectedTint(p);

      test('diálogos, snackbar e seletores usam a superfície elevada', () {
        expect(theme.dialogTheme.backgroundColor, raised);
        expect(theme.snackBarTheme.backgroundColor, raised);
        expect(theme.bottomSheetTheme.backgroundColor, raised);
        expect(theme.timePickerTheme.backgroundColor, raised);
        expect(theme.datePickerTheme.backgroundColor, raised);
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
      });

      test('contraste (4,5:1) do texto sobre a superfície elevada', () {
        expect(contrast(AppPalette.text, raised), greaterThanOrEqualTo(4.5));
        expect(contrast(p.accent2, raised),
            greaterThanOrEqualTo(4.5)); // botões, ação do snackbar
        expect(contrast(p.accent2, tint),
            greaterThanOrEqualTo(4.5)); // hora selecionada
        expect(contrast(AppPalette.muted, raised), greaterThanOrEqualTo(4.5));
      });
    });
  }
}
