import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import '../widgets/app_card.dart';
import 'politica_screen.dart';

/// Quem desenvolve o app (aparece em Sobre).
const String kDeveloperName = 'Vicenzo Escobar de Azambuja';

/// Sobre: versão, o que acontece com os dados, aviso de saúde, política de
/// privacidade e licenças de código aberto.
class SobreScreen extends ConsumerWidget {
  const SobreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(appInfoProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.s20,
            Space.s28,
            Space.s20,
            Space.s28,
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
                Expanded(child: Text('Sobre', style: AppText.title)),
              ],
            ),
            const SizedBox(height: Space.s20),
            Center(
              child: SvgPicture.asset(
                'assets/brand/eepy_moon_wordmark.svg',
                height: 48,
                semanticsLabel: 'Eepy Moon',
                placeholderBuilder: (_) => const SizedBox(height: 48),
              ),
            ),
            const SizedBox(height: Space.s8),
            Center(
              child: Text(
                'Um sono melhor, todo dia.',
                style: AppText.body.copyWith(color: AppPalette.muted),
                textAlign: TextAlign.center,
              ),
            ),
            if (info.isKnown) ...[
              const SizedBox(height: Space.s4),
              Center(
                child: Text(
                  'Versão ${info.version} (${info.build})',
                  key: const ValueKey('about-version'),
                  style: AppText.caption.copyWith(color: AppPalette.muted),
                ),
              ),
            ],
            const SizedBox(height: Space.s20),
            const _InfoCard(
              title: 'Seus dados ficam com você',
              body: 'Tudo o que você registra fica só neste aparelho. O app '
                  'não tem conta, não mostra anúncios e não envia seus dados '
                  'para servidor nenhum. Para não perder o histórico, exporte '
                  'um backup em Ajustes. No Android, o sistema também pode '
                  'incluir os dados do app no backup da sua conta Google, se '
                  'você ativou esse backup no aparelho.',
            ),
            const SizedBox(height: Space.s12),
            const _InfoCard(
              key: ValueKey('about-health-notice'),
              title: 'Aviso importante',
              body: 'O Eepy Moon é uma ferramenta de registro e '
                  'acompanhamento. Não é um dispositivo médico e não '
                  'diagnostica nem trata problemas de sono. Se o seu sono vem '
                  'sendo ruim por muito tempo, procure um profissional de '
                  'saúde.',
            ),
            const SizedBox(height: Space.s12),
            const _InfoCard(
              title: 'Sobre os números',
              body: 'As análises (regularidade, eficiência, comparação por '
                  'etiqueta) são estimativas feitas a partir do que você '
                  'registra. Mostram padrões, não causas.',
            ),
            const SizedBox(height: Space.s20),
            AppCard(
              child: Column(
                children: [
                  _LinkRow(
                    key: const ValueKey('about-privacy'),
                    title: 'Política de privacidade',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PoliticaScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: Space.s8, color: AppPalette.line),
                  _LinkRow(
                    key: const ValueKey('about-licenses'),
                    title: 'Licenças de código aberto',
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'Eepy Moon',
                      applicationVersion:
                          info.isKnown ? '${info.version} (${info.build})' : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.s20),
            Text(
              'Feito por $kDeveloperName. Fonte Plus Jakarta Sans, licença '
              'SIL Open Font License 1.1.',
              style: AppText.caption.copyWith(color: AppPalette.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: AppText.value)),
          const SizedBox(height: Space.s8),
          Text(body, style: AppText.body),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({super.key, required this.title, required this.onTap});

  final String title;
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
            Expanded(child: Text(title, style: AppText.body)),
            const Icon(Icons.chevron_right_rounded, color: AppPalette.muted),
          ],
        ),
      ),
    );
  }
}
