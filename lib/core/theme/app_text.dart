
import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

/// Escala tipográfica: Plus Jakarta Sans, só pesos 400 e 500.
///
/// Tamanhos em sp. Os mockups foram desenhados numa moldura de 320px; num
/// aparelho de ~410dp a mesma proporção pede ~1,15x, então a escala é 1,15x a
/// dos mockups (display 32, título 22, valor 17, corpo 15, apoio 13, rótulo 12,
/// micro 11).
///
/// Os estilos não definem cor: herdam do tema (texto principal) e quem quiser
/// o secundário usa `copyWith(color: AppPalette.muted)`. Números tabulares em
/// todos, para valores que mudam ao vivo não balançarem a cada dígito.
abstract final class AppText {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// Desligado só nos testes de widget (o google_fonts tentaria baixar a fonte).
  static bool useGoogleFonts = true;

  static TextStyle _style(double size, FontWeight weight, {double? spacing}) {
    if (!useGoogleFonts) {
      return TextStyle(
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
        fontFeatures: _tabular,
      );
    }
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      fontFeatures: _tabular,
    );
  }

  /// Sono da noite na Home.
  static TextStyle get display => _style(32, FontWeight.w500);

  /// Título de tela, meta por noite.
  static TextStyle get title => _style(22, FontWeight.w500);

  /// Totais nos cards, média do mês.
  static TextStyle get value => _style(17, FontWeight.w500);

  /// Rótulos de linha, botões, campos.
  static TextStyle get body => _style(15, FontWeight.w400);

  /// Apoio, horários, leitura do gráfico.
  static TextStyle get caption => _style(13, FontWeight.w400);

  /// Cabeçalhos de seção (use em caixa alta no widget). 0,04em de espaçamento.
  static TextStyle get label => _style(12, FontWeight.w400, spacing: 0.48);

  /// Eixos do gráfico e legendas. É o piso: nenhum texto fica abaixo disso.
  static TextStyle get micro => _style(11, FontWeight.w400);
}
