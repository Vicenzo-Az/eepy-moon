import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/entities/tag.dart';
import 'tag_actions.dart';
import 'tag_icons.dart';

/// Gerenciador de etiquetas: lista por família, com editar e apagar, e botão
/// para criar. Usado no lápis do Registro e em Ajustes.
Future<void> showTagManager(BuildContext context) => showDialog<void>(
      context: context,
      builder: (_) => const TagManagerDialog(),
    );

class TagManagerDialog extends ConsumerStatefulWidget {
  const TagManagerDialog({super.key});

  static String usageLabel(int nights) => switch (nights) {
        0 => 'Sem uso ainda',
        1 => 'Em 1 noite',
        _ => 'Em $nights noites',
      };

  @override
  ConsumerState<TagManagerDialog> createState() => _TagManagerDialogState();
}

class _TagManagerDialogState extends ConsumerState<TagManagerDialog> {
  /// Ordem recém-escolhida, até o banco confirmar. Sem isso a lista volta por
  /// um instante à ordem antiga (e mostra o nome anterior em cada posição)
  /// enquanto a gravação não chega pelo stream.
  final Map<TagKind, List<String>> _pending = {};

  List<Tag> _ordered(TagKind kind, List<Tag> all) {
    final base = [for (final t in all) if (t.kind == kind) t];
    final pending = _pending[kind];
    if (pending == null) return base;
    final baseIds = [for (final t in base) t.id];
    if (listEquals(baseIds, pending)) {
      _pending.remove(kind); // o banco já confirmou
      return base;
    }
    final byId = {for (final t in base) t.id: t};
    return [
      for (final id in pending)
        if (byId.containsKey(id)) byId[id]!,
      ...base.where((t) => !pending.contains(t.id)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tags = ref.watch(tagsProvider).valueOrNull ?? const <Tag>[];
    final usage = ref.watch(tagUsageProvider);
    final height = MediaQuery.sizeOf(context).height;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: Space.s20,
        vertical: Space.s28,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 440, maxHeight: height * 0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.s20,
                Space.s16,
                Space.s8,
                0,
              ),
              child: Row(
                children: [
                  Expanded(child: Text('Etiquetas', style: AppText.title)),
                  IconButton(
                    tooltip: 'Fechar',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, 0),
              child: Text(
                'Arraste pela alça para ordenar. No Registro, as primeiras '
                'aparecem primeiro e as demais ficam em "Mais".',
                style: AppText.caption.copyWith(color: AppPalette.muted),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  Space.s20,
                  Space.s4,
                  Space.s20,
                  Space.s8,
                ),
                children: [
                  for (final kind in TagKind.values) ...[
                    _GroupHeader(kind),
                    ..._rows(context, ref, _ordered(kind, tags), usage),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.s16),
              child: FilledButton.icon(
                onPressed: () => createTagFlow(context, ref),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nova etiqueta'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _rows(
    BuildContext context,
    WidgetRef ref,
    List<Tag> tags,
    Map<String, int> usage,
  ) {
    if (tags.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.s8),
          child: Text(
            'Nenhuma etiqueta aqui.',
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
        ),
      ];
    }
    final kind = tags.first.kind;
    Future<void> move(int from, int to) async {
      final ids = reorderedIds(tags, from, to);
      setState(() => _pending[kind] = ids);
      try {
        await ref
            .read(sleepRepositoryProvider)
            .reorderTags(ids, ref.read(clockProvider).now());
      } catch (_) {
        if (mounted) setState(() => _pending.remove(kind));
        rethrow;
      }
    }

    return [
      ReorderableListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        onReorderItem: move,
        children: [
          for (var i = 0; i < tags.length; i++)
            _row(context, ref, tags, i, usage, move),
        ],
      ),
    ];
  }

  Widget _row(
    BuildContext context,
    WidgetRef ref,
    List<Tag> tags,
    int i,
    Map<String, int> usage,
    Future<void> Function(int from, int to) move,
  ) {
    final t = tags[i];
    return Semantics(
      key: ValueKey('tag-row-${t.id}'),
      customSemanticsActions: {
        if (i > 0)
          const CustomSemanticsAction(label: 'Mover para cima'): () =>
              move(i, i - 1),
        if (i < tags.length - 1)
          const CustomSemanticsAction(label: 'Mover para baixo'): () =>
              move(i, i + 1),
      },
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: i,
            child: Tooltip(
              message: 'Arrastar para reordenar ${t.name}',
              child: Padding(
                key: ValueKey('tag-drag-${t.id}'),
                padding: const EdgeInsets.only(right: Space.s8),
                child: const SizedBox(
                  width: 32,
                  height: 48,
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    size: 22,
                    color: AppPalette.muted,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.s8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.name, style: AppText.body),
                  Text(
                    TagManagerDialog.usageLabel(usage[t.id] ?? 0),
                    style: AppText.caption.copyWith(color: AppPalette.muted),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            key: ValueKey('tag-edit-${t.id}'),
            tooltip: 'Editar ${t.name}',
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () => editTagFlow(context, ref, t),
          ),
          IconButton(
            key: ValueKey('tag-delete-${t.id}'),
            tooltip: 'Apagar ${t.name}',
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppPalette.danger,
            ),
            onPressed: () => deleteTagFlow(context, ref, t),
          ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.kind);

  final TagKind kind;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Space.s12),
      child: Row(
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
        ],
      ),
    );
  }
}
