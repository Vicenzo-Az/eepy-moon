import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:eepy_moon/presentation/registro/registro_form.dart';
import 'package:eepy_moon/presentation/registro/registro_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';
import '../support/test_app.dart';

final DateTime _day = DateTime.utc(2026, 10, 12);
final DateTime _stamp = DateTime.utc(2026, 10, 1);

/// Noite pronta: deitar 23:40, latência 15, acordar 07:12 => 7h 17min.
SleepFormState _filled({int? quality, Set<String> tags = const {}}) =>
    SleepFormState(
      day: _day,
      bedMinutes: 23 * 60 + 40,
      wakeMinutes: 7 * 60 + 12,
      quality: quality,
      tagIds: tags,
    );

Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Salvar'));
  await tester.tap(find.text('Salvar'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(useTestFonts);

  group('Registro de noite', () {
    testWidgets('abre vazio e salvar sem horários só avisa', (tester) async {
      final repo = await pumpRegistro(tester);

      expect(find.text('Novo registro'), findsOneWidget);
      expect(find.text('--'), findsOneWidget); // sono estimado

      await _tapSave(tester);

      expect(find.text(kFillTimesMessage), findsOneWidget);
      expect(find.byType(RegistroScreen), findsOneWidget);
      expect(await repo.nights(), isEmpty);
    });

    testWidgets('mostra o sono estimado com os horários preenchidos',
        (tester) async {
      await pumpRegistro(tester, initialSleep: _filled());
      expect(find.text('7h 17min'), findsOneWidget);
    });

    testWidgets('salva a noite, fecha a tela e avisa', (tester) async {
      final repo = await pumpRegistro(
        tester,
        initialSleep: _filled(quality: 4),
      );

      await _tapSave(tester);

      expect(find.byType(RegistroScreen), findsNothing);
      expect(find.text('Noite registrada.'), findsOneWidget);

      final saved = await repo.nightOn(_day);
      expect(saved, isNotNull);
      expect(saved!.id, 'novo-id');
      expect(saved.totalSleepMinutes, 437);
      expect(saved.qualityRating, 4);
      expect(saved.bedtime, DateTime.utc(2026, 10, 11, 23, 40));
    });

    testWidgets('erro de regra aparece na tela e nada é gravado',
        (tester) async {
      final repo = await pumpRegistro(
        tester,
        initialSleep: SleepFormState(
          day: _day,
          bedMinutes: 23 * 60,
          wakeMinutes: 23 * 60,
        ),
      );

      await _tapSave(tester);

      expect(find.textContaining('mesmo horário'), findsOneWidget);
      expect(await repo.nights(), isEmpty);
    });

    testWidgets('etiqueta existente entra na noite', (tester) async {
      final repo = await pumpRegistro(
        tester,
        initialSleep: _filled(),
        repo: await _repoWithTag(),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('treino'));
      await tester.tap(find.text('treino'));
      await tester.pumpAndSettle();
      await _tapSave(tester);

      expect((await repo.nightOn(_day))!.tagIds, ['t1']);
    });

    testWidgets('nova etiqueta é criada e já vem marcada', (tester) async {
      final repo = await pumpRegistro(tester, initialSleep: _filled());

      final newBefore = find.byKey(const ValueKey('tag-new-before'));
      await tester.ensureVisible(newBefore);
      await tester.tap(newBefore);
      await tester.pumpAndSettle();
      expect(find.text('Nova etiqueta'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'leitura');
      await tester.pump(); // o botão "Adicionar" só habilita no rebuild
      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();

      final tags = await repo.tags();
      expect(tags.map((t) => t.name), ['leitura']);
      expect(tags.single.kind, TagKind.beforeSleep);

      await _tapSave(tester);
      expect((await repo.nightOn(_day))!.tagIds, [tags.single.id]);
    });

    testWidgets('"+ Nova" do grupo da noite cria na família "durante a noite"',
        (tester) async {
      final repo = await pumpRegistro(tester, initialSleep: _filled());

      final newDuring = find.byKey(const ValueKey('tag-new-during'));
      await tester.ensureVisible(newDuring);
      await tester.tap(newDuring);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'barulho');
      await tester.pump();
      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();

      final tag = (await repo.tags()).single;
      expect(tag.kind, TagKind.duringNight);
    });

    testWidgets('as etiquetas aparecem agrupadas e o lápis abre o gerenciador',
        (tester) async {
      await pumpRegistro(
        tester,
        initialSleep: _filled(),
        repo: await _repoWithTag(),
      );
      await tester.pumpAndSettle();

      expect(find.text('ANTES DE DORMIR'), findsOneWidget);
      expect(find.text('DURANTE A NOITE'), findsOneWidget);

      final pencil = find.byTooltip('Editar etiquetas');
      await tester.ensureVisible(pencil);
      await tester.tap(pencil);
      await tester.pumpAndSettle();
      expect(find.text('Etiquetas'), findsOneWidget); // título do gerenciador
      expect(find.byKey(const ValueKey('tag-edit-t1')), findsOneWidget);
    });
  });

  group('Dia já registrado', () {
    testWidgets('oferece editar o registro existente', (tester) async {
      final repo = await _repoWithNight();
      await pumpRegistro(
        tester,
        repo: repo,
        initialSleep: SleepFormState(
          day: _day,
          bedMinutes: 22 * 60,
          wakeMinutes: 6 * 60,
        ),
      );

      await _tapSave(tester);
      expect(find.text('Dia já registrado'), findsOneWidget);

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      expect(find.text('Editar registro'), findsOneWidget);
      expect(find.text('Soneca'), findsNothing); // abas somem ao editar
      final all = await repo.nights();
      expect(all, hasLength(1));
      expect(all.single.id, 'existente');
    });

    testWidgets('cancelar mantém o formulário', (tester) async {
      final repo = await _repoWithNight();
      await pumpRegistro(
        tester,
        repo: repo,
        initialSleep: SleepFormState(
          day: _day,
          bedMinutes: 22 * 60,
          wakeMinutes: 6 * 60,
        ),
      );

      await _tapSave(tester);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(find.text('Novo registro'), findsOneWidget);
      expect((await repo.nights()).single.id, 'existente');
    });
  });

  group('Edição', () {
    testWidgets('abre a noite existente e salva com o mesmo id',
        (tester) async {
      final entry = night(9, '23:40', '07:12', sol: 15, id: 'a');
      final repo = await pumpRegistro(tester, editing: entry);

      expect(find.text('Editar registro'), findsOneWidget);
      expect(find.text('Soneca'), findsNothing);
      expect(find.text('7h 17min'), findsOneWidget);

      await _tapSave(tester);

      expect(find.text('Registro atualizado.'), findsOneWidget);
      final all = await repo.nights();
      expect(all, hasLength(1));
      expect(all.single.id, 'a');
    });
  });

  group('Registro de soneca', () {
    testWidgets('trocar de aba mostra os campos da soneca', (tester) async {
      await pumpRegistro(tester);
      expect(find.text('Início da soneca'), findsNothing);

      await tester.tap(find.text('Soneca'));
      await tester.pumpAndSettle();

      expect(find.text('Início da soneca'), findsOneWidget);
      expect(find.text('Hora que foi deitar'), findsNothing);
    });

    testWidgets('salva a soneca com a duração calculada', (tester) async {
      final repo = await pumpRegistro(
        tester,
        tab: RegistroTab.soneca,
        initialNap: NapFormState(
          day: _day,
          startMinutes: 14 * 60 + 30,
          endMinutes: 15 * 60,
        ),
      );
      expect(find.text('30min'), findsOneWidget);

      await _tapSave(tester);

      expect(find.text('Soneca registrada.'), findsOneWidget);
      final naps = await repo.naps();
      expect(naps, hasLength(1));
      expect(naps.single.id, 'novo-id');
      expect(naps.single.durationMinutes, 30);
      expect(await repo.nights(), isEmpty); // não vira noite
    });

    testWidgets('soneca sem horários só avisa', (tester) async {
      final repo = await pumpRegistro(tester, tab: RegistroTab.soneca);
      await _tapSave(tester);
      expect(find.text(kFillTimesMessage), findsOneWidget);
      expect(await repo.naps(), isEmpty);
    });
  });
}

Future<InMemorySleepRepository> _repoWithTag() async {
  final repo = InMemorySleepRepository();
  await repo.saveTag(Tag(id: 't1', name: 'treino', updatedAt: _stamp));
  return repo;
}

Future<InMemorySleepRepository> _repoWithNight() async {
  final repo = InMemorySleepRepository();
  await repo.saveNight(night(12, '23:00', '07:00', id: 'existente'));
  return repo;
}
