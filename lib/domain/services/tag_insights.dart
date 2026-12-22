import 'dart:math' as math;

import '../entities/sleep_entry.dart';
import '../entities/tag.dart';

/// Médias de um conjunto de noites (com ou sem uma etiqueta).
class GroupStats {
  const GroupStats({
    required this.nights,
    required this.sleepMinutes,
    required this.efficiency,
    required this.quality,
    required this.ratedNights,
  });

  factory GroupStats.of(List<SleepEntry> nights) {
    if (nights.isEmpty) return empty;
    final rated = [
      for (final n in nights)
        if (n.qualityRating != null) n.qualityRating!,
    ];
    double mean(Iterable<num> xs) =>
        xs.fold<double>(0, (sum, x) => sum + x) / xs.length;
    return GroupStats(
      nights: nights.length,
      sleepMinutes: mean(nights.map((n) => n.totalSleepMinutes)),
      efficiency: mean(nights.map((n) => n.efficiency)),
      quality: rated.isEmpty ? null : mean(rated),
      ratedNights: rated.length,
    );
  }

  static const empty = GroupStats(
    nights: 0,
    sleepMinutes: 0,
    efficiency: 0,
    quality: null,
    ratedNights: 0,
  );

  final int nights;

  /// Média do tempo de sono, em minutos.
  final double sleepMinutes;

  /// Média da eficiência (0 a 1).
  final double efficiency;

  /// Média da qualidade percebida (1 a 5); null se nenhuma noite foi avaliada.
  final double? quality;
  final int ratedNights;
}

/// Qual métrica mais pesa num padrão.
enum InsightMetric { sleep, efficiency, quality }

/// Noites com a etiqueta × noites sem ela. É uma comparação de médias, não
/// prova de causa: outras coisas mudam de uma noite para outra.
class TagEffect {
  const TagEffect({required this.tag, required this.withTag, required this.without});

  final Tag tag;
  final GroupStats withTag;
  final GroupStats without;

  /// Mínimo de noites de cada lado para mostrar a comparação.
  static const int minNights = TagInsights.minNights;

  /// Mínimo de cada lado para virar destaque na Home (mais exigente).
  static const int highlightMinNights = TagInsights.highlightMinNights;

  /// Diferença que já pesa: 30 min de sono, 5 pontos de eficiência ou
  /// 0,7 de qualidade.
  static const double sleepStep = 30;
  static const double efficiencyStep = 0.05;
  static const double qualityStep = 0.7;

  bool get hasEnoughData =>
      withTag.nights >= minNights && without.nights >= minNights;

  /// Quantas noites ainda faltam (somando os dois lados) para comparar.
  int get nightsMissing =>
      math.max(0, minNights - withTag.nights) +
      math.max(0, minNights - without.nights);

  /// Com − sem, em minutos.
  double get sleepDelta => withTag.sleepMinutes - without.sleepMinutes;

  /// Com − sem, em fração (0,05 = 5 pontos percentuais).
  double get efficiencyDelta => withTag.efficiency - without.efficiency;

  /// Com − sem; null se faltam noites avaliadas de algum lado.
  double? get qualityDelta {
    final a = withTag.quality;
    final b = without.quality;
    if (a == null || b == null) return null;
    if (withTag.ratedNights < minNights || without.ratedNights < minNights) {
      return null;
    }
    return a - b;
  }

  double get _sleepScore => sleepDelta.abs() / sleepStep;
  double get _efficiencyScore => efficiencyDelta.abs() / efficiencyStep;
  double get _qualityScore => (qualityDelta?.abs() ?? 0) / qualityStep;

  /// Quão forte é o padrão: 1 = a menor diferença que já pesa.
  double get strength =>
      math.max(_sleepScore, math.max(_efficiencyScore, _qualityScore));

  InsightMetric get dominantMetric {
    if (_sleepScore >= _efficiencyScore && _sleepScore >= _qualityScore) {
      return InsightMetric.sleep;
    }
    return _efficiencyScore >= _qualityScore
        ? InsightMetric.efficiency
        : InsightMetric.quality;
  }

  /// Vale destacar na Home: amostra maior dos dois lados e diferença que pesa.
  bool get isHighlight =>
      withTag.nights >= highlightMinNights &&
      without.nights >= highlightMinNights &&
      strength >= 1;
}

class TagInsights {
  const TagInsights._();

  static const int minNights = 5;
  static const int highlightMinNights = 7;

  /// Uma comparação por etiqueta ativa usada em ao menos uma noite, das mais
  /// fortes às mais fracas; as sem dados suficientes vão para o fim.
  static List<TagEffect> compute(
    Iterable<Tag> tags,
    Iterable<SleepEntry> nights,
  ) {
    final all = nights.where((n) => !n.isDeleted).toList();
    final effects = <TagEffect>[];
    for (final tag in tags) {
      if (tag.isDeleted) continue;
      final withTag = all.where((n) => n.tagIds.contains(tag.id)).toList();
      if (withTag.isEmpty) continue;
      final without = all.where((n) => !n.tagIds.contains(tag.id)).toList();
      effects.add(TagEffect(
        tag: tag,
        withTag: GroupStats.of(withTag),
        without: GroupStats.of(without),
      ));
    }
    effects.sort((a, b) {
      if (a.hasEnoughData != b.hasEnoughData) return a.hasEnoughData ? -1 : 1;
      if (a.hasEnoughData) {
        final byStrength = b.strength.compareTo(a.strength);
        if (byStrength != 0) return byStrength;
      } else {
        final byMissing = a.nightsMissing.compareTo(b.nightsMissing);
        if (byMissing != 0) return byMissing;
      }
      return a.tag.name.compareTo(b.tag.name);
    });
    return effects;
  }

  /// O padrão que a Home mostra, ou null. Só entram etiquetas de "antes de
  /// dormir": o que acontece durante a noite é efeito, não candidato a causa.
  static TagEffect? highlight(List<TagEffect> effects) {
    TagEffect? best;
    for (final e in effects) {
      if (e.tag.kind != TagKind.beforeSleep || !e.isHighlight) continue;
      if (best == null || e.strength > best.strength) best = e;
    }
    return best;
  }
}
