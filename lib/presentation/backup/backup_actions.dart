import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../../domain/backup/backup_file.dart';
import '../../domain/backup/backup_merge.dart';
import '../../domain/backup/backup_service.dart';

/// Exportar: gera o arquivo, abre o compartilhar do sistema e, se a pessoa
/// escolheu um destino, anota a data do backup.
Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final service = ref.read(backupServiceProvider);
  final gateway = ref.read(backupGatewayProvider);
  final clock = ref.read(clockProvider);
  final info = ref.read(appInfoProvider);
  try {
    final file = await service.export(
      now: clock.now(),
      appVersion: info.version,
    );
    final shared = await gateway.share(
      fileName: BackupService.fileNameFor(clock.wallToday()),
      content: BackupCodec.encode(file),
    );
    if (!shared) return;
    await service.markExported(clock.now());
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Backup exportado. Guarde o arquivo num lugar seguro, como o '
          'Drive ou o seu e-mail.',
        ),
      ),
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Não foi possível exportar o backup.')),
    );
  }
}

/// Importar: escolhe o arquivo, mostra o que vai acontecer, pede confirmação
/// e só então grava.
Future<void> importBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final service = ref.read(backupServiceProvider);
  final gateway = ref.read(backupGatewayProvider);
  final clock = ref.read(clockProvider);

  final String? raw;
  try {
    raw = await gateway.pick();
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o arquivo.')),
    );
    return;
  }
  if (raw == null) return;

  final BackupFile file;
  final ImportPlan plan;
  try {
    file = BackupCodec.decode(raw);
    plan = await service.plan(file);
  } on BackupFormatException catch (e) {
    if (!context.mounted) return;
    await _info(context, 'Não foi possível importar', e.message);
    return;
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Não foi possível ler o arquivo.')),
    );
    return;
  }

  if (!context.mounted) return;
  if (plan.isEmpty && plan.fileSettings == null) {
    await _info(
      context,
      'Nada para importar',
      'Tudo o que está nesse arquivo já está no aparelho.',
    );
    return;
  }

  final restoreSettings = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => ImportConfirmDialog(file: file, plan: plan),
  );
  if (restoreSettings == null) return; // cancelou

  try {
    await service.apply(
      plan,
      now: clock.now(),
      restoreSettings: restoreSettings,
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'A importação parou no meio. Importe o mesmo arquivo de novo para '
          'concluir: o que já entrou não se repete.',
        ),
      ),
    );
    return;
  }
  messenger.showSnackBar(SnackBar(content: Text(_doneMessage(plan, restoreSettings))));
}

String _doneMessage(ImportPlan plan, bool settingsRestored) {
  final parts = <String>[
    if (plan.nights.changes > 0) _count(plan.nights.changes, 'noite', 'noites'),
    if (plan.naps.changes > 0) _count(plan.naps.changes, 'soneca', 'sonecas'),
    if (plan.tags.changes > 0) _count(plan.tags.changes, 'etiqueta', 'etiquetas'),
    if (settingsRestored) 'configurações',
  ];
  return parts.isEmpty
      ? 'Importação concluída.'
      : 'Importação concluída: ${parts.join(', ')}.';
}

String _count(int n, String one, String many) => '$n ${n == 1 ? one : many}';

Future<void> _info(BuildContext context, String title, String message) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Ok'),
        ),
      ],
    ),
  );
}

/// Diz, registro por registro, o que a importação fará. Devolve (pop) se as
/// configurações devem ser restauradas, ou null ao cancelar.
class ImportConfirmDialog extends StatefulWidget {
  const ImportConfirmDialog({super.key, required this.file, required this.plan});

  final BackupFile file;
  final ImportPlan plan;

