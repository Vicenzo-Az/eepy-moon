import 'dart:async';

import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:eepy_moon/domain/errors.dart';
import 'package:eepy_moon/domain/repositories/sleep_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

/// Cria um repositório novo e vazio e devolve também como descartá-lo.
typedef RepoFactory = Future<(SleepRepository, Future<void> Function())>
    Function();

final DateTime _at = DateTime.utc(2026, 10, 20, 12);
DateTime _day(int d) => DateTime.utc(2026, 10, d);

SleepEntry _withTags(SleepEntry e, List<String> tagIds) => SleepEntry(
      id: e.id,
      bedtime: e.bedtime,
      solMinutes: e.solMinutes,
      wakeTime: e.wakeTime,
      updatedAt: e.updatedAt,
      qualityRating: e.qualityRating,
      notes: e.notes,
      tagIds: tagIds,
    );

/// Suíte única de comportamento, executada contra cada implementação de
/// [SleepRepository] (em memória e Drift).
void sleepRepositoryContract(String name, RepoFactory make) {
  group('SleepRepository: $name', () {
    late SleepRepository repo;

    setUp(() async {
      final (r, dispose) = await make();
      repo = r;
      addTearDown(dispose);
    });

    group('noites', () {
      test('começa vazio', () async {
        expect(await repo.nights(), isEmpty);
        expect(await repo.nightOn(_day(9)), isNull);
      });

      test('grava e lê de volta todos os campos', () async {
        final e = SleepEntry(
          id: 'a',
          bedtime: DateTime.utc(2026, 10, 8, 23, 40),
          solMinutes: 15,
          wakeTime: DateTime.utc(2026, 10, 9, 7, 12),
          updatedAt: DateTime.utc(2026, 10, 9, 8, 30, 15),
          qualityRating: 4,
          notes: 'acordei bem',
        );
        await repo.saveNight(e);

        final got = await repo.nightOn(_day(9));
        expect(got, isNotNull);
        expect(got!.id, 'a');
        expect(got.bedtime, e.bedtime);
        expect(got.wakeTime, e.wakeTime);
        expect(got.solMinutes, 15);
        expect(got.qualityRating, 4);
        expect(got.notes, 'acordei bem');
        expect(got.updatedAt, e.updatedAt);
        expect(got.isDeleted, isFalse);
        expect(got.logDate, _day(9));
        expect(got.totalSleepMinutes, 437);
      });

      test('campos opcionais voltam nulos', () async {
        await repo.saveNight(night(9, '23:00', '07:00'));
        final got = await repo.nightOn(_day(9));
        expect(got!.qualityRating, isNull);
        expect(got.notes, isNull);
        expect(got.tagIds, isEmpty);
      });

      test('a hora de parede não muda com o fuso do aparelho', () async {
        await repo.saveNight(night(9, '23:40', '07:12'));
        final got = (await repo.nightOn(_day(9)))!;
        expect(got.bedtime.isUtc, isTrue);
        expect(got.bedtime.hour, 23);
        expect(got.bedtime.minute, 40);
        expect(got.wakeTime.hour, 7);
      });

      test('lista em ordem crescente de dia e filtra por intervalo inclusivo',
          () async {
        for (final d in [5, 3, 9, 1, 7]) {
          await repo.saveNight(night(d, '23:00', '07:00'));
        }
        final all = await repo.nights();
        expect(all.map((e) => e.logDate.day), [1, 3, 5, 7, 9]);

        final ranged = await repo.nights(from: _day(3), to: _day(7));
        expect(ranged.map((e) => e.logDate.day), [3, 5, 7]);

        expect((await repo.nights(from: _day(8))).map((e) => e.logDate.day), [9]);
        expect((await repo.nights(to: _day(2))).map((e) => e.logDate.day), [1]);
      });

      test('salvar de novo o mesmo id atualiza', () async {
        await repo.saveNight(night(9, '23:00', '07:00', sol: 10, id: 'x'));
        await repo.saveNight(night(9, '23:30', '07:30', sol: 20, id: 'x'));

        final all = await repo.nights();
        expect(all, hasLength(1));
        expect(all.single.solMinutes, 20);
        expect(all.single.bedtime.minute, 30);
      });
    });

    group('uma noite por dia', () {
      test('segunda noite no mesmo dia lança e aponta a existente', () async {
        await repo.saveNight(night(9, '23:00', '07:00', id: 'primeira'));

        await expectLater(
          repo.saveNight(night(9, '22:00', '06:00', id: 'segunda')),
          throwsA(
            isA<DuplicateNightException>()
                .having((e) => e.existingId, 'existingId', 'primeira')
                .having((e) => e.logDate, 'logDate', _day(9)),
          ),
        );
        expect(await repo.nights(), hasLength(1));
        expect((await repo.nightOn(_day(9)))!.id, 'primeira');
      });

      test('editar a própria noite no mesmo dia é permitido', () async {
        await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
        await repo.saveNight(night(9, '22:00', '06:30', id: 'a'));
        expect(await repo.nights(), hasLength(1));
      });

      test('mover a noite para um dia ocupado lança', () async {
        await repo.saveNight(night(8, '23:00', '07:00', id: 'a'));
        await repo.saveNight(night(9, '23:00', '07:00', id: 'b'));
        await expectLater(
          repo.saveNight(night(9, '23:00', '07:00', id: 'a')),
          throwsA(isA<DuplicateNightException>()),
        );
        // O estado anterior se mantém.
        expect((await repo.nightOn(_day(8)))!.id, 'a');
      });

      test('mover a noite para um dia livre funciona e libera o antigo',
          () async {
        await repo.saveNight(night(8, '23:00', '07:00', id: 'a'));
        await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
        expect(await repo.nightOn(_day(8)), isNull);
        expect((await repo.nightOn(_day(9)))!.id, 'a');
      });
    });

    group('exclusão lógica', () {
      test('noite apagada some das consultas', () async {
        await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
        await repo.deleteNight('a', _at);
        expect(await repo.nights(), isEmpty);
        expect(await repo.nightOn(_day(9)), isNull);
      });

      test('apagar id inexistente não faz nada', () async {
        await repo.deleteNight('nao-existe', _at);
        expect(await repo.nights(), isEmpty);
      });

      test('o dia liberado aceita outra noite', () async {
        await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
        await repo.deleteNight('a', _at);
        await repo.saveNight(night(9, '22:00', '06:00', id: 'b'));
        expect((await repo.nightOn(_day(9)))!.id, 'b');
      });

      test('desfazer traz a noite de volta', () async {
        await repo.saveNight(night(9, '23:00', '07:00', id: 'a', quality: 3));
        await repo.deleteNight('a', _at);
        await repo.restoreNight('a', _at.add(const Duration(minutes: 1)));
        final got = await repo.nightOn(_day(9));
        expect(got!.id, 'a');
        expect(got.qualityRating, 3);
        expect(got.isDeleted, isFalse);
      });

      test('desfazer falha se o dia foi ocupado nesse meio tempo', () async {
        await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
        await repo.deleteNight('a', _at);
        await repo.saveNight(night(9, '22:00', '06:00', id: 'b'));

        await expectLater(
          repo.restoreNight('a', _at),
          throwsA(
            isA<DuplicateNightException>()
                .having((e) => e.existingId, 'existingId', 'b'),
          ),
        );
        expect((await repo.nightOn(_day(9)))!.id, 'b');
      });

      test('desfazer id inexistente lança', () async {
        await expectLater(
          repo.restoreNight('nao-existe', _at),
          throwsA(isA<EntryNotFoundException>()),
        );
      });

      test('salvar uma noite já marcada como apagada não conflita', () async {
        await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
        await repo.saveNight(night(9, '22:00', '06:00', id: 'b', isDeleted: true));
        expect((await repo.nightOn(_day(9)))!.id, 'a');
      });
    });

    group('sonecas', () {
      test('várias no mesmo dia, em ordem de início', () async {
        await repo.saveNap(nap(8, '17:00', '17:20', id: 'b'));
        await repo.saveNap(nap(8, '14:00', '14:30', id: 'a'));
        final got = await repo.naps();
        expect(got.map((n) => n.id), ['a', 'b']);
        expect(got.first.durationMinutes, 30);
      });

      test('filtra pelo dia em que a soneca começou', () async {
        await repo.saveNap(nap(7, '14:00', '14:30', id: 'a'));
        await repo.saveNap(nap(8, '14:00', '14:30', id: 'b'));
        await repo.saveNap(nap(9, '14:00', '14:30', id: 'c'));
        final got = await repo.naps(from: _day(8), to: _day(8));
        expect(got.map((n) => n.id), ['b']);
      });

      test('apagar e desfazer', () async {
        await repo.saveNap(nap(8, '14:00', '14:30', id: 'a'));
        await repo.deleteNap('a', _at);
        expect(await repo.naps(), isEmpty);
        await repo.restoreNap('a', _at);
        expect(await repo.naps(), hasLength(1));
      });

      test('apagar inexistente não faz nada; desfazer inexistente lança',
          () async {
        await repo.deleteNap('x', _at);
        await expectLater(
          repo.restoreNap('x', _at),
          throwsA(isA<EntryNotFoundException>()),
        );
      });
    });

    group('etiquetas', () {
      Tag tag(String id, String name) =>
          Tag(id: id, name: name, updatedAt: _at);

      test('lista ordenada por posição (empate por nome) e sem as apagadas', () async {
        await repo.saveTag(tag('2', 'treino'));
        await repo.saveTag(tag('1', 'café'));
        await repo.saveTag(tag('3', 'estresse'));
        await repo.deleteTag('3', _at);

        expect((await repo.tags()).map((t) => t.name), ['café', 'treino']);
      });

      test('reorderTags grava a ordem e a lista a respeita', () async {
        await repo.saveTag(tag('1', 'café'));
        await repo.saveTag(tag('2', 'treino'));
        await repo.saveTag(tag('3', 'estresse'));

        await repo.reorderTags(['3', '1', '2', 'inexistente'], _at);

        expect((await repo.tags()).map((t) => t.id), ['3', '1', '2']);
        expect((await repo.tags()).map((t) => t.position), [0, 1, 2]);
      });

      test('a posição sobrevive a regravar a etiqueta', () async {
        await repo.saveTag(Tag(id: '1', name: 'café', position: 7, updatedAt: _at));
        expect((await repo.tags()).single.position, 7);
      });

      test('noite guarda e devolve suas etiquetas', () async {
        await repo.saveTag(tag('1', 'café'));
        await repo.saveTag(tag('2', 'treino'));
        await repo.saveNight(_withTags(night(9, '23:00', '07:00'), ['1', '2']));

        final got = await repo.nightOn(_day(9));
        expect(got!.tagIds, unorderedEquals(['1', '2']));
      });

      test('regravar a noite troca o conjunto de etiquetas', () async {
        await repo.saveTag(tag('1', 'café'));
        await repo.saveTag(tag('2', 'treino'));
        await repo.saveNight(_withTags(night(9, '23:00', '07:00'), ['1', '2']));
        await repo.saveNight(_withTags(night(9, '23:00', '07:00'), ['2']));

        expect((await repo.nightOn(_day(9)))!.tagIds, ['2']);
      });

      test('etiqueta apagada deixa de aparecer nas noites', () async {
        await repo.saveTag(tag('1', 'café'));
        await repo.saveTag(tag('2', 'treino'));
        await repo.saveNight(_withTags(night(9, '23:00', '07:00'), ['1', '2']));
        await repo.deleteTag('1', _at);

        expect((await repo.nightOn(_day(9)))!.tagIds, ['2']);
      });

      test('a família da etiqueta é gravada e devolvida', () async {
        await repo.saveTag(tag('1', 'café'));
        await repo.saveTag(Tag(
          id: '2',
          name: 'barulho',
          kind: TagKind.duringNight,
          updatedAt: _at,
        ));
        final byName = {for (final t in await repo.tags()) t.name: t.kind};
        expect(byName, {
          'café': TagKind.beforeSleep,
          'barulho': TagKind.duringNight,
        });
      });

      test('renomear e trocar de família mantém as noites marcadas', () async {
        final t = tag('1', 'café');
        await repo.saveTag(t);
        await repo.saveNight(_withTags(night(9, '23:00', '07:00'), ['1']));

        await repo.saveTag(t.edited(
          name: 'cafeína',
          kind: TagKind.duringNight,
          at: _at.add(const Duration(minutes: 1)),
        ));

        final got = (await repo.tags()).single;
        expect((got.name, got.kind), ('cafeína', TagKind.duringNight));
        expect((await repo.nightOn(_day(9)))!.tagIds, ['1']);
      });

      test('id de etiqueta que não existe é ignorado na leitura', () async {
        await repo.saveNight(_withTags(night(9, '23:00', '07:00'), ['fantasma']));
        expect((await repo.nightOn(_day(9)))!.tagIds, isEmpty);
      });
    });

    group('streams', () {
      test('watchNights emite o estado atual e cada mudança', () async {
        final it = StreamIterator(repo.watchNights());
        addTearDown(it.cancel);

        expect(await it.moveNext(), isTrue);
        expect(it.current, isEmpty);

        await repo.saveNight(night(9, '23:00', '07:00', id: 'a'));
        expect(await it.moveNext(), isTrue);
        expect(it.current.map((e) => e.id), ['a']);

        await repo.deleteNight('a', _at);
        expect(await it.moveNext(), isTrue);
        expect(it.current, isEmpty);
      });

      test('watchNaps emite o estado atual e cada mudança', () async {
        final it = StreamIterator(repo.watchNaps());
        addTearDown(it.cancel);

        expect(await it.moveNext(), isTrue);
        expect(it.current, isEmpty);

        await repo.saveNap(nap(8, '14:00', '14:30', id: 'a'));
        expect(await it.moveNext(), isTrue);
        expect(it.current.map((n) => n.id), ['a']);
      });

      test('watchTags emite o estado atual e cada mudança', () async {
        final it = StreamIterator(repo.watchTags());
        addTearDown(it.cancel);

        expect(await it.moveNext(), isTrue);
        expect(it.current, isEmpty);

        await repo.saveTag(Tag(id: '1', name: 'café', updatedAt: _at));
        expect(await it.moveNext(), isTrue);
        expect(it.current.map((t) => t.name), ['café']);
      });
    });
  });
}
