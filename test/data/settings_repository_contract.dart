import 'dart:async';

import 'package:eepy_moon/domain/entities/app_settings.dart';
import 'package:eepy_moon/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

typedef SettingsFactory = Future<(SettingsRepository, Future<void> Function())>
    Function();

void settingsRepositoryContract(String name, SettingsFactory make) {
  group('SettingsRepository: $name', () {
    late SettingsRepository repo;

    setUp(() async {
      final (r, dispose) = await make();
      repo = r;
      addTearDown(dispose);
    });

    test('sem nada salvo, devolve os padrões', () async {
      final s = await repo.load();
      expect(s.sleepGoalMinutes, 420);
      expect(s.themePreset, 'midnight');
      expect(s.sriWindowDays, 14);
      expect(s.bedtimeReminderEnabled, isFalse);
      expect(s.logReminderEnabled, isFalse);
    });

    test('grava e lê de volta', () async {
      await repo.save(
        AppSettings(
          sleepGoalMinutes: 450,
          themePreset: 'amethyst',
          sriWindowDays: 28,
          bedtimeReminderEnabled: true,
          bedtimeReminderMinutes: 22 * 60 + 30,
          logReminderEnabled: true,
          logReminderMinutes: 8 * 60 + 15,
          updatedAt: DateTime.utc(2026, 10, 12, 9),
        ),
      );
      final s = await repo.load();
      expect(s.sleepGoalMinutes, 450);
      expect(s.themePreset, 'amethyst');
      expect(s.sriWindowDays, 28);
      expect(s.bedtimeReminderEnabled, isTrue);
      expect(s.bedtimeReminderMinutes, 1350);
      expect(s.logReminderEnabled, isTrue);
      expect(s.logReminderMinutes, 495);
      expect(s.updatedAt, DateTime.utc(2026, 10, 12, 9));
    });

    test('data do último backup: nula por padrão e guardada quando existe',
        () async {
      expect((await repo.load()).lastBackupAt, isNull);

      await repo.save(AppSettings(lastBackupAt: DateTime.utc(2026, 12, 20, 14, 30)));
      expect((await repo.load()).lastBackupAt, DateTime.utc(2026, 12, 20, 14, 30));
    });

    test('salvar de novo substitui (continua uma só configuração)', () async {
      await repo.save(AppSettings(sleepGoalMinutes: 400));
      await repo.save(AppSettings(sleepGoalMinutes: 480));
      expect((await repo.load()).sleepGoalMinutes, 480);
    });

    test('watch emite o estado atual e cada mudança', () async {
      final it = StreamIterator(repo.watch());
      addTearDown(it.cancel);

      expect(await it.moveNext(), isTrue);
      expect(it.current.sleepGoalMinutes, 420);

      await repo.save(AppSettings(sleepGoalMinutes: 480));
      expect(await it.moveNext(), isTrue);
      expect(it.current.sleepGoalMinutes, 480);
    });
  });
}
