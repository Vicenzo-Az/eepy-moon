import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../format.dart';
import '../registro/registro_screen.dart';
import '../widgets/app_card.dart';
import '../widgets/moon_painter.dart';
import 'home_summary.dart';
import 'week_chart.dart';

/// Tela inicial: última noite, SRI, Eficiência e os últimos 7 dias.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nights = ref.watch(nightsProvider);
    final naps = ref.watch(napsProvider);
    final settings = ref.watch(settingsProvider);
    final clock = ref.watch(clockProvider);

    final error = nights.error ?? naps.error ?? settings.error;
    final HomeSummary? summary;
    if (nights.valueOrNull != null &&
        naps.valueOrNull != null &&
        settings.valueOrNull != null) {
      summary = HomeSummary.compute(
        nights: nights.value!,
        naps: naps.value!,
        today: clock.wallToday(),
        windowDays: settings.value!.sriWindowDays,
        goalMinutes: settings.value!.sleepGoalMinutes,
      );
    } else {
      summary = null;
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: error != null && summary == null
                  ? const _ErrorState()
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(
                        Space.s20,
                        Space.s28,
                        Space.s20,
                        Space.s16,
                      ),
                      children: [
                        Text('Eepy Moon', style: AppText.title),
                        const SizedBox(height: Space.s20),
                        if (summary == null)
                          const _Skeleton()
                        else
                          _Content(summary: summary),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.s20,
                Space.s8,
                Space.s20,
                Space.s20,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: Radii.r12,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RegistroScreen(),
                    ),
                  ),
                  child: Text('Registrar', style: AppText.value),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LastNightCard(summary: summary),
        const SizedBox(height: Space.s12),
        // Altura ilimitada dentro da lista: IntrinsicHeight iguala os dois cards.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _SriCard(summary: summary)),
              const SizedBox(width: Space.s12),
              Expanded(child: _EfficiencyCard(summary: summary)),
            ],
          ),
        ),
        const SizedBox(height: Space.s12),
        _WeekCard(summary: summary),
      ],
    );
  }
}

String _sectionLabel(String text) => text.toUpperCase();

