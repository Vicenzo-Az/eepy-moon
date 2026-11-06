import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/fake_reminder_scheduler.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/entities/app_settings.dart';
import 'package:eepy_moon/domain/reminders/reminder_scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('syncReminders agenda os ligados e cancela os desligados', () async {
    final f = FakeReminderScheduler();
    await syncReminders(
      AppSettings(
        bedtimeReminderEnabled: true,
        bedtimeReminderMinutes: 22 * 60 + 30,
      ),
      f,
    );
    expect(f.scheduled, {ReminderKind.bedtime: 22 * 60 + 30});
    expect(f.texts[ReminderKind.bedtime]!.title, ReminderTexts.bedtimeTitle);

    await syncReminders(AppSettings(), f);
    expect(f.scheduled, isEmpty);
  });

  test('provider sincroniza na abertura e só repete quando lembretes mudam',
      () async {
    final f = FakeReminderScheduler();
    final repo = InMemorySettingsRepository();
    await repo.save(AppSettings(logReminderEnabled: true));
    final c = ProviderContainer(overrides: [
      settingsRepositoryProvider.overrideWithValue(repo),
      reminderSchedulerProvider.overrideWithValue(f),
    ]);
    addTearDown(c.dispose);

    c.listen(reminderSyncProvider, (_, __) {});
    await c.read(settingsProvider.future);
    await Future<void>.delayed(Duration.zero);
    expect(f.scheduled, {ReminderKind.logNight: 9 * 60});

    final before = f.calls;
    final s = await repo.load();
    await repo.save(s.copyWith(sleepGoalMinutes: 480)); // não é lembrete
    await Future<void>.delayed(Duration.zero);
    expect(f.calls, before);

    await repo.save(s.copyWith(logReminderMinutes: 8 * 60));
    await Future<void>.delayed(Duration.zero);
    expect(f.scheduled, {ReminderKind.logNight: 8 * 60});
  });
}
