import 'dart:ui' show FontFeature;

import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

/// Escala tipográfica: Plus Jakarta Sans, só pesos 400 e 500.
///
/// Os estilos não definem cor: herdam do tema (texto principal) e quem quiser
/// o secundário usa `copyWith(color: AppPalette.muted)`. Números tabulares em
/// todos, para valores que mudam ao vivo não balançarem a cada dígito.
abstract final class AppText {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle _style(double size, FontWeight weight, {double? spacing}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      fontFeatures: _tabular,
    );
  }

  /// Sono da noite na Home.
  static TextStyle get display => _style(28, FontWeight.w500);

  /// Título de tela, meta por noite.
  static TextStyle get title => _style(20, FontWeight.w500);

  /// Totais nos cards, média do mês.
  static TextStyle get value => _style(15, FontWeight.w500);

  /// Rótulos de linha, botões, campos.
  static TextStyle get body => _style(13, FontWeight.w400);

  /// Apoio, horários, leitura do gráfico.
  static TextStyle get caption => _style(12, FontWeight.w400);

  /// Cabeçalhos de seção (use em caixa alta no widget). 0,04em de espaçamento.
  static TextStyle get label => _style(11, FontWeight.w400, spacing: 0.44);

  /// Eixos do gráfico e legendas. É o piso: nenhum texto fica abaixo disso.
  static TextStyle get micro => _style(10, FontWeight.w400);
}
