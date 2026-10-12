import 'package:flutter_test/flutter_test.dart';
import 'package:eepy_moon/domain/entities/nap_entry.dart';
import 'package:eepy_moon/domain/entities/sleep_entry.dart';
import 'package:eepy_moon/domain/errors.dart';

import '../support/fixtures.dart';

final Matcher throwsInvalid = throwsA(isA<InvalidEntryException>());

void main() {
  group('SleepEntry: valores derivados', () {
    test('noite que cruza a meia-noite', () {
      final e = night(9, '23:40', '07:12', sol: 15);
      expect(e.sleepOnset, DateTime.utc(2026, 10, 8, 23, 55));
      expect(e.timeInBedMinutes, 452);
      expect(e.totalSleepMinutes, 437);
      expect(e.efficiency, closeTo(437 / 452, 1e-9));
    });

    test('deitar depois da meia-noite fica no mesmo dia de acordar', () {
      final e = night(8, '00:30', '07:05', sol: 40);
      expect(e.bedtime, DateTime.utc(2026, 10, 8, 0, 30));
      expect(e.timeInBedMinutes, 395);
      expect(e.totalSleepMinutes, 355);
    });

    test('logDate é o dia em que acordou, não o dia em que deitou', () {
      expect(night(9, '23:40', '07:12').logDate, DateTime.utc(2026, 10, 9));
      expect(night(8, '00:30', '07:05').logDate, DateTime.utc(2026, 10, 8));
    });

    test('latência zero: dormiu assim que deitou', () {
      final e = night(9, '23:00', '07:00');
      expect(e.totalSleepMinutes, e.timeInBedMinutes);
      expect(e.efficiency, 1.0);
    });
  });

  group('SleepEntry: validações', () {
    test('latência negativa', () {
      expect(() => night(9, '23:00', '07:00', sol: -5), throwsInvalid);
    });

    test('latência igual ao tempo na cama', () {
      expect(() => night(9, '23:00', '23:30', sol: 30), throwsInvalid);
    });

    test('acordar antes de deitar', () {
      expect(
        () => SleepEntry(
          id: 'x',
          bedtime: DateTime.utc(2026, 10, 9, 8),
          solMinutes: 0,
          wakeTime: DateTime.utc(2026, 10, 9, 7),
          updatedAt: DateTime.utc(2026, 10, 9, 9),
        ),
        throwsInvalid,
      );
    });

    test('mais de 24 horas na cama', () {
      expect(
        () => SleepEntry(
          id: 'x',
          bedtime: DateTime.utc(2026, 10, 8, 6),
          solMinutes: 0,
          wakeTime: DateTime.utc(2026, 10, 9, 7),
          updatedAt: DateTime.utc(2026, 10, 9, 9),
        ),
        throwsInvalid,
      );
    });

    test('qualidade fora de 1 a 5', () {
      expect(() => night(9, '23:00', '07:00', quality: 0), throwsInvalid);
      expect(() => night(9, '23:00', '07:00', quality: 6), throwsInvalid);
      expect(night(9, '23:00', '07:00', quality: 1).qualityRating, 1);
      expect(night(9, '23:00', '07:00', quality: 5).qualityRating, 5);
    });
  });

  group('SleepEntry: tags e exclusão lógica', () {
    test('a lista de tags é imutável e independente da original', () {
      final source = ['a'];
      final e = SleepEntry(
        id: 'x',
        bedtime: DateTime.utc(2026, 10, 8, 23),
        solMinutes: 10,
        wakeTime: DateTime.utc(2026, 10, 9, 7),
        updatedAt: DateTime.utc(2026, 10, 9, 8),
        tagIds: source,
      );
      source.add('b');
      expect(e.tagIds, ['a']);
      expect(() => e.tagIds.add('c'), throwsUnsupportedError);
    });

    test('withDeleted troca a marca, atualiza updatedAt e mantém o resto', () {
      final e = night(9, '23:00', '07:00', sol: 10, quality: 4);
      final at = DateTime.utc(2026, 10, 10);

      final deleted = e.withDeleted(true, at);
      expect(deleted.isDeleted, isTrue);
      expect(deleted.updatedAt, at);
      expect(deleted.id, e.id);
      expect(deleted.bedtime, e.bedtime);
      expect(deleted.wakeTime, e.wakeTime);
      expect(deleted.qualityRating, 4);
      expect(e.isDeleted, isFalse);

      final restored = deleted.withDeleted(false, at.add(const Duration(minutes: 1)));
      expect(restored.isDeleted, isFalse);
    });
  });

  group('NapEntry', () {
    test('duração e dia: a soneca pertence ao dia em que começou', () {
      final n = nap(8, '14:30', '15:00');
      expect(n.durationMinutes, 30);
      expect(n.logDate, DateTime.utc(2026, 10, 8));
    });

    test('fim igual ou antes do início', () {
      expect(() => nap(8, '15:00', '15:00'), throwsInvalid);
      expect(() => nap(8, '15:00', '14:00'), throwsInvalid);
    });

    test('mais de 12 horas', () {
      expect(() => nap(8, '01:00', '14:00'), throwsInvalid);
    });

    test('withDeleted', () {
      final n = nap(8, '14:30', '15:00');
      final at = DateTime.utc(2026, 10, 10);
      final deleted = n.withDeleted(true, at);
      expect(deleted.isDeleted, isTrue);
      expect(deleted.updatedAt, at);
      expect(deleted.start, n.start);
      expect(n.isDeleted, isFalse);
    });
  });
}
