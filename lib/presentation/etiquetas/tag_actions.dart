import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../domain/entities/tag.dart';
import 'tag_edit_dialog.dart';

/// Fluxos de criar, editar e apagar etiqueta. Compartilhados pelo gerenciador
/// (Ajustes e lápis do Registro) e pelo "+ Nova" de cada grupo no Registro.

List<Tag> _activeTags(WidgetRef ref) =>
    ref.read(tagsProvider).valueOrNull ?? const <Tag>[];

/// Posição para uma etiqueta nova: no fim da família.
int nextTagPosition(Iterable<Tag> tags, TagKind kind) {
  var max = -1;
  for (final t in tags) {
    if (t.kind == kind && t.position > max) max = t.position;
  }
  return max + 1;
}

/// Ids da família [kind] depois de mover o item de [oldIndex] para [newIndex]
/// (índices como o `onReorderItem` do ReorderableListView entrega: [newIndex]
/// já considera a remoção do item).
List<String> reorderedIds(List<Tag> inKind, int oldIndex, int newIndex) {
  final ids = [for (final t in inKind) t.id];
  ids.insert(newIndex, ids.removeAt(oldIndex));
  return ids;
}

/// Pede nome e família e grava. Devolve a etiqueta criada (ou null).
Future<Tag?> createTagFlow(
  BuildContext context,
  WidgetRef ref, {
  TagKind kind = TagKind.beforeSleep,
}) async {
  final draft = await showTagEditDialog(
    context,
    kind: kind,
    existing: _activeTags(ref),
  );
  if (draft == null) return null;
  final tag = Tag(
    id: ref.read(idGeneratorProvider)(),
    name: draft.name,
    kind: draft.kind,
    position: nextTagPosition(_activeTags(ref), draft.kind),
    updatedAt: ref.read(clockProvider).now(),
  );
  await ref.read(sleepRepositoryProvider).saveTag(tag);
  return tag;
}

/// Renomeia e/ou troca a família. As noites marcadas continuam marcadas.
Future<void> editTagFlow(
  BuildContext context,
  WidgetRef ref,
  Tag tag,
) async {
  final draft = await showTagEditDialog(
    context,
    initial: tag,
    existing: _activeTags(ref),
  );
  if (draft == null) return;
  await ref.read(sleepRepositoryProvider).saveTag(
        tag
            .edited(
              name: draft.name,
              kind: draft.kind,
              at: ref.read(clockProvider).now(),
            )
            .moved(
              draft.kind == tag.kind
                  ? tag.position
                  : nextTagPosition(_activeTags(ref), draft.kind),
              ref.read(clockProvider).now(),
            ),
      );
}

/// Confirma (mostrando em quantas noites ela aparece) e apaga.
Future<bool> deleteTagFlow(
  BuildContext context,
  WidgetRef ref,
  Tag tag,
) async {
  final nights = ref.read(tagUsageProvider)[tag.id] ?? 0;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Apagar "${tag.name}"?'),
      content: Text(
        nights == 0
            ? 'Ela ainda não foi usada em nenhuma noite.'
            : 'Ela sai de ${nights == 1 ? '1 noite' : '$nights noites'} e deixa '
                'de entrar nas análises.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppPalette.danger),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Apagar'),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  await ref
      .read(sleepRepositoryProvider)
      .deleteTag(tag.id, ref.read(clockProvider).now());
  return true;
}
