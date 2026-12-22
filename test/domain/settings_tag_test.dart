import 'package:eepy_moon/domain/entities/app_settings.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:eepy_moon/domain/errors.dart';
import 'package:eepy_moon/domain/wall_clock.dart';
import 'package:flutter_test/flutter_test.dart';

final Matcher _invalid = throwsA(isA<InvalidEntryException>());

void main() {
  group('AppSettings', () {
    test('padrões', () {
      final s = AppSettings();
      expect(s.sleepGoalMinutes, 420);
      expect(s.themePreset, 'midnight');
      expect(s.sriWindowDays, 14);
      expect(s.bedtimeReminderMinutes, 1320);
      expect(s.logReminderMinutes, 540);
    });

    test('meta entre 4h e 12h', () {
      expect(() => AppSettings(sleepGoalMinutes: 239), _invalid);
      expect(() => AppSettings(sleepGoalMinutes: 721), _invalid);
      expect(AppSettings(sleepGoalMinutes: 240).sleepGoalMinutes, 240);
      expect(AppSettings(sleepGoalMinutes: 720).sleepGoalMinutes, 720);
    });

    test('janela do SRI só 14 ou 28', () {
      expect(() => AppSettings(sriWindowDays: 7), _invalid);
      expect(AppSettings(sriWindowDays: 28).sriWindowDays, 28);
    });

    test('horário de lembrete de 0 a 1439', () {
      expect(() => AppSettings(bedtimeReminderMinutes: -1), _invalid);
      expect(() => AppSettings(logReminderMinutes: 1440), _invalid);
    });

    test('copyWith troca só o pedido', () {
      final s = AppSettings().copyWith(themePreset: 'eclipse');
      expect(s.themePreset, 'eclipse');
      expect(s.sleepGoalMinutes, 420);
    });
  });

  group('Tag', () {
    final at = DateTime.utc(2026, 10, 1);

    test('apara espaços', () {
      expect(Tag(id: '1', name: '  café ', updatedAt: at).name, 'café');
    });

    test('nome vazio ou longo demais', () {
      expect(() => Tag(id: '1', name: '   ', updatedAt: at), _invalid);
      expect(() => Tag(id: '1', name: 'x' * 31, updatedAt: at), _invalid);
      expect(Tag(id: '1', name: 'x' * 30, updatedAt: at).name.length, 30);
    });

    test('withDeleted', () {
      final t = Tag(id: '1', name: 'café', updatedAt: at);
      final d = t.withDeleted(true, DateTime.utc(2026, 10, 2));
      expect(d.isDeleted, isTrue);
      expect(d.updatedAt, DateTime.utc(2026, 10, 2));
      expect(t.isDeleted, isFalse);
    });
  });

  group('hora flutuante', () {
    test('toWallClock mantém os componentes e marca como UTC', () {
      final local = DateTime(2026, 10, 9, 23, 40, 5);
      final w = toWallClock(local);
      expect(w.isUtc, isTrue);
      expect([w.year, w.month, w.day, w.hour, w.minute, w.second],
          [2026, 10, 9, 23, 40, 5]);
    });

    test('wallClockNow zera os segundos', () {
      final w = wallClockNow(DateTime(2026, 10, 9, 7, 12, 59, 999));
      expect(w, DateTime.utc(2026, 10, 9, 7, 12));
    });
  });

  group('Tag: família e nome', () {
    final at = DateTime.utc(2026, 1, 1);

    test('a família padrão é "antes de dormir"', () {
      expect(Tag(id: '1', name: 'café', updatedAt: at).kind,
          TagKind.beforeSleep);
    });

    test('edited troca nome e família e mantém o id', () {
      final t = Tag(id: '1', name: 'café', updatedAt: at);
      final e = t.edited(
        name: 'barulho',
        kind: TagKind.duringNight,
        at: at.add(const Duration(hours: 1)),
      );
      expect((e.id, e.name, e.kind), ('1', 'barulho', TagKind.duringNight));
      expect(e.updatedAt, at.add(const Duration(hours: 1)));
    });

    test('fromDb lê o valor gravado; desconhecido cai em "antes"', () {
      expect(TagKind.fromDb('during'), TagKind.duringNight);
      expect(TagKind.fromDb('before'), TagKind.beforeSleep);
      expect(TagKind.fromDb('??'), TagKind.beforeSleep);
    });

    test('tagNameError: vazio, longo e repetido (sem diferenciar maiúsculas)',
        () {
      final cafe = Tag(id: '1', name: 'Café', updatedAt: at);
      expect(tagNameError('   ', [cafe]), isNotNull);
      expect(tagNameError('x' * 31, [cafe]), isNotNull);
      expect(tagNameError('café', [cafe]), contains('Já existe'));
      expect(tagNameError('treino', [cafe]), isNull);
      // Editando a própria etiqueta, o mesmo nome não é conflito.
      expect(tagNameError('café', [cafe], ignoreId: '1'), isNull);
    });
  });
}
