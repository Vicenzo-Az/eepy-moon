import '../../domain/services/tag_insights.dart';
import '../format.dart';

/// Textos das comparações com × sem etiqueta. Tudo é "em média" e nunca diz
/// que a etiqueta *causou* a diferença.

String _decimal(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

String sleepDeltaText(double minutes) => formatDelta(minutes.round());

String efficiencyDeltaText(double fraction) {
  final pts = (fraction * 100).round();
  if (pts == 0) return '±0 pts';
  return '${pts > 0 ? '+' : '−'}${pts.abs()} pts';
}

String qualityDeltaText(double delta) {
  final v = (delta * 10).round() / 10;
  if (v == 0) return '±0,0';
  return '${v > 0 ? '+' : '−'}${_decimal(v.abs())}';
}

/// Frase do destaque na Home.
String highlightTitle(TagEffect e) => 'Noites com ${e.tag.name}';

String highlightBody(TagEffect e) {
  switch (e.dominantMetric) {
    case InsightMetric.sleep:
      final d = e.sleepDelta;
      return 'Você dormiu ${formatDuration(d.abs().round())} '
          '${d < 0 ? 'a menos' : 'a mais'} em média.';
    case InsightMetric.efficiency:
      final d = e.efficiencyDelta;
      final pts = (d.abs() * 100).round();
      return 'A eficiência do sono ficou $pts '
          '${pts == 1 ? 'ponto' : 'pontos'} ${d < 0 ? 'menor' : 'maior'} '
          'em média.';
    case InsightMetric.quality:
      final d = e.qualityDelta!;
      return 'A qualidade que você sentiu ficou ${_decimal(d.abs())} '
          '${d < 0 ? 'menor' : 'maior'} em média.';
  }
}

String highlightFootnote(TagEffect e) =>
    '${e.withTag.nights} noites com e ${e.without.nights} sem. É um padrão, '
    'não prova de causa.';
