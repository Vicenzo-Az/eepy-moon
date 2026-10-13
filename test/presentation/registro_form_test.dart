import 'package:eepy_moon/domain/errors.dart';
import 'package:eepy_moon/presentation/registro/registro_form.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

final DateTime _day = DateTime.utc(2026, 10, 12);
final DateTime _stamp = DateTime.utc(2026, 10, 12, 12);
int _m(int h, int m) => h * 60 + m;

SleepFormState _sleep({int? bed, int? wake, int sol = 15}) => SleepFormState(
      day: _day,
      bedMinutes: bed,
      wakeMinutes: wake,
      solMinutes: sol,
    );

void main() {
  group('SleepFormState: datas inferidas', () {
    test('deitar à noite: dorme na véspera', () {
      final s = _sleep(bed: _m(23, 40), wake: _m(7, 12));
      expect(s.bedtime, DateTime.utc(2026, 10, 11, 23, 40));
      expect(s.wakeTime, DateTime.utc(2026, 10, 12, 7, 12));
      expect(s.timeInBedMinutes, 452);
      expect(s.estimatedSleepMinutes, 437);
    });

    test('deitar depois da meia-noite: mesmo dia', () {
      final s = _sleep(bed: _m(0, 30), wake: _m(7, 5), sol: 40);
      expect(s.bedtime, DateTime.utc(2026, 10, 12, 0, 30));
      expect(s.timeInBedMinutes, 395);
      expect(s.estimatedSleepMinutes, 355);
    });

    test('sem horários, nada é calculado', () {
      final s = _sleep();
      expect(s.bedtime, isNull);
      expect(s.wakeTime, isNull);
      expect(s.estimatedSleepMinutes, isNull);
      expect(s.validate(), kFillTimesMessage);
    });

    test('só um dos horários também é incompleto', () {
      expect(_sleep(bed: _m(23, 0)).validate(), kFillTimesMessage);
      expect(_sleep(wake: _m(7, 0)).validate(), kFillTimesMessage);
    });
  });

  group('SleepFormState: validação', () {
    test('deitar e acordar no mesmo horário', () {
      final s = _sleep(bed: _m(7, 0), wake: _m(7, 0));
      expect(s.validate(), contains('mesmo horário'));
      expect(s.estimatedSleepMinutes, isNull);
    });

    test('latência igual ou maior que o tempo na cama', () {
      final s = _sleep(bed: _m(23, 0), wake: _m(23, 30), sol: 30);
      expect(s.validate(), contains('menor que o tempo na cama'));
    });

    test('mais de 16h na cama pede para conferir', () {
      // deitar 07:00, acordar 06:00 => 23h (provável troca de horário)
      final s = _sleep(bed: _m(7, 0), wake: _m(6, 0));
      expect(s.validate(), contains('16 horas'));
    });

    test('exatamente 16h na cama é aceito', () {
      final s = _sleep(bed: _m(14, 0), wake: _m(6, 0), sol: 0);
      expect(s.timeInBedMinutes, 960);
      expect(s.validate(), isNull);
    });

    test('latência de 3h cabe numa noite longa', () {
      final s = _sleep(bed: _m(21, 0), wake: _m(7, 0), sol: 180);
      expect(s.validate(), isNull);
      expect(s.estimatedSleepMinutes, 420);
    });
  });

  group('SleepFormState: virar noite', () {
    test('toEntry preenche tudo e ordena as etiquetas', () {
      final s = SleepFormState(
        day: _day,
        bedMinutes: _m(23, 40),
        wakeMinutes: _m(7, 12),
        solMinutes: 15,
        quality: 4,
        tagIds: {'b', 'a'},
        notes: 'ok',
      );
      final e = s.toEntry(id: 'x', updatedAt: _stamp);
      expect(e.id, 'x');
      expect(e.bedtime, DateTime.utc(2026, 10, 11, 23, 40));
      expect(e.wakeTime, DateTime.utc(2026, 10, 12, 7, 12));
      expect(e.totalSleepMinutes, 437);
      expect(e.qualityRating, 4);
      expect(e.tagIds, ['a', 'b']);
      expect(e.notes, 'ok');
      expect(e.updatedAt, _stamp);
      expect(e.logDate, _day);
    });

    test('formulário inválido lança InvalidEntryException', () {
      expect(
        () => _sleep().toEntry(id: 'x', updatedAt: _stamp),
        throwsA(isA<InvalidEntryException>()),
      );
    });

    test('fromEntry e toEntry fecham o ciclo', () {
      final original = night(9, '23:40', '07:12', sol: 15, quality: 4);
      final back = SleepFormState.fromEntry(original)
          .toEntry(id: original.id, updatedAt: _stamp);
      expect(back.bedtime, original.bedtime);
      expect(back.wakeTime, original.wakeTime);
      expect(back.solMinutes, original.solMinutes);
      expect(back.qualityRating, 4);
      expect(back.logDate, original.logDate);
    });

    test('qualidade pode ser limpa', () {
      final s = _sleep(bed: _m(23, 0), wake: _m(7, 0)).copyWith(quality: 3);
      expect(s.quality, 3);
      expect(s.copyWith(clearQuality: true).quality, isNull);
      expect(s.copyWith(solMinutes: 20).quality, 3);
    });

    test('withTag liga e desliga', () {
      final s = _sleep();
      final on = s.withTag('a', selected: true);
      expect(on.tagIds, {'a'});
      expect(on.withTag('a', selected: false).tagIds, isEmpty);
      expect(s.tagIds, isEmpty);
    });
  });

  group('NapFormState', () {
    NapFormState nap(int? s, int? e) =>
        NapFormState(day: _day, startMinutes: s, endMinutes: e);

    test('soneca no mesmo dia', () {
      final n = nap(_m(14, 30), _m(15, 0));
      expect(n.start, DateTime.utc(2026, 10, 12, 14, 30));
      expect(n.end, DateTime.utc(2026, 10, 12, 15, 0));
      expect(n.durationMinutes, 30);
      expect(n.validDurationMinutes, 30);
    });

    test('fim antes do início atravessa a meia-noite', () {
      final n = nap(_m(23, 30), _m(0, 10));
      expect(n.end, DateTime.utc(2026, 10, 13, 0, 10));
      expect(n.durationMinutes, 40);
    });

    test('sem horários', () {
      expect(nap(null, null).validate(), kFillTimesMessage);
      expect(nap(_m(14, 0), null).validate(), kFillTimesMessage);
      expect(nap(null, null).validDurationMinutes, isNull);
    });

    test('início igual ao fim', () {
      expect(nap(_m(14, 0), _m(14, 0)).validate(), contains('mesmo horário'));
    });

    test('mais de 12 horas', () {
      expect(nap(_m(6, 0), _m(5, 0)).validate(), contains('12 horas'));
      expect(nap(_m(6, 0), _m(18, 0)).validate(), isNull);
    });

    test('toNap monta a soneca no dia em que começou', () {
      final n = nap(_m(14, 30), _m(15, 0)).toNap(id: 'p', updatedAt: _stamp);
      expect(n.durationMinutes, 30);
      expect(n.logDate, _day);
      expect(
        () => nap(null, null).toNap(id: 'p', updatedAt: _stamp),
        throwsA(isA<InvalidEntryException>()),
      );
    });
  });
}
