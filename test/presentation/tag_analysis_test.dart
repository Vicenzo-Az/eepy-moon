import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:eepy_moon/presentation/home/home_screen.dart';
import 'package:eepy_moon/presentation/mensal/mensal_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';
import '../support/test_app.dart';

final _stamp = DateTime.utc(2026, 1, 1);

Tag _tag(String id, String name, [TagKind kind = TagKind.beforeSleep]) =>
    Tag(id: id, name: name, kind: kind, updatedAt: _stamp);

/// [withDays] noites de 6h com a etiqueta; [withoutDays] de 8h sem ela.
List<SleepEntry> _nights(
  Iterable<int> withDays,
  Iterable<int> withoutDays, {
  String tag = 'cafe',
}) =>
    [
      for (final d in withDays) night(d, '00:00', '06:00', tags: [tag]),
      for (final d in withoutDays) night(d, '23:00', '07:00'),
    ];

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required List<Tag> tags,
  required List<SleepEntry> nights,
}) async {
  tester.view.physicalSize = const Size(1080, 12000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final repo = InMemorySleepRepository();
  for (final t in tags) {
    await repo.saveTag(t);
  }
  for (final n in nights) {
    await repo.saveNight(n);
  }
  await tester.pumpWidget(testApp(
    overrides: [
      sleepRepositoryProvider.overrideWithValue(repo),
      settingsRepositoryProvider.overrideWithValue(InMemorySettingsRepository()),
      clockProvider.overrideWithValue(testClock),
    ],
    home: home,
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(useTestFonts);

  group('Análises: etiquetas e sono', () {
    testWidgets('sem etiquetas usadas: orienta a marcar', (tester) async {
      await _pump(
        tester,
        const MensalScreen(),
        tags: [_tag('cafe', 'café')],
        nights: _nights(const [], [1, 2, 3]),
      );
      expect(find.text('ETIQUETAS E SONO'), findsOneWidget);
      expect(find.textContaining('Marque etiquetas'), findsOneWidget);
    });

    testWidgets('com dados suficientes: mostra com, sem e diferença',
        (tester) async {
      await _pump(
        tester,
        const MensalScreen(),
        tags: [_tag('cafe', 'café')],
        nights: _nights([1, 2, 3, 4, 5, 6], [7, 8, 9, 10, 11, 12]),
      );
      final block = find.byKey(const ValueKey('tag-effect-cafe'));
      expect(block, findsOneWidget);
      expect(
        find.descendant(of: block, matching: find.text('6 com · 6 sem')),
        findsOneWidget,
      );
      expect(find.descendant(of: block, matching: find.text('6h00')), findsOneWidget);
      expect(find.descendant(of: block, matching: find.text('8h00')), findsOneWidget);
      expect(find.descendant(of: block, matching: find.text('−2h 00min')), findsOneWidget);
    });

    testWidgets('poucas noites: aparece em "ainda sem noites suficientes"',
        (tester) async {
      await _pump(
        tester,
        const MensalScreen(),
        tags: [_tag('cafe', 'café')],
        nights: _nights([1, 2], [3, 4, 5, 6, 7, 8]),
      );
      expect(find.byKey(const ValueKey('tag-effect-cafe')), findsNothing);
      expect(find.text('Ainda sem noites suficientes'), findsOneWidget);
      expect(find.text('café: 2 com, 6 sem'), findsOneWidget);
    });

    testWidgets('etiqueta de "durante a noite" avisa que é efeito',
        (tester) async {
      await _pump(
        tester,
        const MensalScreen(),
        tags: [_tag('barulho', 'barulho', TagKind.duringNight)],
        nights: _nights(
          [1, 2, 3, 4, 5, 6],
          [7, 8, 9, 10, 11, 12],
          tag: 'barulho',
        ),
      );
      expect(find.textContaining('costuma ser efeito'), findsOneWidget);
    });
  });

  group('Home: destaque discreto', () {
    testWidgets('padrão forte aparece e abre as Análises', (tester) async {
      await _pump(
        tester,
        const HomeScreen(),
        tags: [_tag('cafe', 'café')],
        nights: _nights(
          [1, 2, 3, 4, 5, 6, 7],
          [8, 9, 10, 11, 12, 13, 14],
        ),
      );
      expect(find.byKey(const ValueKey('tag-insight')), findsOneWidget);
      expect(find.text('Noites com café'), findsOneWidget);
      expect(
        find.text('Você dormiu 2h 00min a menos em média.'),
        findsOneWidget,
      );
      expect(find.textContaining('não prova de causa'), findsOneWidget);
    });

    testWidgets('poucos dados: não aparece', (tester) async {
      await _pump(
        tester,
        const HomeScreen(),
        tags: [_tag('cafe', 'café')],
        nights: _nights([1, 2, 3], [4, 5, 6, 7, 8, 9, 10]),
      );
      expect(find.byKey(const ValueKey('tag-insight')), findsNothing);
    });
  });
}
