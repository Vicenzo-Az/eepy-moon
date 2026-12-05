import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/presentation/intro/starry_intro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Widget _app() => ProviderScope(
      overrides: [
        sleepRepositoryProvider.overrideWithValue(InMemorySleepRepository()),
        settingsRepositoryProvider
            .overrideWithValue(InMemorySettingsRepository()),
      ],
      child: const MaterialApp(
        home: IntroGate(child: Text('conteúdo do app')),
      ),
    );

void main() {
  setUpAll(useTestFonts);

  testWidgets('mostra o céu e só depois do tempo mínimo troca pelo app',
      (tester) async {
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('intro')), findsOneWidget);
    expect(find.text('conteúdo do app'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1600)); // passa o mínimo
    await tester.pump(const Duration(milliseconds: 600)); // fade
    expect(find.text('conteúdo do app'), findsOneWidget);
    expect(find.byKey(const ValueKey('intro')), findsNothing);
  });

  testWidgets('com "remover animações" o céu não anima e a troca é imediata',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump();
    expect(find.text('conteúdo do app'), findsOneWidget);
  });
}
