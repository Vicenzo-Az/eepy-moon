import 'dart:async';

import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:eepy_moon/presentation/configuracoes/configuracoes_screen.dart';
import 'package:eepy_moon/presentation/etiquetas/tag_actions.dart';
import 'package:eepy_moon/presentation/etiquetas/tag_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';
import '../support/test_app.dart';

final _stamp = DateTime.utc(2026, 1, 1);

Tag _tag(
  String id,
  String name, [
  TagKind kind = TagKind.beforeSleep,
  int position = 0,
]) =>
    Tag(id: id, name: name, kind: kind, position: position, updatedAt: _stamp);

/// Abre o gerenciador a partir de Ajustes (o caminho que existe no app).
Future<InMemorySleepRepository> pumpManager(
  WidgetTester tester, {
  List<Tag> extra = const [],
  InMemorySleepRepository? repo,
}) async {
  tester.view.physicalSize = const Size(1080, 6000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  repo ??= InMemorySleepRepository();
  await repo.saveTag(_tag('cafe', 'café', TagKind.beforeSleep, 0));
  await repo.saveTag(_tag('treino', 'treino', TagKind.beforeSleep, 1));
  await repo.saveTag(_tag('barulho', 'barulho', TagKind.duringNight));
  for (final t in extra) {
    await repo.saveTag(t);
  }
  await repo.saveNight(night(10, '23:00', '07:00', id: 'n1'));
  await repo.saveNight(night(11, '23:00', '07:00', id: 'n2', tags: ['cafe']));
  var n = 0;
  await tester.pumpWidget(testApp(
    overrides: [
      sleepRepositoryProvider.overrideWithValue(repo),
      settingsRepositoryProvider.overrideWithValue(InMemorySettingsRepository()),
      clockProvider.overrideWithValue(testClock),
      idGeneratorProvider.overrideWithValue(() => 'novo-${n++}'),
    ],
    home: const ConfiguracoesScreen(),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Gerenciar etiquetas'));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(useTestFonts);

  testWidgets('Ajustes abre o gerenciador, com grupos e contagem de uso',
      (tester) async {
    await pumpManager(tester);

    expect(find.text('Etiquetas'), findsWidgets);
    expect(find.text('ANTES DE DORMIR'), findsOneWidget);
    expect(find.text('DURANTE A NOITE'), findsOneWidget);
    expect(find.text('Em 1 noite'), findsOneWidget); // café
    expect(find.text('Sem uso ainda'), findsNWidgets(2)); // treino, barulho
  });

  testWidgets('renomear e trocar de família', (tester) async {
    final repo = await pumpManager(tester);

    await tester.tap(find.byKey(const ValueKey('tag-edit-treino')));
    await tester.pumpAndSettle();
    expect(find.text('Editar etiqueta'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'academia');
    await tester.tap(find.text('Durante a noite').last);
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    final t = (await repo.tags()).firstWhere((t) => t.id == 'treino');
    expect((t.name, t.kind), ('academia', TagKind.duringNight));
  });

  testWidgets('nome repetido é recusado, sem diferenciar maiúsculas',
      (tester) async {
    final repo = await pumpManager(tester);

    await tester.tap(find.text('Nova etiqueta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'CAFÉ');
    await tester.pump();
    expect(find.textContaining('Já existe'), findsOneWidget);

    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    expect((await repo.tags()).length, 3); // nada foi criado
  });

  testWidgets('apagar pede confirmação e informa em quantas noites aparece',
      (tester) async {
    final repo = await pumpManager(tester);

    await tester.tap(find.byKey(const ValueKey('tag-delete-cafe')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 noite'), findsWidgets);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect((await repo.tags()).length, 3);

    await tester.tap(find.byKey(const ValueKey('tag-delete-cafe')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    expect((await repo.tags()).map((t) => t.id), isNot(contains('cafe')));
    // a noite deixa de listar a etiqueta
    expect((await repo.nightOn(DateTime.utc(2026, 10, 11)))!.tagIds, isEmpty);
  });

  test('TagPicker.ordered: pela posição, empate por nome', () {
    final tags = [
      _tag('a', 'água', TagKind.beforeSleep, 2),
      _tag('b', 'café', TagKind.beforeSleep, 0),
      _tag('c', 'treino', TagKind.beforeSleep, 0),
    ];
    expect(TagPicker.ordered(tags).map((t) => t.name), ['café', 'treino', 'água']);
  });

  test('reorderedIds segue a convenção do onReorderItem', () {
    final tags = [for (final n in ['a', 'b', 'c', 'd']) _tag(n, n)];
    expect(reorderedIds(tags, 0, 2), ['b', 'c', 'a', 'd']);
    expect(reorderedIds(tags, 0, 3), ['b', 'c', 'd', 'a']); // a vai ao fim
    expect(reorderedIds(tags, 3, 0), ['d', 'a', 'b', 'c']);
  });

  test('nextTagPosition coloca no fim da família', () {
    final tags = [
      _tag('a', 'a', TagKind.beforeSleep, 4),
      _tag('b', 'b', TagKind.duringNight, 1),
    ];
    expect(nextTagPosition(tags, TagKind.beforeSleep), 5);
    expect(nextTagPosition(tags, TagKind.duringNight), 2);
    expect(nextTagPosition(const [], TagKind.beforeSleep), 0);
  });

  testWidgets('a lista já mostra a nova ordem enquanto a gravação não chega',
      (tester) async {
    final gate = Completer<void>();
    final repo = _SlowReorderRepository(gate.future);
    await pumpManager(
      tester,
      repo: repo,
      extra: [_tag('leitura', 'leitura', TagKind.beforeSleep, 2)],
    );

    final handle = find.byKey(const ValueKey('tag-drag-leitura'));
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, -150));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -150));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    // Banco ainda não respondeu, mas a tela não pode voltar à ordem antiga.
    double top(String id) =>
        tester.getTopLeft(find.byKey(ValueKey('tag-row-$id'))).dy;
    expect(top('leitura'), lessThan(top('cafe')));

    gate.complete();
    await tester.pumpAndSettle();
    expect(top('leitura'), lessThan(top('cafe')));
  });

  testWidgets('arrastar pela alça reordena e grava a posição', (tester) async {
    final repo = await pumpManager(tester, extra: [
      _tag('leitura', 'leitura', TagKind.beforeSleep, 2),
    ]);
    // ordem inicial na família: café(0), treino(1), leitura(2)
    expect(
      (await repo.tags()).where((t) => t.kind == TagKind.beforeSleep).map((t) => t.id),
      ['cafe', 'treino', 'leitura'],
    );

    final handle = find.byKey(const ValueKey('tag-drag-leitura'));
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, -150));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -150));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    final order = (await repo.tags())
        .where((t) => t.kind == TagKind.beforeSleep)
        .map((t) => t.id)
        .toList();
    expect(order.first, 'leitura');
    expect(order.toSet(), {'cafe', 'treino', 'leitura'});
  });

  group('TagPicker recolhido', () {
    final tags = [for (var i = 0; i < 8; i++) _tag('t$i', 'tag$i')];

    test('collapsed: limite mais as marcadas que ficaram de fora', () {
      final ordered = TagPicker.ordered(tags);
      expect(TagPicker.collapsed(ordered, {}).length, TagPicker.visibleLimit);
      final withSel = TagPicker.collapsed(ordered, {'t7'});
      expect(withSel.length, TagPicker.visibleLimit + 1);
      expect(withSel.last.id, 't7');
      expect(TagPicker.collapsed(ordered.take(4).toList(), {}).length, 4);
    });

    testWidgets('"Mais N" expande e "Ver menos" recolhe', (tester) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(
        overrides: const [],
        home: Scaffold(
          body: SingleChildScrollView(
            child: TagPicker(
              tags: tags,
              selected: const {},
              onToggle: (_) {},
              onCreate: (_) {},
              onManage: () {},
            ),
          ),
        ),
      ));
      expect(find.text('tag5'), findsOneWidget);
      expect(find.text('tag6'), findsNothing);
      expect(find.text('Mais 2'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tag-more-before')));
      await tester.pumpAndSettle();
      expect(find.text('tag7'), findsOneWidget);
      expect(find.text('Ver menos'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tag-more-before')));
      await tester.pumpAndSettle();
      expect(find.text('tag7'), findsNothing);
    });
  });
}

/// Repositório cuja gravação da ordem só termina quando o teste libera.
class _SlowReorderRepository extends InMemorySleepRepository {
  _SlowReorderRepository(this._gate);

  final Future<void> _gate;

  @override
  Future<void> reorderTags(List<String> orderedIds, DateTime at) async {
    await _gate;
    return super.reorderTags(orderedIds, at);
  }
}
