import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/entities/app_settings.dart';
import '../backup/backup_card.dart';
import '../etiquetas/tag_manager_dialog.dart';
import '../format.dart';
import '../sobre/sobre_screen.dart';
import '../widgets/app_card.dart';
import '../widgets/pickers.dart';
import '../widgets/segmented_tabs.dart';

/// Passo da meta de sono, em minutos.
const int kGoalStepMinutes = 15;

/// Configurações: tema, meta, janela do SRI, lembretes, etiquetas, backup e
/// Sobre.
/// Toda mudança é salva na hora; não há botão "Salvar".
class ConfiguracoesScreen extends ConsumerWidget {
  const ConfiguracoesScreen({super.key});

  Future<void> _update(
    WidgetRef ref,
    AppSettings current,
    AppSettings Function(AppSettings s) change,
  ) {
    final next = change(current).copyWith(updatedAt: ref.read(clockProvider).now());
    return ref.read(settingsRepositoryProvider).save(next);
  }

  /// Liga/desliga um lembrete. Ao ligar, pede a permissão de notificação: se o
  /// sistema negar, o lembrete continua desligado e o usuário é avisado.
  Future<void> _toggleReminder(
    BuildContext context,
    WidgetRef ref,
    AppSettings current,
    bool enable,
    AppSettings Function(AppSettings s) change,
  ) async {
    if (enable) {
      final messenger = ScaffoldMessenger.of(context);
      final granted =
          await ref.read(reminderSchedulerProvider).requestPermission();
      if (!granted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Sem permissão para notificações. Ative nas configurações do '
                'sistema para receber os lembretes.',
              ),
            ),
          );
        return;
      }
    }
    await _update(ref, current, change);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final s = settings.valueOrNull;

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
            Text('Configurações', style: AppText.title),
            const SizedBox(height: Space.s20),
            if (s == null)
              Text(
                settings.hasError
                    ? 'Não foi possível carregar as configurações.'
                    : '',
                style: AppText.body.copyWith(color: AppPalette.muted),
              )
            else ...[
              const _SectionLabel('Aparência'),
              _ThemeGrid(
                selectedId: AppPalette.byId(s.themePreset).id,
                onSelected: (id) =>
                    _update(ref, s, (x) => x.copyWith(themePreset: id)),
              ),
              const SizedBox(height: Space.s20),
              const _SectionLabel('Meta de sono'),
              AppCard(
                child: _GoalStepper(
                  minutes: s.sleepGoalMinutes,
                  onChanged: (m) =>
                      _update(ref, s, (x) => x.copyWith(sleepGoalMinutes: m)),
                ),
              ),
              const SizedBox(height: Space.s20),
              const _SectionLabel('Regularidade e eficiência'),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Janela de cálculo', style: AppText.body),
                    const SizedBox(height: Space.s4),
                    Text(
                      'Quantos dias entram no SRI e na eficiência média da Home.',
                      style: AppText.caption.copyWith(color: AppPalette.muted),
                    ),
                    const SizedBox(height: Space.s12),
                    SegmentedTabs(
                      labels: [
                        for (final d in AppSettings.allowedSriWindows)
                          '$d dias',
                      ],
                      selectedIndex:
                          AppSettings.allowedSriWindows.indexOf(s.sriWindowDays),
                      onChanged: (i) => _update(
                        ref,
                        s,
                        (x) => x.copyWith(
                          sriWindowDays: AppSettings.allowedSriWindows[i],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.s20),
              const _SectionLabel('Etiquetas'),
              AppCard(
                child: InkWell(
                  borderRadius: Radii.r12,
                  onTap: () => showTagManager(context),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Sizes.minTap),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Gerenciar etiquetas', style: AppText.body),
                              Text(
                                'Criar, renomear, trocar de grupo ou apagar.',
                                style: AppText.caption
                                    .copyWith(color: AppPalette.muted),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppPalette.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.s20),
              const _SectionLabel('Lembretes'),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ReminderRow(
                      title: 'Hora de deitar',
                      enabled: s.bedtimeReminderEnabled,
                      minutes: s.bedtimeReminderMinutes,
                      onToggle: (v) => _toggleReminder(
                        context,
                        ref,
                        s,
                        v,
                        (x) => x.copyWith(bedtimeReminderEnabled: v),
                      ),
                      onTime: (m) => _update(
                        ref,
                        s,
                        (x) => x.copyWith(bedtimeReminderMinutes: m),
                      ),
                    ),
                    const Divider(height: Space.s28, color: AppPalette.line),
                    _ReminderRow(
                      title: 'Registrar a noite',
                      enabled: s.logReminderEnabled,
                      minutes: s.logReminderMinutes,
                      onToggle: (v) => _toggleReminder(
                        context,
                        ref,
                        s,
                        v,
                        (x) => x.copyWith(logReminderEnabled: v),
                      ),
                      onTime: (m) => _update(
                        ref,
                        s,
                        (x) => x.copyWith(logReminderMinutes: m),
                      ),
                    ),
                    const SizedBox(height: Space.s12),
                    Text(
                      'Uma notificação por dia, no horário escolhido. Pode '
                      'atrasar alguns minutos, conforme a economia de bateria '
                      'do aparelho.',
                      style: AppText.caption.copyWith(color: AppPalette.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.s20),
              const _SectionLabel('Backup'),
              const BackupCard(),
              const SizedBox(height: Space.s20),
              const _SectionLabel('Sobre'),
              AppCard(
                child: InkWell(
                  key: const ValueKey('open-about'),
                  borderRadius: Radii.r12,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SobreScreen()),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Sizes.minTap),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Sobre o Eepy Moon', style: AppText.body),
                              Text(
                                'Versão, privacidade e licenças.',
                                style: AppText.caption
                                    .copyWith(color: AppPalette.muted),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppPalette.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s8),
      child: Text(
        text.toUpperCase(),
        style: AppText.label.copyWith(color: AppPalette.muted),
      ),
    );
  }
}

class _ThemeGrid extends StatelessWidget {
  const _ThemeGrid({required this.selectedId, required this.onSelected});

  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    const all = AppPalette.all;
    Widget tile(AppPalette p) => Expanded(
          child: _ThemeTile(
            palette: p,
            selected: p.id == selectedId,
            onTap: () => onSelected(p.id),
          ),
        );
    return Column(
      children: [
        for (var i = 0; i < all.length; i += 2) ...[
          if (i > 0) const SizedBox(height: Space.s8),
          Row(
            children: [
              tile(all[i]),
              const SizedBox(width: Space.s8),
              if (i + 1 < all.length) tile(all[i + 1]) else const Spacer(),
            ],
          ),
        ],
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = Theme.of(context).extension<AppPalette>()!;
    Widget dot(Color c) => Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(color: AppPalette.line),
          ),
        );
    return Semantics(
      button: true,
      selected: selected,
      label: 'Tema ${palette.name}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: current.surface,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.r12,
          side: BorderSide(
            color: selected ? current.accent2 : AppPalette.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          customBorder: const RoundedRectangleBorder(borderRadius: Radii.r12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.all(Space.s12),
              child: Row(
                children: [
                  dot(palette.bg),
                  const SizedBox(width: 4),
                  dot(palette.accent),
                  const SizedBox(width: 4),
                  dot(palette.accent2),
                  const SizedBox(width: Space.s8),
                  Expanded(child: Text(palette.name, style: AppText.body)),
                  if (selected)
                    Icon(Icons.check_rounded, size: 18, color: current.accent2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalStepper extends StatelessWidget {
  const _GoalStepper({required this.minutes, required this.onChanged});

  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final canDown = minutes - kGoalStepMinutes >= AppSettings.minGoalMinutes;
    final canUp = minutes + kGoalStepMinutes <= AppSettings.maxGoalMinutes;
    return Row(
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          tooltip: 'Diminuir meta',
          onPressed: canDown ? () => onChanged(minutes - kGoalStepMinutes) : null,
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                formatDuration(minutes),
                textAlign: TextAlign.center,
                style: AppText.title.copyWith(color: p.accent2),
              ),
              const SizedBox(height: Space.s4),
              Text(
                'por noite',
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: AppPalette.muted),
              ),
            ],
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          tooltip: 'Aumentar meta',
          onPressed: canUp ? () => onChanged(minutes + kGoalStepMinutes) : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return IconButton(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: p.accent.withValues(alpha: 0.28),
        foregroundColor: p.accent2,
        disabledBackgroundColor: AppPalette.field,
        disabledForegroundColor: AppPalette.muted,
      ),
      constraints: const BoxConstraints.tightFor(
        width: Sizes.minTap,
        height: Sizes.minTap,
      ),
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.title,
    required this.enabled,
    required this.minutes,
    required this.onToggle,
    required this.onTime,
  });

  final String title;
  final bool enabled;
  final int minutes;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: AppText.body)),
            Semantics(
              label: title,
              child: Switch(value: enabled, onChanged: onToggle),
            ),
          ],
        ),
        if (enabled) ...[
          const SizedBox(height: Space.s8),
          TimeField(label: 'Horário · $title', minutes: minutes, onChanged: onTime),
        ],
      ],
    );
  }
}
