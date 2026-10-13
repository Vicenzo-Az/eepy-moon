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
import '../widgets/app_card.dart';
import '../widgets/moon_rating.dart';
import '../widgets/pickers.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/tag_chip.dart';
import 'registro_form.dart';

enum RegistroTab { sono, soneca }

/// Registro de noite ou de soneca; também edita uma noite existente.
///
/// [initialSleep] e [initialNap] pré-preenchem o formulário (usados nos
/// testes e, depois, para atalhos).
class RegistroScreen extends ConsumerStatefulWidget {
  const RegistroScreen({
    super.key,
    this.editing,
    this.initialSleep,
    this.initialNap,
    this.initialTab = RegistroTab.sono,
  });

  final SleepEntry? editing;
  final SleepFormState? initialSleep;
  final NapFormState? initialNap;
  final RegistroTab initialTab;

  @override
  ConsumerState<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends ConsumerState<RegistroScreen> {
  late RegistroTab _tab;
  late SleepFormState _sleep;
  late NapFormState _nap;
  String? _editingId;
  String? _error;
  bool _saving = false;

  bool get _isEditing => _editingId != null;

  @override
  void initState() {
    super.initState();
    final today = ref.read(clockProvider).wallToday();
    final editing = widget.editing;
    _tab = editing != null ? RegistroTab.sono : widget.initialTab;
    _sleep = widget.initialSleep ??
        (editing != null
            ? SleepFormState.fromEntry(editing)
            : SleepFormState(day: today));
    _nap = widget.initialNap ?? NapFormState(day: today);
    _editingId = editing?.id;
  }

  void _setSleep(SleepFormState s) => setState(() {
        _sleep = s;
        _error = null;
      });

  void _setNap(NapFormState n) => setState(() {
        _nap = n;
        _error = null;
      });

  Future<void> _save() async {
    if (_saving) return;
    final repo = ref.read(sleepRepositoryProvider);
    final now = ref.read(clockProvider).now();
    final newId = ref.read(idGeneratorProvider);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_tab == RegistroTab.sono) {
        final editing = _isEditing;
        final entry = _sleep.toEntry(id: _editingId ?? newId(), updatedAt: now);
        await repo.saveNight(entry);
        _finish(editing ? 'Registro atualizado.' : 'Noite registrada.');
      } else {
        final nap = _nap.toNap(id: newId(), updatedAt: now);
        await repo.saveNap(nap);
        _finish('Soneca registrada.');
      }
    } on DuplicateNightException catch (e) {
      await _offerEditExisting(e);
    } on InvalidEntryException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _finish(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    Navigator.of(context).maybePop();
  }

