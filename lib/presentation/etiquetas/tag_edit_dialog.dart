import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/entities/tag.dart';
import '../widgets/tag_chip.dart';
import 'tag_icons.dart';

typedef TagDraft = ({String name, TagKind kind});

/// Diálogo de criar ou editar uma etiqueta (nome + família). Devolve o rascunho
/// ou null se cancelado. A gravação é de quem chamou.
///
/// [existing]: etiquetas ativas, para recusar nome repetido. Em edição, a
/// própria etiqueta ([initial]) não conta como repetida.
Future<TagDraft?> showTagEditDialog(
  BuildContext context, {
  Tag? initial,
  TagKind kind = TagKind.beforeSleep,
  required List<Tag> existing,
}) {
  return showDialog<TagDraft>(
    context: context,
    builder: (_) => _TagEditDialog(
      initial: initial,
      kind: initial?.kind ?? kind,
      existing: existing,
    ),
  );
}

class _TagEditDialog extends StatefulWidget {
  const _TagEditDialog({
    required this.initial,
    required this.kind,
    required this.existing,
  });

  final Tag? initial;
  final TagKind kind;
  final List<Tag> existing;

  @override
  State<_TagEditDialog> createState() => _TagEditDialogState();
}

class _TagEditDialogState extends State<_TagEditDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial?.name ?? '');
  late TagKind _kind = widget.kind;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _error => tagNameError(
        _controller.text,
        widget.existing,
        ignoreId: widget.initial?.id,
      );

  void _submit() {
    if (_error != null) return;
    Navigator.pop(context, (name: _controller.text.trim(), kind: _kind));
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final typed = _controller.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(editing ? 'Editar etiqueta' : 'Nova etiqueta'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: Tag.maxNameLength,
            textCapitalization: TextCapitalization.none,
            decoration: InputDecoration(
              labelText: 'Nome',
              // Só reclama depois que a pessoa começou a digitar.
              errorText: typed ? _error : null,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: Space.s12),
          Text(
            'Quando se aplica',
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
          const SizedBox(height: Space.s4),
          Wrap(
            spacing: Space.s8,
            children: [
              for (final k in TagKind.values)
                TagChip(
                  label: k.label,
                  leading: k.icon,
                  selected: _kind == k,
                  onTap: () => setState(() => _kind = k),
                ),
            ],
          ),
          Text(
            _kind.hint,
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: _error == null ? _submit : null,
          child: Text(editing ? 'Salvar' : 'Adicionar'),
        ),
      ],
    );
  }
}