class _LastNightCard extends StatelessWidget {
  const _LastNightCard({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final night = summary.lastNight;

    if (night == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _sectionLabel('Última noite'),
              style: AppText.label.copyWith(color: AppPalette.muted),
            ),
            const SizedBox(height: Space.s12),
            Text('Nenhuma noite registrada', style: AppText.title),
            const SizedBox(height: Space.s8),
            Text(
              'Registre sua primeira noite para ver sua regularidade e '
              'eficiência.',
              style: AppText.body.copyWith(color: AppPalette.muted),
            ),
          ],
        ),
      );
    }

    final diff = summary.lastNightVsGoal!;
    final goalText = diff == 0
        ? 'Na meta de ${formatDuration(summary.goalMinutes)}'
        : diff > 0
            ? '${formatDuration(diff)} acima da meta'
            : '${formatDuration(-diff)} abaixo da meta';
    final q = night.qualityRating;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _sectionLabel(
              'Última noite · '
              '${formatDayLong(night.logDate, today: summary.today)}',
            ),
            style: AppText.label.copyWith(color: AppPalette.muted),
          ),
          const SizedBox(height: Space.s8),
          Text(
            formatDuration(night.totalSleepMinutes),
            style: AppText.display.copyWith(color: p.accent2),
          ),
          const SizedBox(height: Space.s4),
          Text(
            goalText,
            style: AppText.body.copyWith(color: AppPalette.muted),
          ),
          const SizedBox(height: Space.s12),
          Wrap(
            spacing: Space.s16,
            runSpacing: Space.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Deitou ${formatClock(night.bedtime.hour * 60 + night.bedtime.minute)}'
                ' · Acordou ${formatClock(night.wakeTime.hour * 60 + night.wakeTime.minute)}',
                style: AppText.caption.copyWith(color: AppPalette.muted),
              ),
              if (q != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CustomPaint(
                        painter: MoonPainter(
                          fraction: kMoonPhases[q - 1],
                          discColor: AppPalette.field,
                          litColor: AppPalette.moonLit,
                          radiusFactor: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.s4),
                    Text(
                      kQualityLabels[q - 1],
                      style: AppText.caption.copyWith(color: AppPalette.muted),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Card de métrica: rótulo, valor grande, apoio. Toque abre a explicação.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.support,
    required this.onTap,
    this.unit,
  });

  final String label;
  final String value;
  final String? unit;
  final String support;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final empty = value == '—';
    return Semantics(
      button: true,
      label: '$label: ${value == '—' ? 'sem dados' : value}. $support',
      hint: 'Toque para entender',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: p.surface,
        borderRadius: Radii.r16,
        child: InkWell(
          borderRadius: Radii.r16,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        _sectionLabel(label),
                        style: AppText.label.copyWith(color: AppPalette.muted),
                      ),
                    ),
                    const SizedBox(width: Space.s4),
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppPalette.muted,
                    ),
                  ],
                ),
                const SizedBox(height: Space.s8),
                Text.rich(
                  TextSpan(
                    text: value,
                    style: AppText.display.copyWith(
                      color: empty ? AppPalette.muted : p.accent2,
                    ),
                    children: [
                      if (unit != null)
                        TextSpan(
                          text: unit,
                          style: AppText.body.copyWith(color: AppPalette.muted),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.s4),
                Text(
                  support,
                  style: AppText.caption.copyWith(color: AppPalette.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SriCard extends StatelessWidget {
  const _SriCard({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final score = summary.sri.displayScore;
    final missing = summary.sriNightsMissing;
    return _StatCard(
      label: 'Regularidade',
      value: score == null ? '—' : score.round().toString(),
      unit: score == null ? null : ' /100',
      support: score != null
          ? 'SRI · ${summary.windowDays} dias'
          : missing == 1
              ? 'Falta 1 noite'
              : 'Faltam $missing noites',
      onTap: () => _showMetricDialog(
        context,
        title: 'Regularidade (SRI)',
        current: _sriCurrent(summary),
        body: 'O SRI mede o quanto seus horários de dormir e acordar se '
            'repetem de um dia para o outro. 100 é o mesmo horário todos os '
            'dias; perto de 0, tão irregular quanto o acaso.\n\n'
            'Usa suas noites dos últimos ${summary.windowDays} dias e '
            'precisa de pelo menos 7 noites seguidas para aparecer. '
            'Dia sem registro não é contado como zero.',
      ),
    );
  }
}

class _EfficiencyCard extends StatelessWidget {
  const _EfficiencyCard({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final eff = summary.stats.avgEfficiency;
    final n = summary.stats.nights;
    return _StatCard(
      label: 'Eficiência',
      value: eff == null ? '—' : formatPercent(eff),
      support: eff == null
          ? 'Sem noites em ${summary.windowDays} dias'
          : 'Média · ${summary.windowDays} dias · $n ${n == 1 ? 'noite' : 'noites'}',
      onTap: () => _showMetricDialog(
        context,
        title: 'Eficiência do sono',
        current: _efficiencyCurrent(summary),
        body: 'É a parte do tempo na cama que você passou dormindo: tempo '
            'dormido dividido pelo tempo entre deitar e acordar.\n\n'
            'O valor mostrado é a média das noites registradas nos últimos '
            '${summary.windowDays} dias. A partir de cerca de 85% costuma ser '
            'considerado bom.',
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final avg = summary.weekAvgMinutes;
    final hasData = summary.week.any((d) => d.sleepMinutes != null);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _sectionLabel('Últimos 7 dias'),
                  style: AppText.label.copyWith(color: AppPalette.muted),
                ),
              ),
              if (avg != null)
                Text(
                  'Média ${formatDuration(avg.round())}',
                  style: AppText.caption.copyWith(color: AppPalette.muted),
                ),
            ],
          ),
          const SizedBox(height: Space.s16),
          WeekChart(
            days: summary.week,
            goalMinutes: summary.goalMinutes,
            today: summary.today,
            onTap: () {
              // O gráfico mensal entra num passo seguinte.
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Gráfico mensal em breve.')),
                );
            },
          ),
          const SizedBox(height: Space.s12),
          Text(
            hasData
                ? 'Linha tracejada: meta de ${formatDuration(summary.goalMinutes)}'
                : 'Sem noites nos últimos 7 dias. Linha tracejada: meta de '
                    '${formatDuration(summary.goalMinutes)}',
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
        ],
      ),
    );
  }
}

/// Linhas "rótulo → valor" do bloco "Seu estado atual" dos diálogos.
List<(String, String)> _sriCurrent(HomeSummary h) {
  final window = '${h.windowDays} dias';
  final nights = h.sri.observedNights;
  final score = h.sri.displayScore;
  if (score == null) {
    final missing = h.sriNightsMissing;
    return [
      ('Noites registradas ($window)', '$nights'),
      (
        'Para aparecer',
        missing == 1 ? 'falta 1 noite' : 'faltam $missing noites'
      ),
    ];
  }
  return [
    ('Seu SRI ($window)', '${score.round()} de 100'),
    ('Noites usadas', '$nights'),
    ('Pares de dias comparados', '${h.sri.comparedPairs}'),
  ];
}

List<(String, String)> _efficiencyCurrent(HomeSummary h) {
  final window = '${h.windowDays} dias';
  final s = h.stats;
  if (s.avgEfficiency == null) {
    return [('Noites registradas ($window)', '0')];
  }
  final last = h.lastNight;
  return [
    ('Média ($window)', formatPercent(s.avgEfficiency!)),
    ('Noites na média', '${s.nights}'),
    ('Sono médio por noite', formatDuration(s.avgSleepMinutes!.round())),
    if (last != null) ('Última noite', formatPercent(last.efficiency)),
  ];
}

Future<void> _showMetricDialog(
  BuildContext context, {
  required String title,
  required String body,
  required List<(String, String)> current,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final p = Theme.of(dialogContext).extension<AppPalette>()!;
      return AlertDialog(
        title: Text(title, style: AppText.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Space.s12),
                decoration: const BoxDecoration(
                  color: AppPalette.field,
                  borderRadius: Radii.r12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _sectionLabel('Seu estado atual'),
                      style: AppText.label.copyWith(color: AppPalette.muted),
                    ),
                    const SizedBox(height: Space.s8),
                    for (final (label, value) in current)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Space.s4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                label,
                                style: AppText.caption
                                    .copyWith(color: AppPalette.muted),
                              ),
                            ),
                            const SizedBox(width: Space.s8),
                            Flexible(
                              child: Text(
                                value,
                                textAlign: TextAlign.end,
                                style: AppText.body.copyWith(color: p.accent2),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: Space.s16),
              Text(body, style: AppText.body),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('Entendi', style: AppText.body),
          ),
        ],
      );
    },
  );
}

/// Carregando: blocos do tamanho do conteúdo, sem spinner.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    Widget block(double h) => Container(
          height: h,
          decoration: const BoxDecoration(
            color: AppPalette.field,
            borderRadius: Radii.r16,
          ),
        );
    return Column(
      key: const ValueKey('home-skeleton'),
      children: [
        block(150),
        const SizedBox(height: Space.s12),
        Row(
          children: [
            Expanded(child: block(120)),
            const SizedBox(width: Space.s12),
            Expanded(child: block(120)),
          ],
        ),
        const SizedBox(height: Space.s12),
        block(220),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.s20),
        child: Text(
          'Não foi possível carregar seus registros.',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: AppPalette.muted),
        ),
      ),
    );
  }
}
