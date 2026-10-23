import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../domain/services/sleep_analytics.dart';

/// Barras do mês, uma por dia, com eixo em horas, linha da meta e, se houver,
/// o mês de comparação desenhado por trás (mesma escala, cor menos intensa).
///
/// Sonecas aparecem em contorno sobre a barra da noite. Tocar ou arrastar o
/// dedo escolhe o dia ([onSelect]); não há barra de rolagem.
class MonthBarChart extends StatelessWidget {
  const MonthBarChart({
    super.key,
    required this.days,
    required this.goalMinutes,
    required this.selectedIndex,
    required this.onSelect,
    this.compareDays,
    this.showNaps = true,
    this.height = 220,
  });

  final List<DaySleep> days;
  final List<DaySleep>? compareDays;
  final int goalMinutes;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool showNaps;
  final double height;

  /// Larguras reservadas fora da área das barras (eixo Y e eixo X).
  static const double leftGutter = 32;
  static const double bottomGutter = 20;

  int _indexAt(double dx, double width) {
    final slot = (width - leftGutter) / days.length;
    final i = ((dx - leftGutter) / slot).floor();
    return i.clamp(0, days.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => onSelect(_indexAt(d.localPosition.dx, w)),
            onHorizontalDragStart: (d) =>
                onSelect(_indexAt(d.localPosition.dx, w)),
            onHorizontalDragUpdate: (d) =>
                onSelect(_indexAt(d.localPosition.dx, w)),
            child: CustomPaint(
              painter: _MonthChartPainter(
                days: days,
                compareDays: compareDays,
                goalMinutes: goalMinutes,
                selectedIndex: selectedIndex,
                showNaps: showNaps,
                bar: p.accent,
                selectedBar: p.accent2,
                compareBar: p.comparisonBar,
                nap: p.accent2,
                labelStyle: AppText.micro.copyWith(color: AppPalette.muted),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MonthChartPainter extends CustomPainter {
  _MonthChartPainter({
    required this.days,
    required this.compareDays,
    required this.goalMinutes,
    required this.selectedIndex,
    required this.showNaps,
    required this.bar,
    required this.selectedBar,
    required this.compareBar,
    required this.nap,
    required this.labelStyle,
  });

  final List<DaySleep> days;
  final List<DaySleep>? compareDays;
  final int goalMinutes;
  final int selectedIndex;
  final bool showNaps;
  final Color bar;
  final Color selectedBar;
  final Color compareBar;
  final Color nap;
  final TextStyle labelStyle;

  void _text(Canvas canvas, String text, Offset anchor, {bool right = false}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final dx = right ? anchor.dx - tp.width : anchor.dx - tp.width / 2;
    tp.paint(canvas, Offset(dx, anchor.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty || size.isEmpty) return;
    const left = MonthBarChart.leftGutter;
    const bottom = MonthBarChart.bottomGutter;
    const top = 6.0;
    final plotW = size.width - left;
    final plotH = size.height - bottom - top;
    if (plotW <= 0 || plotH <= 0) return;

    // Escala comum às duas séries (para a comparação valer), com eixo em
    // múltiplos de 2h.
    var maxMinutes = goalMinutes;
    for (final series in [days, if (compareDays != null) compareDays!]) {
      for (final d in series) {
        maxMinutes = math.max(
          maxMinutes,
          (d.sleepMinutes ?? 0) + (showNaps ? d.napMinutes : 0),
        );
      }
    }
    final maxY = ((maxMinutes * 1.05) / 120).ceil() * 120;
    double yOf(num minutes) => top + plotH * (1 - minutes / maxY);

    // Grade e rótulos do eixo Y.
    final grid = Paint()
      ..color = AppPalette.line
      ..strokeWidth = 1;
    for (var m = 0; m <= maxY; m += 120) {
      final y = yOf(m);
      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);
      _text(canvas, '${m ~/ 60}h', Offset(left - 6, y), right: true);
    }

    final slot = plotW / days.length;
    const topRadius = Radius.circular(3);

    // Faixa do dia selecionado.
    if (selectedIndex >= 0 && selectedIndex < days.length) {
      canvas.drawRect(
        Rect.fromLTWH(left + slot * selectedIndex, top, slot, plotH),
        Paint()..color = AppPalette.field,
      );
    }

    // Mês de comparação, por trás.
    final cmp = compareDays;
    if (cmp != null) {
      final w = math.min(slot * 0.86, 22.0);
      for (var i = 0; i < days.length && i < cmp.length; i++) {
        final v = cmp[i].sleepMinutes;
        if (v == null) continue;
        final cx = left + slot * i + slot / 2;
        final y = yOf(v);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(cx - w / 2, y, cx + w / 2, yOf(0)),
            topLeft: topRadius,
            topRight: topRadius,
          ),
          Paint()..color = compareBar,
        );
      }
    }

    // Mês principal.
    final barW = math.min(slot * (cmp == null ? 0.7 : 0.5), 18.0);
    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      final cx = left + slot * i + slot / 2;
      final v = d.sleepMinutes;
      if (v == null) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - barW / 2, yOf(0) - 3, barW, 3),
            const Radius.circular(1.5),
          ),
          Paint()..color = AppPalette.line,
        );
        continue;
      }
      final y = yOf(v);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(cx - barW / 2, y, cx + barW / 2, yOf(0)),
          topLeft: topRadius,
          topRight: topRadius,
        ),
        Paint()..color = i == selectedIndex ? selectedBar : bar,
      );
      if (showNaps && d.napMinutes > 0) {
        final napTop = yOf(v + d.napMinutes);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(cx - barW / 2 + 0.75, napTop, cx + barW / 2 - 0.75, y - 1),
            topLeft: topRadius,
            topRight: topRadius,
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.25
            ..color = nap,
        );
      }
    }

    // Linha da meta por cima.
    final gy = yOf(goalMinutes);
    final goalPaint = Paint()
      ..color = AppPalette.muted
      ..strokeWidth = 1;
    for (var x = left; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, gy), Offset(math.min(x + 5, size.width), gy), goalPaint);
    }

    // Eixo X: dias 1, 5, 10, ... e o último.
    for (var i = 0; i < days.length; i++) {
      final day = i + 1;
      if (day == 1 || day % 5 == 0) {
        _text(
          canvas,
          '$day',
          Offset(left + slot * i + slot / 2, size.height - bottom / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_MonthChartPainter old) =>
      old.days != days ||
      old.compareDays != compareDays ||
      old.goalMinutes != goalMinutes ||
      old.selectedIndex != selectedIndex ||
      old.showNaps != showNaps ||
      old.bar != bar ||
      old.compareBar != compareBar;
}
