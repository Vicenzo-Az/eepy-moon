import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eepy_moon/core/theme/app_palette.dart';

/// Razão de contraste WCAG 2.x entre duas cores opacas.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('contraste dos presets (WCAG AA)', () {
    for (final p in AppPalette.all) {
      group(p.name, () {
        test('texto do botão (onAccent) sobre accent: 4,5:1', () {
          expect(contrast(p.onAccent, p.accent), greaterThanOrEqualTo(4.5));
        });

        test('texto em destaque (accent2) sobre surface: 4,5:1', () {
          expect(contrast(p.accent2, p.surface), greaterThanOrEqualTo(4.5));
        });

        test('texto principal sobre surface: 4,5:1', () {
          expect(
            contrast(AppPalette.text, p.surface),
            greaterThanOrEqualTo(4.5),
          );
        });

        test('texto secundário sobre surface: 4,5:1', () {
          expect(
            contrast(AppPalette.muted, p.surface),
            greaterThanOrEqualTo(4.5),
          );
        });

        test('cor de perigo sobre surface: 4,5:1', () {
          expect(
            contrast(AppPalette.danger, p.surface),
            greaterThanOrEqualTo(4.5),
          );
        });

        test('barras do gráfico (accent) sobre surface: 3:1', () {
          expect(contrast(p.accent, p.surface), greaterThanOrEqualTo(3.0));
        });

        test('barras do mês de comparação sobre surface: 3:1', () {
          expect(contrast(p.comparisonBar, p.surface), greaterThanOrEqualTo(3.0));
        });
      });
    }
  });

  group('AppPalette', () {
    test('ids são únicos', () {
      final ids = AppPalette.all.map((p) => p.id).toSet();
      expect(ids.length, AppPalette.all.length);
    });

    test('byId devolve o preset gravado', () {
      expect(AppPalette.byId('eepy'), same(AppPalette.eepy));
      expect(AppPalette.byId('eclipse'), same(AppPalette.eclipse));
      expect(AppPalette.byId('amethyst'), same(AppPalette.amethyst));
    });

    test('byId cai no preset padrão (Meia-noite) quando o id é desconhecido', () {
      expect(AppPalette.byId('nao-existe'), same(AppPalette.midnight));
      expect(AppPalette.defaultPreset, same(AppPalette.midnight));
    });
  });
}