  /// Texto de um tipo de registro: "Noites: 3 novas, 1 atualizada...".
  static String describe(
    MergeCounts c, {
    required String label,
    required String added,
    required String addedMany,
    required String updated,
    required String updatedMany,
    required String kept,
    required String keptMany,
    required String same,
    required String sameMany,
    String? replaced,
    String? replacedMany,
  }) {
    String n(int k, String one, String many) => '$k ${k == 1 ? one : many}';
    final parts = <String>[
      if (c.added > 0) n(c.added, added, addedMany),
      if (c.updated > 0)
        '${n(c.updated, updated, updatedMany)} com a versão do arquivo',
      if (c.replaced > 0 && replaced != null && replacedMany != null)
        '${n(c.replaced, replaced, replacedMany)} (o aparelho tinha outra no '
            'mesmo dia, mais antiga)',
      if (c.unchanged > 0) n(c.unchanged, same, sameMany),
      if (c.keptLocal > 0)
        '${n(c.keptLocal, kept, keptMany)} (a versão do aparelho é mais recente)',
    ];
    return parts.isEmpty
        ? '$label: nenhuma no arquivo.'
        : '$label: ${parts.join('; ')}.';
  }

  @override
  State<ImportConfirmDialog> createState() => _ImportConfirmDialogState();
}

class _ImportConfirmDialogState extends State<ImportConfirmDialog> {
  bool _restoreSettings = false;

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final file = widget.file;
    final d = file.exportedAt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final created = '${two(d.day)}/${two(d.month)}/${d.year} às '
        '${two(d.hour)}:${two(d.minute)}';

    final lines = [
      ImportConfirmDialog.describe(
        plan.nights,
        label: 'Noites',
        added: 'nova',
        addedMany: 'novas',
        updated: 'atualizada',
        updatedMany: 'atualizadas',
        replaced: 'substituída',
        replacedMany: 'substituídas',
        kept: 'mantida como está',
        keptMany: 'mantidas como estão',
        same: 'já igual no aparelho',
        sameMany: 'já iguais no aparelho',
      ),
      ImportConfirmDialog.describe(
        plan.naps,
        label: 'Sonecas',
        added: 'nova',
        addedMany: 'novas',
        updated: 'atualizada',
        updatedMany: 'atualizadas',
        kept: 'mantida como está',
        keptMany: 'mantidas como estão',
        same: 'já igual no aparelho',
        sameMany: 'já iguais no aparelho',
      ),
      ImportConfirmDialog.describe(
        plan.tags,
        label: 'Etiquetas',
        added: 'nova',
        addedMany: 'novas',
        updated: 'atualizada',
        updatedMany: 'atualizadas',
        kept: 'mantida como está',
        keptMany: 'mantidas como estão',
        same: 'já existente',
        sameMany: 'já existentes',
      ),
    ];

    return AlertDialog(
      title: const Text('Importar este backup?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Arquivo criado em $created'
              '${file.appVersion.isEmpty ? '' : ' (Eepy Moon ${file.appVersion})'}.',
              style: AppText.caption.copyWith(color: AppPalette.muted),
            ),
            const SizedBox(height: Space.s12),
            Text(
              'Vai mesclar o arquivo com o que já está no aparelho:',
              style: AppText.body,
            ),
            const SizedBox(height: Space.s8),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.s8),
                child: Text(line, key: ValueKey('import-line-${line.split(':').first}')),
              ),
            const SizedBox(height: Space.s4),
            Text(
              'Nada que está no aparelho é apagado só por não estar no arquivo. '
              'Registros que você apagou daqui, mas que estão no arquivo, '
              'voltam.',
              style: AppText.caption.copyWith(color: AppPalette.muted),
            ),
            if (plan.fileSettings != null) ...[
              const SizedBox(height: Space.s12),
              SwitchListTile(
                key: const ValueKey('import-restore-settings'),
                contentPadding: EdgeInsets.zero,
                value: _restoreSettings,
                onChanged: (v) => setState(() => _restoreSettings = v),
                title: const Text('Restaurar também as configurações'),
                subtitle: const Text(
                  'Meta de sono, tema, janela do SRI e lembretes passam a ser '
                  'os do arquivo.',
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('import-confirm'),
          onPressed: () => Navigator.of(context).pop(_restoreSettings),
          child: const Text('Importar'),
        ),
      ],
    );
  }
}
