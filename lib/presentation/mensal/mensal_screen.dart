import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/entities/nap_entry.dart';
import '../../domain/entities/sleep_entry.dart';
import '../../domain/services/sleep_analytics.dart';
import '../format.dart';
import '../widgets/app_card.dart';
import 'month_bar_chart.dart';
import 'month_chart_model.dart';

/// Análises: gráfico mensal em barras com comparação detalhada entre meses.
class MensalScreen extends ConsumerStatefulWidget {
  const MensalScreen({super.key, this.initialMonth});

  /// Mês inicial (qualquer dia dele). Padrão: o mês atual.
  final DateTime? initialMonth;

  @override
  ConsumerState<MensalScreen> createState() => _MensalScreenState();
}

class _MensalScreenState extends ConsumerState<MensalScreen> {
  late DateTime _monthA;
  late DateTime _monthB;
  bool _compare = false;
  bool _naps = true;

  /// Dia selecionado (índice 0-based). Null = ainda não escolhido: usa o padrão.
  int? _selected;

  static DateTime _firstOf(DateTime d) => DateTime.utc(d.year, d.month);

  @override
  void initState() {
    super.initState();
    final today = ref.read(clockProvider).wallToday();
    _monthA = _firstOf(widget.initialMonth ?? today);
    _monthB = DateTime.utc(_monthA.year, _monthA.month - 1);
  }

