import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../format.dart';

/// Caixa de campo tocável (fundo `field`, borda `line`, 48dp de altura mínima).
class _FieldBox extends StatelessWidget {
  const _FieldBox({
    required this.semanticsLabel,
    required this.text,
    required this.isPlaceholder,
    required this.icon,
    required this.onTap,
  });

  final String semanticsLabel;
  final String text;
  final bool isPlaceholder;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: Radii.r8,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: Sizes.minTap),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.s12,
            vertical: Space.s8,
          ),
          decoration: BoxDecoration(
            color: AppPalette.field,
            borderRadius: Radii.r8,
            border: Border.all(color: AppPalette.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: AppText.value.copyWith(
                    color: isPlaceholder ? AppPalette.muted : null,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: AppPalette.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Campo de horário (24h) com rótulo; abre o seletor de hora do sistema.
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.minutes,
    required this.onChanged,
    this.pickerInitialMinutes = 12 * 60,
  });

  final String label;

  /// Minutos desde a meia-noite, ou null (vazio).
  final int? minutes;
  final ValueChanged<int> onChanged;

  /// Hora que o seletor mostra quando o campo está vazio.
  final int pickerInitialMinutes;

  Future<void> _pick(BuildContext context) async {
    final start = minutes ?? pickerInitialMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
      helpText: label,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) onChanged(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final m = minutes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption.copyWith(color: AppPalette.muted)),
        const SizedBox(height: Space.s8),
        _FieldBox(
          semanticsLabel: m == null
              ? '$label: não preenchido'
              : '$label: ${formatClock(m)}',
          text: m == null ? '--:--' : formatClock(m),
          isPlaceholder: m == null,
          icon: Icons.schedule,
          onTap: () => _pick(context),
        ),
      ],
    );
  }
}

/// Campo de dia; abre o seletor de data (até hoje).
class DayField extends StatelessWidget {
  const DayField({
    super.key,
    required this.label,
    required this.day,
    required this.today,
    required this.onChanged,
  });

  final String label;

  /// Meia-noite do dia escolhido, em hora flutuante (UTC).
  final DateTime day;
  final DateTime today;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    DateTime local(DateTime d) => DateTime(d.year, d.month, d.day);
    var first = today.subtract(const Duration(days: 730));
    if (day.isBefore(first)) first = day;
    final picked = await showDatePicker(
      context: context,
      initialDate: local(day),
      firstDate: local(first),
      lastDate: local(today),
      helpText: label,
    );
    if (picked != null) {
      onChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = formatDayLong(day, today: today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption.copyWith(color: AppPalette.muted)),
        const SizedBox(height: Space.s8),
        _FieldBox(
          semanticsLabel: '$label: $text',
          text: text,
          isPlaceholder: false,
          icon: Icons.calendar_today_outlined,
          onTap: () => _pick(context),
        ),
      ],
    );
  }
}
