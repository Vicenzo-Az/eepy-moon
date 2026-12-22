import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/entities/tag.dart';
import '../../domain/services/tag_insights.dart';
import '../etiquetas/tag_insight_text.dart';
import '../format.dart';
import '../widgets/app_card.dart';

/// "Etiquetas e sono": para cada etiqueta, a média das noites com ela contra
/// as noites sem. Usa todo o histórico (não só o mês do gráfico).
class TagAnalysisCard extends ConsumerWidget {
  const TagAnalysisCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final effects = ref.watch(tagEffectsProvider);
    final ready = [for (final e in effects) if (e.hasEnoughData) e];
    final waiting = [for (final e in effects) if (!e.hasEnoughData) e];

    return AppCard(
      child: Column(
        key: const ValueKey('tag-analysis'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ETIQUETAS E SONO',
            style: AppText.label.copyWith(color: AppPalette.muted),
          ),
          const SizedBox(height: Space.s8),
          Text(
            'Média das noites com cada etiqueta, comparada às noites sem ela, '
            'em todo o histórico. É um padrão, não prova de causa. Cada lado '
            'precisa de ${TagInsights.minNights} noites.',
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
          if (effects.isEmpty) ...[
            const SizedBox(height: Space.s12),
            Text(
              'Marque etiquetas nas suas noites para ver como elas se '
              'relacionam com o sono.',
              style: AppText.body,
            ),
          ],
          if (ready.isNotEmpty) ...[
            const SizedBox(height: Space.s12),
            const _HeaderRow(),
            for (final e in ready) _EffectBlock(effect: e),
          ],
          if (waiting.isNotEmpty) ...[
            const SizedBox(height: Space.s16),
            Text(
              'Ainda sem noites suficientes',
              style: AppText.caption.copyWith(color: AppPalette.muted),
            ),
            const SizedBox(height: Space.s4),
            for (final e in waiting)
              Padding(
                padding: const EdgeInsets.only(top: Space.s4),
                child: Text(
                  '${e.tag.name}: ${e.withTag.nights} com, '
                  '${e.without.nights} sem',
                  key: ValueKey('tag-waiting-${e.tag.id}'),
                  style: AppText.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final style = AppText.caption.copyWith(color: AppPalette.muted);
    Widget cell(String t, {int flex = 3, TextAlign align = TextAlign.end}) =>
        Expanded(
          flex: flex,
          child: Text(
            t,
            style: style,
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
    return Row(
      children: [
        cell('', flex: 3, align: TextAlign.start),
        cell('Com'),
        cell('Sem'),
        cell('Diferença'),
      ],
    );
  }
}

class _EffectBlock extends StatelessWidget {
  const _EffectBlock({required this.effect});

  final TagEffect effect;

  @override
  Widget build(BuildContext context) {
    final e = effect;
    final qd = e.qualityDelta;
    return Padding(
      padding: const EdgeInsets.only(top: Space.s16),
      child: Column(
        key: ValueKey('tag-effect-${e.tag.id}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  e.tag.name,
                  style: AppText.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${e.withTag.nights} com · ${e.without.nights} sem',
                style: AppText.caption.copyWith(color: AppPalette.muted),
              ),
            ],
          ),
          if (e.tag.kind == TagKind.duringNight)
            Padding(
              padding: const EdgeInsets.only(top: Space.s4),
              child: Text(
                'Acontece durante a noite: costuma ser efeito do sono ruim, '
                'não causa.',
                style: AppText.caption.copyWith(color: AppPalette.muted),
              ),
            ),
          const SizedBox(height: Space.s4),
          _MetricRow(
            label: 'Sono',
            withValue: formatDurationCompact(e.withTag.sleepMinutes.round()),
            withoutValue: formatDurationCompact(e.without.sleepMinutes.round()),
            delta: sleepDeltaText(e.sleepDelta),
          ),
          _MetricRow(
            label: 'Eficiência',
            withValue: formatPercent(e.withTag.efficiency),
            withoutValue: formatPercent(e.without.efficiency),
            delta: efficiencyDeltaText(e.efficiencyDelta),
          ),
          _MetricRow(
            label: 'Qualidade',
            withValue: _quality(e.withTag.quality),
            withoutValue: _quality(e.without.quality),
            delta: qd == null ? '—' : qualityDeltaText(qd),
          ),
        ],
      ),
    );
  }

  static String _quality(double? q) =>
      q == null ? '—' : q.toStringAsFixed(1).replaceAll('.', ',');
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.withValue,
    required this.withoutValue,
    required this.delta,
  });

  final String label;
  final String withValue;
  final String withoutValue;
  final String delta;

  @override
  Widget build(BuildContext context) {
    Widget cell(String t, TextStyle style, {TextAlign align = TextAlign.end}) =>
        Expanded(
          flex: 3,
          child: Text(
            t,
            style: style,
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s4),
      child: Row(
        children: [
          cell(
            label,
            AppText.body.copyWith(color: AppPalette.muted),
            align: TextAlign.start,
          ),
          cell(withValue, AppText.body),
          cell(withoutValue, AppText.body),
          cell(delta, AppText.value),
        ],
      ),
    );
  }
}
