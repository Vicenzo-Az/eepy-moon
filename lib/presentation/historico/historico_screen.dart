import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/entities/tag.dart';
import '../../domain/errors.dart';
import '../format.dart';
import '../registro/registro_screen.dart';
import '../widgets/app_card.dart';
import '../widgets/moon_painter.dart';
import '../widgets/quality_moon.dart';
import 'history_model.dart';

/// Histórico: noites do mês agrupadas por semana, com resumo do mês.
class HistoricoScreen extends ConsumerStatefulWidget {
  const HistoricoScreen({super.key});

  @override
  ConsumerState<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends ConsumerState<HistoricoScreen> {
  DateTime? _month;
  String? _expandedId;
  String? _confirmingId;

  DateTime get _currentMonth {
    final t = ref.read(clockProvider).wallToday();
    return DateTime.utc(t.year, t.month);
  }

  void _shiftMonth(int delta) {
    final m = _month ?? _currentMonth;
    setState(() {
      _month = DateTime.utc(m.year, m.month + delta);
      _expandedId = null;
      _confirmingId = null;
    });
  }

  Future<void> _delete(SleepEntry e) async {
    final repo = ref.read(sleepRepositoryProvider);
    final clock = ref.read(clockProvider);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _confirmingId = null;
      _expandedId = null;
    });
    await repo.deleteNight(e.id, clock.now());
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Registro excluído.'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () async {
              try {
                await repo.restoreNight(e.id, clock.now());
              } on DuplicateNightException {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Não deu para desfazer: esse dia já tem outro registro.',
                    ),
                  ),
                );
              } on EntryNotFoundException {
                messenger.showSnackBar(
                  const SnackBar(
                    content:
                        Text('Não deu para desfazer: registro não encontrado.'),
                  ),
                );
              }
            },
          ),
        ),
      );
  }

  void _edit(SleepEntry e) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RegistroScreen(editing: e)),
    );
  }

  void _register() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RegistroScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nights = ref.watch(nightsProvider);
    final naps = ref.watch(napsProvider);
    final settings = ref.watch(settingsProvider);
    final tags = ref.watch(tagsProvider).valueOrNull ?? const <Tag>[];
    final clock = ref.watch(clockProvider);

    final month = _month ?? _currentMonth;
    final today = clock.wallToday();
    final isCurrentMonth =
        month.year == today.year && month.month == today.month;

    final ready = nights.valueOrNull != null &&
        naps.valueOrNull != null &&
        settings.valueOrNull != null;
    final hasError = nights.hasError || naps.hasError || settings.hasError;

    MonthHistory? history;
    if (ready) {
      history = MonthHistory.compute(
        nights: nights.value!,
        naps: naps.value!,
        month: month,
        goalMinutes: settings.value!.sleepGoalMinutes,
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.s20,
            Space.s28,
            Space.s20,
            Space.s20,
          ),
          children: [
            Text('Histórico', style: AppText.title),
            const SizedBox(height: Space.s16),
            _MonthSwitcher(
              month: month,
              canGoNext: !isCurrentMonth,
              onPrev: () => _shiftMonth(-1),
              onNext: () => _shiftMonth(1),
            ),
            const SizedBox(height: Space.s16),
            if (history == null && hasError)
              Text(
                'Não foi possível carregar seus registros.',
                style: AppText.body.copyWith(color: AppPalette.muted),
              )
            else if (history == null)
              const _Skeleton()
            else if (history.isEmpty)
              _EmptyMonth(month: month, onRegister: _register)
            else ...[
              _MonthSummary(
                  history: history,
                  goalMinutes: settings.value!.sleepGoalMinutes),
              for (final week in history.weeks) ...[
                const SizedBox(height: Space.s20),
                _WeekHeader(week: week),
                const SizedBox(height: Space.s8),
                for (final e in week.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.s8),
                    child: _EntryCard(
                      key: ValueKey('entry-${e.id}'),
                      entry: e,
                      today: today,
                      goalMinutes: settings.value!.sleepGoalMinutes,
                      napMinutes: history.napMinutesByDate[e.logDate] ?? 0,
                      tagNames: [
                        for (final id in e.tagIds)
                          ...tags.where((t) => t.id == id).map((t) => t.name),
                      ],
                      expanded: _expandedId == e.id,
                      confirming: _confirmingId == e.id,
                      onToggle: () => setState(() {
                        _expandedId = _expandedId == e.id ? null : e.id;
                        _confirmingId = null;
                      }),
                      onEdit: () => _edit(e),
                      onAskDelete: () => setState(() => _confirmingId = e.id),
                      onCancelDelete: () =>
                          setState(() => _confirmingId = null),
                      onConfirmDelete: () => _delete(e),
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _MonthSwitcher extends StatelessWidget {
  const _MonthSwitcher({
    required this.month,
    required this.canGoNext,
    required this.onPrev,
    required this.onNext,
  });

  final DateTime month;
  final bool canGoNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Mês anterior',
          constraints: const BoxConstraints.tightFor(
            width: Sizes.minTap,
            height: Sizes.minTap,
          ),
          onPressed: onPrev,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            formatMonthYear(month),
            textAlign: TextAlign.center,
            style: AppText.value,
          ),
        ),
        IconButton(
          tooltip: 'Próximo mês',
          constraints: const BoxConstraints.tightFor(
            width: Sizes.minTap,
            height: Sizes.minTap,
          ),
          onPressed: canGoNext ? onNext : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.history, required this.goalMinutes});

  final MonthHistory history;
  final int goalMinutes;

  @override
  Widget build(BuildContext context) {
    final s = history.stats;
    final atGoal = (s.nightsAtGoalFraction! * s.nights).round();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RESUMO DO MÊS',
            style: AppText.label.copyWith(color: AppPalette.muted),
          ),
          const SizedBox(height: Space.s12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Sono médio',
                    value: formatDuration(s.avgSleepMinutes!.round()),
                  ),
                ),
                const SizedBox(width: Space.s12),
                Expanded(
                  child: _Metric(
                    label: 'Eficiência',
                    value: formatPercent(s.avgEfficiency!),
                  ),
                ),
                const SizedBox(width: Space.s12),
                Expanded(
                  child: _Metric(
                    label: 'Na meta',
                    value: '$atGoal/${s.nights}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.s12),
          Text(
            '${s.nights} ${s.nights == 1 ? 'noite registrada' : 'noites registradas'}'
            ' · meta ${formatDuration(goalMinutes)}',
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.caption.copyWith(color: AppPalette.muted),
        ),
        const SizedBox(height: Space.s4),
        Text(value, style: AppText.value.copyWith(color: p.accent2)),
      ],
    );
  }
}

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({required this.week});

  final WeekGroup week;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'SEMANA ${formatDayRange(week.start, week.end).toUpperCase()}',
            style: AppText.label.copyWith(color: AppPalette.muted),
          ),
        ),
        const SizedBox(width: Space.s8),
        Text(
          'média ${formatDuration(week.avgSleepMinutes.round())}',
          style: AppText.caption.copyWith(color: AppPalette.muted),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    super.key,
    required this.entry,
    required this.today,
    required this.goalMinutes,
    required this.napMinutes,
    required this.tagNames,
    required this.expanded,
    required this.confirming,
    required this.onToggle,
    required this.onEdit,
    required this.onAskDelete,
    required this.onCancelDelete,
    required this.onConfirmDelete,
  });

  final SleepEntry entry;
  final DateTime today;
  final int goalMinutes;
  final int napMinutes;
  final List<String> tagNames;
  final bool expanded;
  final bool confirming;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onAskDelete;
  final VoidCallback onCancelDelete;
  final VoidCallback onConfirmDelete;

  static String _clock(DateTime d) => formatClock(d.hour * 60 + d.minute);

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final e = entry;
    final q = e.qualityRating;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return Material(
      color: p.surface,
      borderRadius: Radii.r16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            label: '${formatDayLong(e.logDate, today: today)}, '
                '${formatDuration(e.totalSleepMinutes)} de sono',
            excludeSemantics: true,
            onTap: onToggle,
            child: InkWell(
              borderRadius: Radii.r16,
              onTap: onToggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.all(Space.s16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatDayLong(e.logDate, today: today),
                              style: AppText.body,
                            ),
                            const SizedBox(height: Space.s4),
                            Text(
                              '${_clock(e.bedtime)} → ${_clock(e.wakeTime)}',
                              style: AppText.caption
                                  .copyWith(color: AppPalette.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Space.s8),
                      if (q != null) ...[
                        QualityMoon(quality: q),
                        const SizedBox(width: Space.s8),
                      ],
                      Text(
                        formatDuration(e.totalSleepMinutes),
                        style: AppText.value.copyWith(color: p.accent2),
                      ),
                      const SizedBox(width: Space.s4),
                      Icon(
                        expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: AppPalette.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration:
                reduce ? Duration.zero : const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.s16,
                      0,
                      Space.s16,
                      Space.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Divider(height: 1, color: AppPalette.line),
                        const SizedBox(height: Space.s12),
                        _Detail('Deitou', _clock(e.bedtime)),
                        _Detail('Dormiu (estimado)', _clock(e.sleepOnset)),
                        _Detail('Acordou', _clock(e.wakeTime)),
                        _Detail('Latência', '${e.solMinutes}min'),
                        _Detail(
                          'Tempo na cama',
                          formatDuration(e.timeInBedMinutes),
                        ),
                        _Detail('Eficiência', formatPercent(e.efficiency)),
                        if (q != null)
                          _Detail('Qualidade', kQualityLabels[q - 1]),
                        if (napMinutes > 0)
                          _Detail('Sonecas no dia', formatDuration(napMinutes)),
                        if (tagNames.isNotEmpty)
                          _Detail('Etiquetas', tagNames.join(', ')),
                        if ((e.notes ?? '').trim().isNotEmpty)
                          _Detail('Notas', e.notes!.trim()),
                        const SizedBox(height: Space.s12),
                        if (confirming) ...[
                          Text(
                            'Excluir este registro?',
                            style:
                                AppText.body.copyWith(color: AppPalette.danger),
                          ),
                          const SizedBox(height: Space.s8),
                          Row(
                            children: [
                              Expanded(
                                child: _ActionButton(
                                  label: 'Cancelar',
                                  onPressed: onCancelDelete,
                                ),
                              ),
                              const SizedBox(width: Space.s8),
                              Expanded(
                                child: _ActionButton(
                                  label: 'Excluir',
                                  danger: true,
                                  onPressed: onConfirmDelete,
                                ),
                              ),
                            ],
                          ),
                        ] else
                          Row(
                            children: [
                              Expanded(
                                child: _ActionButton(
                                  label: 'Editar',
                                  onPressed: onEdit,
                                ),
                              ),
                              const SizedBox(width: Space.s8),
                              Expanded(
                                child: _ActionButton(
                                  label: 'Excluir',
                                  danger: true,
                                  onPressed: onAskDelete,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.caption.copyWith(color: AppPalette.muted),
            ),
          ),
          const SizedBox(width: Space.s8),
          Flexible(
            child: Text(value, textAlign: TextAlign.end, style: AppText.body),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.danger = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Sizes.minTap,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: danger ? AppPalette.danger : AppPalette.text,
          side: const BorderSide(color: AppPalette.line),
          shape: const RoundedRectangleBorder(borderRadius: Radii.r12),
        ),
        onPressed: onPressed,
        child: Text(label, style: AppText.body),
      ),
    );
  }
}

class _EmptyMonth extends StatelessWidget {
  const _EmptyMonth({required this.month, required this.onRegister});

  final DateTime month;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          const SizedBox(height: Space.s8),
          const Icon(
            Icons.nightlight_round,
            size: 40,
            color: AppPalette.moonLit,
          ),
          const SizedBox(height: Space.s12),
          Text(
            'Nenhuma noite em ${formatMonthYear(month)}',
            textAlign: TextAlign.center,
            style: AppText.value,
          ),
          const SizedBox(height: Space.s8),
          Text(
            'Quando você registrar, as noites aparecem aqui.',
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppPalette.muted),
          ),
          const SizedBox(height: Space.s16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                shape: const RoundedRectangleBorder(borderRadius: Radii.r12),
              ),
              onPressed: onRegister,
              child: Text('Registrar noite', style: AppText.value),
            ),
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    Widget block(double h) => Container(
          height: h,
          margin: const EdgeInsets.only(bottom: Space.s8),
          decoration: const BoxDecoration(
            color: AppPalette.field,
            borderRadius: Radii.r16,
          ),
        );
    return Column(
      key: const ValueKey('historico-skeleton'),
      children: [block(110), block(64), block(64), block(64)],
    );
  }
}