  /// Abre a folha de escolha de mês para o chip A ou B.
  Future<void> _pick({
    required bool forB,
    required Map<DateTime, int> counts,
    required DateTime current,
  }) async {
    final chosen = forB ? _monthB : _monthA;
    final other = forB ? _monthA : _monthB;
    var firstYear = current.year;
    for (final m in counts.keys) {
      if (m.year < firstYear) firstYear = m.year;
    }
    if (chosen.year < firstYear) firstYear = chosen.year;

    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).extension<AppPalette>()!.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _MonthPickerSheet(
        title: forB ? 'Mês de comparação' : 'Mês',
        selected: chosen,
        blocked: _compare ? other : null,
        counts: counts,
        current: current,
        firstYear: firstYear,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (forB) {
        _monthB = picked;
      } else {
        _monthA = picked;
        _selected = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final nights = ref.watch(nightsProvider);
    final naps = ref.watch(napsProvider);
    final settings = ref.watch(settingsProvider);
    final today = ref.watch(clockProvider).wallToday();
    final current = DateTime.utc(today.year, today.month);

    final ready = nights.valueOrNull != null &&
        naps.valueOrNull != null &&
        settings.valueOrNull != null;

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
            Text('Análises', style: AppText.title),
            const SizedBox(height: Space.s16),
            if (!ready)
              Container(
                key: const ValueKey('mensal-skeleton'),
                height: 320,
                decoration: const BoxDecoration(
                  color: AppPalette.field,
                  borderRadius: Radii.r16,
                ),
              )
            else
              ..._content(
                nights: nights.value!,
                naps: naps.value!,
                goal: settings.value!.sleepGoalMinutes,
                today: today,
                current: current,
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content({
    required List<SleepEntry> nights,
    required List<NapEntry> naps,
    required int goal,
    required DateTime today,
    required DateTime current,
  }) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final a = MonthChartData.compute(
      nights: nights,
      naps: naps,
      month: _monthA,
      goalMinutes: goal,
    );
    final b = _compare
        ? MonthChartData.compute(
            nights: nights,
            naps: naps,
            month: _monthB,
            goalMinutes: goal,
          )
        : null;
    final withYear = b != null && a.month.year != b.month.year;

    final selected =
        (_selected ?? a.defaultSelectedIndex(today)).clamp(0, a.length - 1);
    final dayA = a.days[selected];
    final dayB = (b != null && selected < b.length) ? b.days[selected] : null;

    void select(int i) => setState(() => _selected = i);

    final counts = <DateTime, int>{};
    for (final e in nights) {
      final m = _firstOf(e.logDate);
      counts[m] = (counts[m] ?? 0) + 1;
    }

    return [
      // Mês principal, depois "Comparar", depois o mês de comparação: os dois
      // chips têm a mesma largura e a mesma altura.
      _MonthChip(
        key: const ValueKey('chip-a'),
        month: a.month,
        nights: counts[a.month] ?? 0,
        dot: p.accent,
        onTap: () => _pick(forB: false, counts: counts, current: current),
      ),
      const SizedBox(height: Space.s4),
      Row(
        children: [
          Expanded(child: Text('Comparar com outro mês', style: AppText.body)),
          Semantics(
            label: 'Comparar com outro mês',
            child: Switch(
              key: const ValueKey('switch-compare'),
              value: _compare,
              onChanged: (v) => setState(() {
                _compare = v;
                if (v && _monthB == _monthA) {
                  _monthB = DateTime.utc(_monthA.year, _monthA.month - 1);
                }
              }),
            ),
          ),
        ],
      ),
      if (_compare) ...[
        const SizedBox(height: Space.s4),
        _MonthChip(
          key: const ValueKey('chip-b'),
          month: _monthB,
          nights: counts[_monthB] ?? 0,
          dot: p.comparisonBar,
          onTap: () => _pick(forB: true, counts: counts, current: current),
        ),
      ],
      const SizedBox(height: Space.s12),
      // Gráfico.
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Horas dormidas por dia',
                    style: AppText.caption.copyWith(color: AppPalette.muted),
                  ),
                ),
                Text(
                  'Sonecas',
                  style: AppText.caption.copyWith(color: AppPalette.muted),
                ),
                const SizedBox(width: Space.s8),
                Semantics(
                  label: 'Mostrar sonecas',
                  child: Switch(
                    key: const ValueKey('switch-naps'),
                    value: _naps,
                    onChanged: (v) => setState(() => _naps = v),
                  ),
                ),
              ],
            ),
            if (a.stats.nights == 0 && (b?.stats.nights ?? 0) == 0)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.s8),
                child: Text(
                  'Nenhuma noite registrada em ${formatMonthName(a.month)}.',
                  style: AppText.body.copyWith(color: AppPalette.muted),
                ),
              ),
            Semantics(
              container: true,
              slider: true,
              label: 'Sono de ${formatMonthYear(a.month)}',
              value: _readoutText(dayA),
              increasedValue: selected + 1 < a.length
                  ? _readoutText(a.days[selected + 1])
                  : null,
              decreasedValue:
                  selected > 0 ? _readoutText(a.days[selected - 1]) : null,
              onIncrease:
                  selected + 1 < a.length ? () => select(selected + 1) : null,
              onDecrease: selected > 0 ? () => select(selected - 1) : null,
              excludeSemantics: true,
              child: MonthBarChart(
                days: a.days,
                compareDays: b?.days,
                goalMinutes: goal,
                selectedIndex: selected,
                onSelect: select,
                showNaps: _naps,
              ),
            ),
            const SizedBox(height: Space.s8),
            _ChartLegend(goal: goal, showNaps: _naps),
          ],
        ),
      ),
      const SizedBox(height: Space.s12),
      // Dia escolhido, em cartão próprio.
      _DayCard(
        dayIndex: selected,
        a: a,
        b: b,
        dayA: dayA,
        dayB: dayB,
        today: today,
        showNaps: _naps,
        withYear: withYear,
        canPrev: selected > 0,
        canNext: selected + 1 < a.length,
        onPrev: () => select(selected - 1),
        onNext: () => select(selected + 1),
      ),
      const SizedBox(height: Space.s12),
      // Tabela.
      _StatsTable(a: a, b: b, withYear: withYear),
    ];
  }
}

String _readoutText(DaySleep d) =>
    '${formatDayShort(d.date)}, ${d.sleepMinutes == null ? 'sem registro' : formatDuration(d.sleepMinutes!)}';

/// Chip do mês: bolinha da cor da série, nome e número de noites.
class _MonthChip extends StatelessWidget {
  const _MonthChip({
    super.key,
    required this.month,
    required this.nights,
    required this.dot,
    required this.onTap,
  });

  final DateTime month;
  final int nights;
  final Color dot;
  final VoidCallback onTap;