  Future<void> _offerEditExisting(DuplicateNightException e) async {
    final existing = await ref.read(sleepRepositoryProvider).nightOn(e.logDate);
    if (!mounted || existing == null) return;
    final today = ref.read(clockProvider).wallToday();
    final edit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dia já registrado'),
        content: Text(
          'Já existe uma noite registrada para '
          '${formatDayLong(e.logDate, today: today)}. '
          'Quer editar o registro existente?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Editar'),
          ),
        ],
      ),
    );
    if (edit == true && mounted) {
      setState(() {
        _editingId = existing.id;
        _sleep = SleepFormState.fromEntry(existing);
        _error = null;
      });
    }
  }

  Future<void> _createTag(List<Tag> existing) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NewTagDialog(),
    );
    if (name == null || !mounted) return;

    final lower = name.toLowerCase();
    final same = existing.where((t) => t.name.toLowerCase() == lower);
    final String id;
    if (same.isNotEmpty) {
      id = same.first.id;
    } else {
      final tag = Tag(
        id: ref.read(idGeneratorProvider)(),
        name: name,
        updatedAt: ref.read(clockProvider).now(),
      );
      await ref.read(sleepRepositoryProvider).saveTag(tag);
      id = tag.id;
    }
    if (mounted) _setSleep(_sleep.withTag(id, selected: true));
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(clockProvider).wallToday();
    final tags = ref.watch(tagsProvider).valueOrNull ?? const <Tag>[];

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
            Row(
              children: [
                IconButton(
                  tooltip: 'Voltar',
                  icon: const Icon(Icons.arrow_back, color: AppPalette.muted),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: Space.s4),
                Expanded(
                  child: Text(
                    _isEditing ? 'Editar registro' : 'Novo registro',
                    style: AppText.title,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.s20),
            if (!_isEditing) ...[
              SegmentedTabs(
                labels: const ['Sono', 'Soneca'],
                selectedIndex: _tab.index,
                onChanged: (i) => setState(() {
                  _tab = RegistroTab.values[i];
                  _error = null;
                }),
              ),
              const SizedBox(height: Space.s20),
            ],
            if (_tab == RegistroTab.sono)
              ..._sleepSection(today, tags)
            else
              ..._napSection(today),
            if (_error != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: AppText.caption.copyWith(color: AppPalette.danger),
                ),
              ),
              const SizedBox(height: Space.s12),
            ],
            _SaveButton(saving: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }

  List<Widget> _sleepSection(DateTime today, List<Tag> tags) {
    final estimate = _sleep.estimatedSleepMinutes;
    return [
      AppCard(
        child: DayField(
          label: 'Dia em que acordou',
          day: _sleep.day,
          today: today,
          onChanged: (d) => _setSleep(_sleep.copyWith(day: d)),
        ),
      ),
      const SizedBox(height: Space.s16),
      AppCard(
        child: TimeField(
          label: 'Hora que foi deitar',
          minutes: _sleep.bedMinutes,
          pickerInitialMinutes: 23 * 60,
          onChanged: (m) => _setSleep(_sleep.copyWith(bedMinutes: m)),
        ),
      ),
      const SizedBox(height: Space.s16),
      AppCard(child: _solSlider()),
      const SizedBox(height: Space.s16),
      AppCard(
        child: TimeField(
          label: 'Hora que acordou',
          minutes: _sleep.wakeMinutes,
          pickerInitialMinutes: 7 * 60,
          onChanged: (m) => _setSleep(_sleep.copyWith(wakeMinutes: m)),
        ),
      ),
      const SizedBox(height: Space.s16),
      _ValueRow(
        label: 'Sono estimado',
        value: estimate == null ? '--' : formatDuration(estimate),
      ),
      const SizedBox(height: Space.s16),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Qualidade percebida',
              style: AppText.caption.copyWith(color: AppPalette.muted),
            ),
            const SizedBox(height: Space.s12),
            MoonRating(
              value: _sleep.quality,
              onChanged: (q) => _setSleep(
                q == null
                    ? _sleep.copyWith(clearQuality: true)
                    : _sleep.copyWith(quality: q),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: Space.s16),
      AppCard(child: _tagsSection(tags)),
      const SizedBox(height: Space.s20),
    ];
  }

  Widget _solSlider() {
    final sol = _sleep.solMinutes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quanto tempo acha que demorou pra dormir',
          style: AppText.caption.copyWith(color: AppPalette.muted),
        ),
        const SizedBox(height: Space.s8),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: sol.toDouble(),
                min: 0,
                max: SleepFormState.maxSolMinutes.toDouble(),
                divisions: SleepFormState.maxSolMinutes ~/ 5,
                semanticFormatterCallback: (v) => '${v.round()} minutos',
                onChanged: (v) =>
                    _setSleep(_sleep.copyWith(solMinutes: v.round())),
              ),
            ),
            SizedBox(
              width: 76,
              child: Text(
                '$sol min',
                textAlign: TextAlign.end,
                style: AppText.value,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tagsSection(List<Tag> tags) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Etiquetas (opcional)',
          style: AppText.caption.copyWith(color: AppPalette.muted),
        ),
        const SizedBox(height: Space.s8),
        Wrap(
          spacing: Space.s8,
          children: [
            for (final t in tags)
              TagChip(
                label: t.name,
                selected: _sleep.tagIds.contains(t.id),
                onTap: () => _setSleep(
                  _sleep.withTag(
                    t.id,
                    selected: !_sleep.tagIds.contains(t.id),
                  ),
                ),
              ),
            TagChip(
              label: 'Nova',
              leading: Icons.add,
              selected: false,
              onTap: () => _createTag(tags),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _napSection(DateTime today) {
    final duration = _nap.validDurationMinutes;
    return [
      AppCard(
        child: DayField(
          label: 'Dia da soneca',
          day: _nap.day,
          today: today,
          onChanged: (d) => _setNap(_nap.copyWith(day: d)),
        ),
      ),
      const SizedBox(height: Space.s16),
      AppCard(
        child: TimeField(
          label: 'Início da soneca',
          minutes: _nap.startMinutes,
          pickerInitialMinutes: 14 * 60,
          onChanged: (m) => _setNap(_nap.copyWith(startMinutes: m)),
        ),
      ),
      const SizedBox(height: Space.s16),
      AppCard(
        child: TimeField(
          label: 'Fim da soneca',
          minutes: _nap.endMinutes,
          pickerInitialMinutes: 15 * 60,
          onChanged: (m) => _setNap(_nap.copyWith(endMinutes: m)),
        ),
      ),
      const SizedBox(height: Space.s16),
      _ValueRow(
        label: 'Duração',
        value: duration == null ? '--' : formatDuration(duration),
      ),
      const SizedBox(height: Space.s20),
    ];
  }
}

/// Linha de resultado calculado (sono estimado, duração da soneca): faixa mais
/// clara que o cartão, com o valor em destaque.
class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final hasValue = value != '--';
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.s16,
          vertical: Space.s16,
        ),
        decoration: BoxDecoration(
          color: Color.alphaBlend(AppPalette.field, p.surface),
          borderRadius: Radii.r12,
        ),
        child: Row(
          children: [
            // O rótulo cede espaço (e quebra linha) em vez de estourar a linha
            // com fonte grande do sistema.
            Expanded(
              child: Text(
                label,
                style: AppText.body.copyWith(color: AppPalette.muted),
              ),
            ),
            const SizedBox(width: Space.s8),
            Text(
              value,
              style: AppText.title.copyWith(
                color: hasValue ? p.accent2 : AppPalette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.saving, required this.onPressed});

  final bool saving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          shape: const RoundedRectangleBorder(borderRadius: Radii.r12),
        ),
        onPressed: saving ? null : onPressed,
        child: Text(saving ? 'Salvando…' : 'Salvar', style: AppText.value),
      ),
    );
  }
}

class _NewTagDialog extends StatefulWidget {
  const _NewTagDialog();

  @override
  State<_NewTagDialog> createState() => _NewTagDialogState();
}

class _NewTagDialogState extends State<_NewTagDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = _controller.text.trim();
    return AlertDialog(
      title: const Text('Nova etiqueta'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: Tag.maxNameLength,
        textCapitalization: TextCapitalization.none,
        decoration: const InputDecoration(labelText: 'Nome'),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) {
          if (name.isNotEmpty) Navigator.pop(context, name);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: name.isEmpty ? null : () => Navigator.pop(context, name),
          child: const Text('Adicionar'),
        ),
      ],
    );
  }
}
