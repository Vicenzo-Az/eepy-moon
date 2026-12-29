import 'dart:io';

import 'package:eepy_moon/app/app_info.dart';
import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/presentation/configuracoes/configuracoes_screen.dart';
import 'package:eepy_moon/presentation/sobre/policy_blocks.dart';
import 'package:eepy_moon/presentation/sobre/politica_screen.dart';
import 'package:eepy_moon/presentation/sobre/sobre_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Future<void> _pump(WidgetTester tester, Widget home, {AppInfo? info}) async {
  tester.view.physicalSize = const Size(1080, 6000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    testApp(
      overrides: [
        sleepRepositoryProvider.overrideWithValue(InMemorySleepRepository()),
        settingsRepositoryProvider.overrideWithValue(InMemorySettingsRepository()),
        clockProvider.overrideWithValue(testClock),
        if (info != null) appInfoProvider.overrideWithValue(info),
      ],
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(useTestFonts);

  group('parsePolicy', () {
    test('ignora o cabeçalho e separa título, seção, item e parágrafo', () {
      final blocks = parsePolicy('''
---
layout: default
title: x
---

# Título

Primeira linha
continua aqui.

## Seção

- item um
- item dois
''');
      expect(blocks.map((b) => (b.kind, b.text)), [
        (PolicyBlockKind.title, 'Título'),
        (PolicyBlockKind.paragraph, 'Primeira linha continua aqui.'),
        (PolicyBlockKind.heading, 'Seção'),
        (PolicyBlockKind.bullet, 'item um'),
        (PolicyBlockKind.bullet, 'item dois'),
      ]);
    });

    test('o arquivo real da política é lido sem sobras de Markdown', () {
      final text = File('docs/politica-de-privacidade.md').readAsStringSync();
      final blocks = parsePolicy(text);
      expect(blocks.first.kind, PolicyBlockKind.title);
      expect(blocks.where((b) => b.kind == PolicyBlockKind.heading).length, greaterThan(5));
      for (final b in blocks) {
        expect(b.text, isNot(contains('**')));
        expect(b.text, isNot(startsWith('#')));
        expect(b.text, isNot(contains('layout:')));
      }
    });
  });

  group('Sobre', () {
    testWidgets('mostra a versão, o aviso de saúde e os links', (tester) async {
      await _pump(
        tester,
        const SobreScreen(),
        info: const AppInfo(version: '1.2.3', build: '45'),
      );
      expect(find.text('Versão 1.2.3 (45)'), findsOneWidget);
      expect(find.byKey(const ValueKey('about-health-notice')), findsOneWidget);
      expect(find.textContaining('Não é um dispositivo médico'), findsOneWidget);
      expect(find.text('Política de privacidade'), findsOneWidget);
      expect(find.text('Licenças de código aberto'), findsOneWidget);
    });

    testWidgets('sem versão conhecida, não mostra a linha de versão', (tester) async {
      await _pump(tester, const SobreScreen());
      expect(find.byKey(const ValueKey('about-version')), findsNothing);
    });

    testWidgets('Ajustes leva ao Sobre e o botão voltar retorna', (tester) async {
      await _pump(tester, const ConfiguracoesScreen());
      await tester.tap(find.byKey(const ValueKey('open-about')));
      await tester.pumpAndSettle();
      expect(find.text('Um sono melhor, todo dia.'), findsOneWidget);

      await tester.tap(find.byTooltip('Voltar'));
      await tester.pumpAndSettle();
      expect(find.text('Sobre o Eepy Moon'), findsOneWidget);
    });

    testWidgets('abre a política de privacidade (texto do arquivo)', (tester) async {
      await _pump(tester, const SobreScreen());
      await tester.tap(find.byKey(const ValueKey('about-privacy')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('policy-body')), findsOneWidget);
      expect(find.text('Política de privacidade do Eepy Moon'), findsOneWidget);
    });
  });

  testWidgets('PoliticaScreen mostra erro se o texto não carrega', (tester) async {
    await _pump(
      tester,
      PoliticaScreen(loader: () => Future<String>.error('falhou')),
    );
    expect(find.text('Não foi possível abrir o texto.'), findsOneWidget);
  });
}