  static String _name(DateTime m) {
    final n = formatMonthName(m);
    return '${n[0].toUpperCase()}${n.substring(1)} ${m.year}';
  }

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final n = '$nights ${nights == 1 ? 'noite' : 'noites'}';
    return Semantics(
      button: true,
      label: '${formatMonthYear(month)}, $n',
      hint: 'Toque para trocar o mês',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: p.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: Radii.r12,
          side: BorderSide(color: AppPalette.line),
        ),
        child: InkWell(
          customBorder: const RoundedRectangleBorder(borderRadius: Radii.r12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s16,
                vertical: Space.s12,
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration:
                        BoxDecoration(color: dot, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: Space.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _name(month),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: Space.s4),
                        Text(
                          n,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppText.caption.copyWith(color: AppPalette.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.s8),
                  const Icon(
                    Icons.expand_more_rounded,
                    size: 20,
                    color: AppPalette.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Folha de escolha de mês: navega por ano (‹ 2026 ›) e mostra os 12 meses em
/// grade, cada um com o número de noites. Escala para qualquer histórico: o
/// que cresce é o número de anos, que se percorre com as setas.
class _MonthPickerSheet extends StatefulWidget {
  const _MonthPickerSheet({
    required this.title,
    required this.selected,
    required this.blocked,
    required this.counts,
    required this.current,
    required this.firstYear,
  });

  final String title;
  final DateTime selected;

  /// Mês que não pode ser escolhido (o do outro chip, na comparação).
  final DateTime? blocked;
  final Map<DateTime, int> counts;

  /// Mês atual: nada depois dele pode ser escolhido.
  final DateTime current;
  final int firstYear;

  @override
  State<_MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<_MonthPickerSheet> {
  late int _year = widget.selected.year;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    const box =
        BoxConstraints.tightFor(width: Sizes.minTap, height: Sizes.minTap);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            Space.s20, Space.s16, Space.s20, Space.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: AppText.value),
            const SizedBox(height: Space.s8),
            Row(
              children: [
                IconButton(
                  tooltip: 'Ano anterior',
                  constraints: box,
                  onPressed: _year > widget.firstYear
                      ? () => setState(() => _year--)
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    '$_year',
                    key: const ValueKey('picker-year'),
                    textAlign: TextAlign.center,
                    style: AppText.title,
                  ),
                ),
                IconButton(
                  tooltip: 'Próximo ano',
                  constraints: box,
                  onPressed: _year < widget.current.year
                      ? () => setState(() => _year++)
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: Space.s8),
            for (var row = 0; row < 4; row++) ...[
              if (row > 0) const SizedBox(height: Space.s8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var col = 0; col < 3; col++) ...[
                      if (col > 0) const SizedBox(width: Space.s8),
                      Expanded(
                        child: _MonthCell(
                          month: DateTime.utc(_year, row * 3 + col + 1),
                          nights: widget.counts[
                                  DateTime.utc(_year, row * 3 + col + 1)] ??
                              0,
                          selected: DateTime.utc(_year, row * 3 + col + 1) ==
                              widget.selected,
                          disabled: DateTime.utc(_year, row * 3 + col + 1)
                                  .isAfter(widget.current) ||
                              DateTime.utc(_year, row * 3 + col + 1) ==
                                  widget.blocked,
                          accent: p.accent,
                          accent2: p.accent2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({
    required this.month,
    required this.nights,
    required this.selected,
    required this.disabled,
    required this.accent,
    required this.accent2,
  });

  final DateTime month;
  final int nights;
  final bool selected;
  final bool disabled;
  final Color accent;
  final Color accent2;

  @override
  Widget build(BuildContext context) {
    final n = nights == 0
        ? 'sem noites'
        : '$nights ${nights == 1 ? 'noite' : 'noites'}';
    final name = formatMonthName(month);
    return Opacity(
      opacity: disabled ? 0.35 : 1,
      child: Semantics(
        button: true,
        enabled: !disabled,
        selected: selected,
        label: '${formatMonthYear(month)}, $n',
        excludeSemantics: true,
        onTap: disabled ? null : () => Navigator.of(context).pop(month),
        child: Material(
          color: selected ? accent.withValues(alpha: 0.28) : AppPalette.field,
          shape: RoundedRectangleBorder(
            borderRadius: Radii.r12,
            side: BorderSide(
              color: selected ? accent2 : AppPalette.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            key: ValueKey('month-${month.year}-${month.month}'),
            customBorder: const RoundedRectangleBorder(borderRadius: Radii.r12),
            onTap: disabled ? null : () => Navigator.of(context).pop(month),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.s8,
                  vertical: Space.s8,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${name[0].toUpperCase()}${name.substring(1, 3)}',
                      style: AppText.body.copyWith(
                        fontWeight: FontWeight.w500,
                        color: nights == 0 ? AppPalette.muted : null,
                      ),
                    ),
                    const SizedBox(height: Space.s4),
                    Text(
                      nights == 0 ? '—' : '$nights',
                      style: AppText.caption.copyWith(
                        color: nights == 0 ? AppPalette.muted : accent2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Meta e soneca, logo abaixo do gráfico.
class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.goal, required this.showNaps});

  final int goal;
  final bool showNaps;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final style = AppText.micro.copyWith(color: AppPalette.muted);
    return Wrap(
      spacing: Space.s12,
      runSpacing: Space.s4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 18,
              height: 4,
              child: CustomPaint(painter: _DashPainter(AppPalette.muted)),
            ),
            const SizedBox(width: 6),
            Text('meta ${formatDurationCompact(goal)}', style: style),
          ],
        ),
        if (showNaps)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  border: Border.all(color: p.accent2, width: 1.25),
                  borderRadius: const BorderRadius.all(Radius.circular(2)),
                ),
              ),
              const SizedBox(width: 6),
              Text('soneca', style: style),
            ],
          ),
      ],
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + 3).clamp(0, size.width), size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Cartão do dia escolhido: título do dia, valor grande e, na comparação, um
/// bloco por mês (iguais em largura e altura) com a diferença embaixo.
/// ‹ › de 48dp andam de dia em dia.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.dayIndex,
    required this.a,
    required this.b,
    required this.dayA,
    required this.dayB,
    required this.today,
    required this.showNaps,
    required this.withYear,
    required this.canPrev,
    required this.canNext,
    required this.onPrev,
    required this.onNext,
  });

  final int dayIndex;
  final MonthChartData a;
  final MonthChartData? b;
  final DaySleep dayA;
  final DaySleep? dayB;
  final DateTime today;
  final bool showNaps;
  final bool withYear;
  final bool canPrev;
  final bool canNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    const box =
        BoxConstraints.tightFor(width: Sizes.minTap, height: Sizes.minTap);
    final p = Theme.of(context).extension<AppPalette>()!;
    final diff = diffOf(dayA.sleepMinutes, dayB?.sleepMinutes);

    final Widget body;
    if (b == null) {
      body = _DayValue(
        day: dayA,
        showNaps: showNaps,
        big: true,
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _DayTile(
                    dot: p.accent,
                    title:
                        '${formatMonthShort(a.month, withYear: withYear)} · ${formatWeekdayShort(dayA.date)}',
                    day: dayA,
                    showNaps: showNaps,
                  ),
                ),
                const SizedBox(width: Space.s8),
                Expanded(
                  child: _DayTile(
                    dot: p.comparisonBar,
                    title: dayB == null
                        ? formatMonthShort(b!.month, withYear: withYear)
                        : '${formatMonthShort(b!.month, withYear: withYear)} · ${formatWeekdayShort(dayB!.date)}',
                    day: dayB,
                    showNaps: showNaps,
                  ),
                ),
              ],
            ),
          ),
          if (diff != null) ...[
            const SizedBox(height: Space.s12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Space.s8,
              children: [
                Text(
                  'Diferença',
                  style: AppText.caption.copyWith(color: AppPalette.muted),
                ),
                _DeltaText(diff, text: formatDuration(diff.abs())),
              ],
            ),
          ],
        ],
      );
    }

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            tooltip: 'Dia anterior',
            constraints: box,
            onPressed: canPrev ? onPrev : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.s8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Dia ${dayIndex + 1} · ${formatDayLong(dayA.date, today: today)}',
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(color: AppPalette.muted),
                  ),
                  const SizedBox(height: Space.s8),
                  body,
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Próximo dia',
            constraints: box,
            onPressed: canNext ? onNext : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

