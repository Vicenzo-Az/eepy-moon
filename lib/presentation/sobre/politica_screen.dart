import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';
import 'policy_blocks.dart';

/// Caminho do texto da política (o mesmo arquivo vira a página pública).
const String kPolicyAsset = 'docs/politica-de-privacidade.md';

/// Mostra a política de privacidade dentro do app, lida do asset.
class PoliticaScreen extends StatelessWidget {
  const PoliticaScreen({super.key, this.loader});

  /// Para testes: troca a leitura do asset.
  final Future<String> Function()? loader;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.s20,
                Space.s28,
                Space.s20,
                0,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Voltar',
                    icon: const Icon(Icons.arrow_back, color: AppPalette.muted),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: Space.s4),
                  Expanded(
                    child: Text(
                      'Privacidade',
                      style: AppText.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<String>(
                future: (loader ?? () => rootBundle.loadString(kPolicyAsset))(),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return const Center(
                      child: Text('Não foi possível abrir o texto.'),
                    );
                  }
                  if (!snap.hasData) return const SizedBox.shrink();
                  return _PolicyBody(blocks: parsePolicy(snap.data!));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicyBody extends StatelessWidget {
  const _PolicyBody({required this.blocks});

  final List<PolicyBlock> blocks;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('policy-body'),
      padding: const EdgeInsets.fromLTRB(
        Space.s20,
        Space.s16,
        Space.s20,
        Space.s28,
      ),
      children: [
        for (final b in blocks)
          switch (b.kind) {
            PolicyBlockKind.title => Padding(
                padding: const EdgeInsets.only(bottom: Space.s8),
                child: Semantics(
                  header: true,
                  child: Text(b.text, style: AppText.value),
                ),
              ),
            PolicyBlockKind.heading => Padding(
                padding: const EdgeInsets.only(top: Space.s20, bottom: Space.s4),
                child: Semantics(
                  header: true,
                  child: Text(b.text, style: AppText.value),
                ),
              ),
            PolicyBlockKind.paragraph => Padding(
                padding: const EdgeInsets.only(top: Space.s8),
                child: Text(b.text, style: AppText.body),
              ),
            PolicyBlockKind.bullet => Padding(
                padding: const EdgeInsets.only(top: Space.s4, left: Space.s8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('•  ', style: AppText.body),
                    Expanded(child: Text(b.text, style: AppText.body)),
                  ],
                ),
              ),
          },
      ],
    );
  }
}
