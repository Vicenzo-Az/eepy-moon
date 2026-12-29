import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../widgets/app_card.dart';
import 'backup_actions.dart';

/// Texto do "Último backup".
String lastBackupLabel(DateTime? last, DateTime now) {
  if (last == null) return 'Último backup: nunca.';
  final days = now.difference(last).inDays;
  return switch (days) {
    <= 0 => 'Último backup: hoje.',
    1 => 'Último backup: ontem.',
    _ => 'Último backup: há $days dias.',
  };
}

/// Cartão de Ajustes: exportar e importar o backup.
class BackupCard extends ConsumerWidget {
  const BackupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(settingsProvider).valueOrNull?.lastBackupAt;
    final now = ref.watch(clockProvider).now();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ActionRow(
            key: const ValueKey('backup-export'),
            icon: Icons.ios_share_rounded,
            title: 'Exportar backup',
            subtitle: 'Gera um arquivo com suas noites, sonecas, etiquetas e '
                'configurações.',
            onTap: () => exportBackup(context, ref),
          ),
          const Divider(height: Space.s20, color: AppPalette.line),
          _ActionRow(
            key: const ValueKey('backup-import'),
            icon: Icons.file_open_outlined,
            title: 'Importar backup',
            subtitle: 'Mescla um arquivo com o que já está aqui. Você vê o que '
                'vai acontecer antes de confirmar.',
            onTap: () => importBackup(context, ref),
          ),
          const SizedBox(height: Space.s12),
          Text(
            lastBackupLabel(last, now),
            key: const ValueKey('backup-last'),
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
          const SizedBox(height: Space.s4),
          Text(
            'Seus dados ficam só neste aparelho. Exporte de vez em quando e '
            'guarde o arquivo no Drive ou no e-mail.',
            style: AppText.caption.copyWith(color: AppPalette.muted),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: Radii.r12,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Sizes.minTap),
        child: Row(
          children: [
            Icon(icon, color: AppPalette.muted),
            const SizedBox(width: Space.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body),
                  Text(
                    subtitle,
                    style: AppText.caption.copyWith(color: AppPalette.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
