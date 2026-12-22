import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:eepy_moon/domain/services/tag_insights.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

final _at = DateTime.utc(2026, 10, 1);

Tag _tag(String id, {TagKind kind = TagKind.beforeSleep, bool deleted = false}) =>
    Tag(id: id, name: id, kind: kind, updatedAt: _at, isDeleted: deleted);

/// [withDays] com a etiqueta e 6h de sono; [withoutDays] sem ela e 8h.
List<SleepEntry> _nights(
  Iterable<int> withDays,
  Iterable<int> withoutDays, {
  String tag = 'cafe',
  String withWake = '06:00',
  int? withQuality,
  int? withoutQuality,
}) =>
    [
      for (final d in withDays)
        night(d, '00:00', withWake, tags: [tag], quality: withQuality),
      for (final d in withoutDays)
        night(d, '23:00', '07:00', quality: withoutQuality),
    ];

void main() {
  group('TagInsights.compute', () {
    test('compara médias com × sem', () {
      final effects = TagInsights.compute(
        [_tag('cafe')],
        _nights(List.generate(6, (i) => i + 1), List.generate(6, (i) => i + 7)),
      );
      final e = effects.single;
      expect(e.withTag.nights, 6);
      expect(e.without.nights, 6);
      expect(e.withTag.sleepMinutes, 360);
      expect(e.without.sleepMinutes, 480);
      expect(e.sleepDelta, -120);
      expect(e.hasEnoughData, isTrue);
      expect(e.dominantMetric, InsightMetric.sleep);
      expect(e.strength, closeTo(4, 1e-9)); // 120 min / 30
    });

    test('com poucas noites de um lado: sem dados suficientes e conta o que falta',
        () {
      final effects = TagInsights.compute(
        [_tag('cafe')],
        _nights([1, 2, 3], List.generate(6, (i) => i + 7)),
      );
      final e = effects.single;
      expect(e.hasEnoughData, isFalse);
      expect(e.nightsMissing, 2);
    });

    test('ignora etiqueta sem noites e etiqueta apagada', () {
      final nights = _nights([1, 2, 3, 4, 5], [6, 7, 8, 9, 10]);
      final effects = TagInsights.compute(
        [_tag('cafe'), _tag('vazia'), _tag('velha', deleted: true)],
        nights,
      );
      expect(effects.map((e) => e.tag.id), ['cafe']);
    });

    test('sem noites do outro lado não quebra (divisão por zero)', () {
      final effects = TagInsights.compute(
        [_tag('cafe')],
        _nights([1, 2, 3, 4, 5, 6], const []),
      );
      expect(effects.single.hasEnoughData, isFalse);
      expect(effects.single.without.nights, 0);
    });

    test('qualidade só compara com avaliações suficientes dos dois lados', () {
      final few = TagInsights.compute(
        [_tag('cafe')],
        [
          night(1, '00:00', '06:00', tags: ['cafe'], quality: 2),
          ...[2, 3, 4, 5, 6].map((d) => night(d, '00:00', '06:00', tags: ['cafe'])),
          ...[7, 8, 9, 10, 11, 12].map((d) => night(d, '23:00', '07:00', quality: 4)),
        ],
      ).single;
      expect(few.qualityDelta, isNull);

      final enough = TagInsights.compute(
        [_tag('cafe')],
        _nights(
          List.generate(6, (i) => i + 1),
          List.generate(6, (i) => i + 7),
          withQuality: 2,
          withoutQuality: 4,
        ),
      ).single;
      expect(enough.qualityDelta, closeTo(-2, 1e-9));
    });

    test('ordena: mais fortes primeiro, sem dados suficientes por último', () {
      final nights = [
        // "forte": 2h de diferença
        for (final d in [1, 2, 3, 4, 5, 6]) night(d, '00:00', '06:00', tags: ['forte']),
        // "fraca": 10 min de diferença
        for (final d in [7, 8, 9, 10, 11, 12])
          night(d, '23:50', '07:00', tags: ['fraca']),
        // "nova": 1 noite
        night(13, '23:00', '07:00', tags: ['nova']),
        for (final d in [14, 15, 16, 17, 18, 19, 20]) night(d, '23:00', '07:00'),
      ];
      final effects = TagInsights.compute(
        [_tag('nova'), _tag('fraca'), _tag('forte')],
        nights,
      );
      expect(effects.map((e) => e.tag.id), ['forte', 'fraca', 'nova']);
    });
  });

  group('TagInsights.highlight', () {
    List<TagEffect> effects(List<Tag> tags, List<SleepEntry> nights) =>
        TagInsights.compute(tags, nights);

    test('precisa de 7 noites de cada lado e diferença que pese', () {
      final six = effects(
        [_tag('cafe')],
        _nights(List.generate(6, (i) => i + 1), List.generate(7, (i) => i + 7)),
      );
      expect(TagInsights.highlight(six), isNull);

      final seven = effects(
        [_tag('cafe')],
        _nights(List.generate(7, (i) => i + 1), List.generate(7, (i) => i + 8)),
      );
      expect(TagInsights.highlight(seven)?.tag.id, 'cafe');

      final weak = effects(
        [_tag('cafe')],
        _nights(
          List.generate(7, (i) => i + 1),
          List.generate(7, (i) => i + 8),
          withWake: '07:50', // 7h50 contra 8h: 10 min
        ),
      );
      expect(TagInsights.highlight(weak), isNull);
    });

    test('etiqueta de "durante a noite" nunca vira destaque', () {
      final list = effects(
        [_tag('barulho', kind: TagKind.duringNight)],
        _nights(
          List.generate(7, (i) => i + 1),
          List.generate(7, (i) => i + 8),
          tag: 'barulho',
        ),
      );
      expect(list.single.isHighlight, isTrue);
      expect(TagInsights.highlight(list), isNull);
    });
  });
}