/// Valor do dia (centralizado): duração e, se houver, a soneca.
class _DayValue extends StatelessWidget {
  const _DayValue(
      {required this.day, required this.showNaps, required this.big});

  final DaySleep? day;
  final bool showNaps;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final v = day?.sleepMinutes;
    final nap = showNaps ? (day?.napMinutes ?? 0) : 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          v == null ? 'sem registro' : formatDuration(v),
          textAlign: TextAlign.center,
          style: (big ? AppText.title : AppText.value).copyWith(
            color: v == null ? AppPalette.muted : p.accent2,
          ),
        ),
        if (nap > 0) ...[
          const SizedBox(height: Space.s4),
          Text(
            '+${nap}m de soneca',
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
        ],
      ],
    );
  }
}

/// Bloco de um mês na comparação. Os dois ficam com a mesma largura e altura.
class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.dot,
    required this.title,
    required this.day,
    required this.showNaps,
  });

  final Color dot;
  final String title;
  final DaySleep? day;
  final bool showNaps;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.s12),
      decoration: const BoxDecoration(
        color: AppPalette.field,
        borderRadius: Radii.r12,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: Space.s8),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppText.caption.copyWith(color: AppPalette.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.s8),
          _DayValue(day: day, showNaps: showNaps, big: false),
        ],
      ),
    );
  }
}

