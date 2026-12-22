import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/entities/tag.dart';
import '../widgets/tag_chip.dart';
import 'tag_icons.dart';

/// Seleção de etiquetas no Registro, em dois grupos (antes de dormir / durante
/// a noite). Dentro de cada grupo, vale a ordem escolhida pela pessoa; as marcadas
/// ganham um check e o grupo mostra quantas estão marcadas. O lápis abre o
/// gerenciador; o "+ Nova" de cada grupo já cria na família certa.
class TagPicker extends StatefulWidget {
  const TagPicker({
    super.key,
    required this.tags,
    required this.selected,
    required this.onToggle,
    required this.onCreate,
    required this.onManage,
  });

  final List<Tag> tags;
  final Set<String> selected;
  final ValueChanged<Tag> onToggle;
  final ValueChanged<TagKind> onCreate;
  final VoidCallback onManage;

  /// Quantas etiquetas cada grupo mostra antes de "Mais N". As marcadas
  /// aparecem sempre, mesmo além desse limite.
  static const int visibleLimit = 6;

  @override
  State<TagPicker> createState() => _TagPickerState();

  /// Na ordem que a pessoa escolheu (posição; empate por nome).
  static List<Tag> ordered(Iterable<Tag> tags) => tags.toList()..sort(Tag.compare);

  /// O que o grupo mostra recolhido: as [visibleLimit] primeiras mais as
  /// marcadas que ficaram de fora (para a pessoa sempre ver o que marcou).
  static List<Tag> collapsed(List<Tag> ordered, Set<String> selected) {
    if (ordered.length <= visibleLimit) return ordered;
    final head = ordered.take(visibleLimit).toList();
    return [
      ...head,
      ...ordered.skip(visibleLimit).where((t) => selected.contains(t.id)),
    ];
  }
}

class _TagPickerState extends State<TagPicker> {
  final Set<TagKind> _expanded = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Etiquetas (opcional)',
                style: AppText.caption.copyWith(color: AppPalette.muted),
              ),
            ),
            IconButton(
              tooltip: 'Editar etiquetas',
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: AppPalette.muted,
              onPressed: widget.onManage,
            ),
          ],
        ),
        for (final kind in TagKind.values) _group(kind),
      ],
    );
  }

  Widget _group(TagKind kind) {
    final inKind = TagPicker.ordered(widget.tags.where((t) => t.kind == kind));
    final marked = inKind.where((t) => widget.selected.contains(t.id)).length;
    final canCollapse = inKind.length > TagPicker.visibleLimit;
    final open = _expanded.contains(kind);
    final shown = canCollapse && !open
        ? TagPicker.collapsed(inKind, widget.selected)
        : inKind;
    final hidden = inKind.length - shown.length;
    return Padding(
      padding: const EdgeInsets.only(top: Space.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(kind.icon, size: 16, color: AppPalette.muted),
              const SizedBox(width: Space.s8),
              Expanded(
                child: Text(
                  kind.label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label.copyWith(color: AppPalette.muted),
                ),
              ),
              if (marked > 0)
                Text(
                  marked == 1 ? '1 marcada' : '$marked marcadas',
                  style: AppText.caption.copyWith(color: AppPalette.muted),
                ),
            ],
          ),
          Wrap(
            spacing: Space.s8,
            children: [
              for (final t in shown)
                TagChip(
                  label: t.name,
                  leading: widget.selected.contains(t.id) ? Icons.check_rounded : null,
                  selected: widget.selected.contains(t.id),
                  onTap: () => widget.onToggle(t),
                ),
              if (canCollapse && (open || hidden > 0))
                TagChip(
                  key: ValueKey('tag-more-${kind.dbValue}'),
                  label: open ? 'Ver menos' : 'Mais $hidden',
                  leading: open ? Icons.expand_less : Icons.expand_more,
                  selected: false,
                  onTap: () => setState(() {
                    open ? _expanded.remove(kind) : _expanded.add(kind);
                  }),
                ),
              TagChip(
                key: ValueKey('tag-new-${kind.dbValue}'),
                label: 'Nova',
                leading: Icons.add,
                selected: false,
                onTap: () => widget.onCreate(kind),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
