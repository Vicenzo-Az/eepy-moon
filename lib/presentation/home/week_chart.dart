import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/calendar.dart';
import '../../domain/services/sleep_analytics.dart';
import '../format.dart';

/// Barras dos últimos dias com a linha da meta. Só referência visual: sem
/// eixo numérico (decisão de UX); o toque leva ao gráfico mensal.
///
/// Sonecas aparecem como contorno empilhado sobre a barra da noite.
class WeekChart extends StatelessWidget {
  const WeekChart({
    super.key,
    required this.days,
    required this.goalMinutes,
    required this.today,
    this.onTap,
    this.height = 132,
  });

  final List<DaySleep> days;
  final int goalMinutes;
  final DateTime today;
  final VoidCallback? onTap;
  final double height;

  /// Texto lido pelo leitor de tela (o desenho não tem números).
  String get semanticsLabel {
    final parts = [
      for (final d in days)
        '${formatDayShort(d.date)}: '
            '${d.sleepMinutes == null ? 'sem registro' : formatDuration(d.sleepMinutes!)}',
    ];
    return 'Sono dos últimos ${days.length} dias. ${parts.join('; ')}. '
        'Meta ${formatDuration(goalMinutes)}.';
  }

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final todayDay = dateOnly(today);

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticsLabel,
      hint: onTap == null ? null : 'Abre o gráfico do mês',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.r12,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Sizes.minTap),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: height,
                width: double.infinity,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduce ? 1 : 0, end: 1),
                  duration:
                      reduce ? Duration.zero : const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, _) => CustomPaint(
                    painter: _WeekChartPainter(
                      days: days,
                      goalMinutes: goalMinutes,
                      progress: t,
                      bar: p.accent,
                      nap: p.accent2,
                      stub: AppPalette.line,
                      goalColor: AppPalette.muted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.s8),
              Row(
                children: [
                  for (final d in days)
                    Expanded(
                      child: Text(
                        formatWeekdayShort(d.date),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        softWrap: false,
                        style: AppText.micro.copyWith(
                          color: d.date == todayDay
                              ? p.accent2
                              : AppPalette.muted,
                          fontWeight: d.date == todayDay
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekChartPainter extends CustomPainter {
  _WeekChartPainter({
    required this.days,
    required this.goalMinutes,
    required this.progress,
    required this.bar,
    required this.nap,
    required this.stub,
    required this.goalColor,
  });

  final List<DaySleep> days;
  final int goalMinutes;
  final double progress;
  final Color bar;
  final Color nap;
  final Color stub;
  final Color goalColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty || size.isEmpty) return;

    var maxMinutes = goalMinutes;
    for (final d in days) {
      maxMinutes = math.max(maxMinutes, (d.sleepMinutes ?? 0) + d.napMinutes);
    }
    // Folga no topo para a barra mais alta não encostar na borda.
    final scale = size.height / (maxMinutes * 1.1);

    final slot = size.width / days.length;
    final barWidth = math.min(slot * 0.52, 32.0);
    const topRadius = Radius.circular(6);

    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      final cx = slot * i + slot / 2;
      final left = cx - barWidth / 2;
      final sleep = d.sleepMinutes;

      if (sleep == null) {
        // Sem registro: só um toco discreto, nunca uma barra de zero.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, size.height - 4, barWidth, 4),
            const Radius.circular(2),
          ),
          Paint()..color = stub,
        );
        continue;
      }

      final h = math.max(sleep * scale * progress, 2.0);
      final rect = Rect.fromLTWH(left, size.height - h, barWidth, h);
      canvas.drawRRect(
        RRect.fromRectAndCorners(rect, topLeft: topRadius, topRight: topRadius),
        Paint()..color = bar,
      );

      if (d.napMinutes > 0) {
        final nh = d.napMinutes * scale * progress;
        final napRect =
            Rect.fromLTWH(left + 0.75, rect.top - nh - 1, barWidth - 1.5, nh);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            napRect,
            topLeft: topRadius,
            topRight: topRadius,
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = nap,
        );
      }
    }

    // Linha da meta, tracejada, por cima das barras.
    final y = size.height - goalMinutes * scale;
    final paint = Paint()
      ..color = goalColor
      ..strokeWidth = 1;
    const dash = 5.0;
    const gap = 4.0;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WeekChartPainter old) =>
      old.days != days ||
      old.goalMinutes != goalMinutes ||
      old.progress != progress ||
      old.bar != bar ||
      old.nap != nap;
}
