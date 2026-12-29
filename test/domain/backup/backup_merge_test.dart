import 'package:eepy_moon/domain/backup/backup_file.dart';
import 'package:eepy_moon/domain/backup/backup_merge.dart';
import 'package:eepy_moon/domain/entities/nap_entry.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/backup_fixtures.dart';
import '../../support/fixtures.dart';

BackupFile _file({
  List<Tag> tags = const [],
  List<SleepEntry> nights = const [],
  List<NapEntry> naps = const [],
}) =>
    BackupFile(
      exportedAt: DateTime.utc(2026, 12, 25),
      appVersion: '1',
      tags: tags,
      nights: nights,
      naps: naps,
    );

ImportPlan _plan(
  BackupFile file, {
  List<Tag> tags = const [],
  List<SleepEntry> nights = const [],
  List<NapEntry> naps = const [],
}) =>
    BackupMerge.plan(
      file: file,
      localTags: tags,
      localNights: nights,
      localNaps: naps,
    );

void main() {
  group('noites', () {
    test('aparelho vazio: tudo é novo', () {
      final plan = _plan(_file(nights: [night(1, '23:00', '07:00'), night(2, '23:00', '07:00')]));
      expect(plan.nights.added, 2);
      expect(plan.nights.changes, 2);
      expect(plan.isEmpty, isFalse);
    });

    test('mesmo registro igual: nada a fazer', () {
      final n = night(1, '23:00', '07:00');
      final plan = _plan(_file(nights: [n]), nights: [n]);
      expect(plan.nights.unchanged, 1);
      expect(plan.isEmpty, isTrue);
    });

    test('mesmo id, arquivo mais novo: atualiza', () {
      final local = night(1, '23:00', '07:00');
      final remote = stamped(night(1, '22:00', '06:00'), newer);
      final plan = _plan(_file(nights: [remote]), nights: [local]);
      expect(plan.nights.updated, 1);
      expect(plan.nightsToSave.single.bedtime, remote.bedtime);
      expect(plan.nightsToDelete, isEmpty);
    });

    test('mesmo id, aparelho mais novo: mantém o do aparelho', () {
      final local = stamped(night(1, '23:00', '07:00'), newer);
      final remote = night(1, '22:00', '06:00');
      final plan = _plan(_file(nights: [remote]), nights: [local]);
      expect(plan.nights.keptLocal, 1);
      expect(plan.nightsToSave, isEmpty);
      expect(plan.isEmpty, isTrue);
    });

    test('mesmo dia com id diferente, arquivo mais novo: substitui', () {
      final local = night(5, '23:00', '07:00', id: 'local');
      final remote = stamped(night(5, '22:00', '06:00', id: 'remoto'), newer);
      final plan = _plan(_file(nights: [remote]), nights: [local]);
      expect(plan.nights.replaced, 1);
      expect(plan.nightsToDelete, ['local']);
      expect(plan.nightsToSave.single.id, 'remoto');
    });

    test('mesmo dia com id diferente, aparelho igual ou mais novo: mantém', () {
      final local = night(5, '23:00', '07:00', id: 'local');
      final remote = night(5, '22:00', '06:00', id: 'remoto'); // mesmo stamp
      final plan = _plan(_file(nights: [remote]), nights: [local]);
      expect(plan.nights.keptLocal, 1);
      expect(plan.nightsToDelete, isEmpty);
      expect(plan.nightsToSave, isEmpty);
    });

    test('o que só existe no aparelho não é tocado', () {
      final onlyLocal = night(9, '23:00', '07:00');
      final plan = _plan(_file(nights: [night(1, '23:00', '07:00')]), nights: [onlyLocal]);
      expect(plan.nightsToDelete, isEmpty);
      expect(plan.nightsToSave.map((n) => n.id), ['n1']);
    });
  });

  group('sonecas', () {
    test('nova, igual, mais nova e mais antiga', () {
      final same = nap(1, '14:00', '14:30');
      final upd = nap(2, '14:00', '14:30');
      final kept = stampedNap(nap(3, '14:00', '14:30'), newer);
      final plan = _plan(
        _file(naps: [
          same,
          stampedNap(upd, newer),
          nap(3, '15:00', '15:30'),
          nap(4, '14:00', '14:30'),
        ]),
        naps: [same, upd, kept],
      );
      expect(plan.naps.unchanged, 1);
      expect(plan.naps.updated, 1);
      expect(plan.naps.keptLocal, 1);
      expect(plan.naps.added, 1);
    });
  });

  group('etiquetas', () {
    test('etiqueta nova entra no fim da família do aparelho', () {
      final local = [tagOf('a', 'café', position: 0), tagOf('b', 'treino', position: 1)];
      final plan = _plan(
        _file(tags: [tagOf('c', 'tela', position: 0)]),
        tags: local,
      );
      expect(plan.tags.added, 1);
      expect(plan.tagsToSave.single.position, 2);
    });

    test('mesmo nome (sem diferenciar maiúsculas) com outro id: funde e remapeia', () {
      final local = [tagOf('local', 'Café')];
      final remote = night(3, '23:00', '07:00', tags: ['remoto', 'sumiu']);
      final plan = _plan(
        _file(tags: [tagOf('remoto', 'café')], nights: [remote]),
        tags: local,
      );
      expect(plan.tagsToSave, isEmpty);
      expect(plan.tags.unchanged, 1);
      // 'sumiu' não existe em lugar nenhum: é descartada.
      expect(plan.nightsToSave.single.tagIds, ['local']);
    });

    test('noite do arquivo mantém etiqueta que só existe no aparelho', () {
      final plan = _plan(
        _file(nights: [night(3, '23:00', '07:00', tags: ['local'])]),
        tags: [tagOf('local', 'café')],
      );
      expect(plan.nightsToSave.single.tagIds, ['local']);
    });

    test('mesmo id, arquivo mais novo: renomeia', () {
      final plan = _plan(
        _file(tags: [tagOf('a', 'cafeína', at: newer)]),
        tags: [tagOf('a', 'café')],
      );
      expect(plan.tags.updated, 1);
      expect(plan.tagsToSave.single.name, 'cafeína');
    });

    test('renomear para um nome que já é de outra etiqueta: mantém o do aparelho', () {
      final plan = _plan(
        _file(tags: [tagOf('a', 'treino', at: newer)]),
        tags: [tagOf('a', 'café'), tagOf('b', 'treino')],
      );
      expect(plan.tags.keptLocal, 1);
      expect(plan.tagsToSave, isEmpty);
    });

    test('duas etiquetas do arquivo com o mesmo nome viram uma só', () {
      final plan = _plan(
        _file(
          tags: [tagOf('x', 'tela'), tagOf('y', 'TELA')],
          nights: [night(3, '23:00', '07:00', tags: ['y'])],
        ),
      );
      expect(plan.tagsToSave.map((t) => t.id), ['x']);
      expect(plan.nightsToSave.single.tagIds, ['x']);
    });
  });

  test('importar duas vezes o mesmo arquivo: a segunda não muda nada', () {
    // Simula "depois da primeira importação" usando o próprio plano.
    final file = _file(
      tags: [tagOf('t', 'café')],
      nights: [night(1, '23:00', '07:00', tags: ['t']), night(2, '23:00', '07:00')],
      naps: [nap(1, '14:00', '14:30')],
    );
    final first = _plan(file);
    final second = _plan(
      file,
      tags: first.tagsToSave,
      nights: first.nightsToSave,
      naps: first.napsToSave,
    );
    expect(second.isEmpty, isTrue);
  });
}