/// Diferença com seta: ↑ em destaque quando positiva, ↓ discreta quando negativa.
class _DeltaText extends StatelessWidget {
  const _DeltaText(this.delta, {required this.text, this.unit = ''});

  final int delta;

  /// Valor absoluto já formatado.
  final String text;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    if (delta == 0) {
      return Text(
        '±0$unit',
        style: AppText.caption.copyWith(color: AppPalette.muted),
      );
    }
    final up = delta > 0;
    return Text(
      '${up ? '↑' : '↓'} ${up ? '+' : '−'}$text$unit',
      style: AppText.caption.copyWith(
        color: up ? p.accent2 : AppPalette.muted,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// Tabela do mockup: Média de sono, Eficiência, Noites na meta e SRI; com a
/// coluna "Dif." quando há comparação.
class _StatsTable extends StatelessWidget {
  const _StatsTable({required this.a, required this.b, required this.withYear});

  final MonthChartData a;
  final MonthChartData? b;
  final bool withYear;

  @override
  Widget build(BuildContext context) {
    final cmp = b != null;
    final sa = a.summary;
    final sb = b?.summary;

    Widget head(String t, {bool strong = true}) => Padding(
          padding: const EdgeInsets.only(bottom: Space.s8),
          child: Text(
            t,
            style: AppText.caption.copyWith(
              color: strong ? AppPalette.text : AppPalette.muted,
              fontWeight: strong ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        );
    Widget label(String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s8),
          child: Text(
            t,
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
        );
    Widget value(String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s8),
          child: Text(
            t,
            style: AppText.caption.copyWith(
              color: AppPalette.text,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
    Widget diff(int? d, {required String Function(int) fmt, String unit = ''}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s8),
        child: d == null
            ? Text('--',
                style: AppText.caption.copyWith(color: AppPalette.muted))
            : _DeltaText(d, text: fmt(d.abs()), unit: unit),
      );
    }

    String time(int? m) => m == null ? '--' : formatDurationCompact(m);
    String pct(int? v) => v == null ? '--' : '$v%';
    String plain(int? v) => v == null ? '--' : '$v';

    TableRow row(
      String name,
      String va,
      String? vb,
      int? d,
      String Function(int) fmt, {
      String unit = '',
    }) =>
        TableRow(children: [
          label(name),
          value(va),
          if (cmp) value(vb ?? '--'),
          if (cmp) diff(d, fmt: fmt, unit: unit),
        ]);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RESUMO DO MÊS',
            style: AppText.label.copyWith(color: AppPalette.muted),
          ),
          const SizedBox(height: Space.s12),
          Table(
            columnWidths: cmp
                ? const {
                    0: FlexColumnWidth(1.5),
                    1: FlexColumnWidth(1),
                    2: FlexColumnWidth(1),
                    3: FlexColumnWidth(1.3),
                  }
                : const {0: FlexColumnWidth(1.5), 1: FlexColumnWidth(1)},
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(children: [
                head('', strong: false),
                head(formatMonthShort(a.month, withYear: withYear)),
                if (cmp) head(formatMonthShort(b!.month, withYear: withYear)),
                if (cmp) head('Dif.', strong: false),
              ]),
              row(
                'Média de sono',
                time(sa.avgMinutes),
                sb == null ? null : time(sb.avgMinutes),
                diffOf(sa.avgMinutes, sb?.avgMinutes),
                formatDurationCompact,
              ),
              row(
                'Eficiência',
                pct(sa.efficiencyPct),
                sb == null ? null : pct(sb.efficiencyPct),
                diffOf(sa.efficiencyPct, sb?.efficiencyPct),
                (v) => '$v',
                unit: '%',
              ),
              row(
                'Noites na meta',
                pct(sa.goalPct),
                sb == null ? null : pct(sb.goalPct),
                diffOf(sa.goalPct, sb?.goalPct),
                (v) => '$v',
                unit: '%',
              ),
              row(
                'SRI',
                plain(sa.sri),
                sb == null ? null : plain(sb.sri),
                diffOf(sa.sri, sb?.sri),
                (v) => '$v',
              ),
            ],
          ),
          const SizedBox(height: Space.s8),
          Text(
            cmp
                ? 'As médias consideram só as noites registradas. '
                    'SRI precisa de 7 noites seguidas no mês.'
                : 'As médias consideram só as noites registradas. '
                    'SRI precisa de 7 noites seguidas no mês.',
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
        ],
      ),
    );
  }
}
