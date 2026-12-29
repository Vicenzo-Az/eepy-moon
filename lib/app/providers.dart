import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/clock.dart';
import 'app_info.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/nap_entry.dart';
import '../domain/entities/sleep_entry.dart';
import '../data/memory/fake_reminder_scheduler.dart';
import '../domain/entities/tag.dart';
import '../domain/reminders/reminder_scheduler.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/backup/backup_file_gateway.dart';
import '../domain/backup/backup_service.dart';
import '../domain/repositories/sleep_repository.dart';
import '../domain/services/tag_insights.dart';

/// Repositórios: o `main` (ou o teste) sobrescreve no ProviderScope.
final sleepRepositoryProvider = Provider<SleepRepository>(
  (ref) => throw UnimplementedError(
    'Sobrescreva sleepRepositoryProvider no ProviderScope.',
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError(
    'Sobrescreva settingsRepositoryProvider no ProviderScope.',
  ),
);

final clockProvider = Provider<AppClock>((ref) => const SystemClock());

/// Gerador de ids (UUID v4). Trocável nos testes.
final idGeneratorProvider = Provider<String Function()>((ref) {
  const uuid = Uuid();
  return () => uuid.v4();
});

final tagsProvider = StreamProvider<List<Tag>>(
  (ref) => ref.watch(sleepRepositoryProvider).watchTags(),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Todas as noites ativas (a Home e o Histórico filtram o que precisam).
final nightsProvider = StreamProvider<List<SleepEntry>>(
  (ref) => ref.watch(sleepRepositoryProvider).watchNights(),
);

/// Em quantas noites ativas cada etiqueta foi usada (id → contagem).
final tagUsageProvider = Provider<Map<String, int>>((ref) {
  final nights = ref.watch(nightsProvider).valueOrNull ?? const [];
  final usage = <String, int>{};
  for (final n in nights) {
    for (final id in n.tagIds) {
      usage[id] = (usage[id] ?? 0) + 1;
    }
  }
  return usage;
});

/// Compartilhar/escolher o arquivo de backup: o `main` instala a real.
final backupGatewayProvider = Provider<BackupFileGateway>(
  (ref) => throw UnimplementedError(
    'Sobrescreva backupGatewayProvider no ProviderScope.',
  ),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    ref.watch(sleepRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
  ),
);

/// Versão do app (o `main` informa a real).
final appInfoProvider = Provider<AppInfo>((ref) => const AppInfo.unknown());

/// Noites com × sem cada etiqueta (ver [TagInsights]).
final tagEffectsProvider = Provider<List<TagEffect>>((ref) {
  final tags = ref.watch(tagsProvider).valueOrNull ?? const <Tag>[];
  final nights = ref.watch(nightsProvider).valueOrNull ?? const <SleepEntry>[];
  return TagInsights.compute(tags, nights);
});

final napsProvider = StreamProvider<List<NapEntry>>(
  (ref) => ref.watch(sleepRepositoryProvider).watchNaps(),
);

/// Aba aberta na navegação principal (0 Início, 1 Histórico, 2 Análises,
/// 3 Ajustes). Telas podem mudar de aba, como a Home ao abrir as Análises.
const int kTabHome = 0;
const int kTabHistory = 1;
const int kTabAnalysis = 2;
const int kTabSettings = 3;

final shellTabProvider = StateProvider<int>((ref) => kTabHome);

/// Agendador de lembretes. O `main` injeta o real; sem isso, não faz nada.
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => const NoopReminderScheduler(),
);

/// Mantém os lembretes do sistema iguais às configurações: sincroniza na
/// primeira leitura (cada abertura do app reagenda) e sempre que algo dos
/// lembretes muda. Outras mudanças (tema, meta) não mexem nos agendamentos.
final reminderSyncProvider = Provider<void>((ref) {
  final scheduler = ref.watch(reminderSchedulerProvider);
  (bool, int, bool, int)? last;
  ref.listen<AsyncValue<AppSettings>>(
    settingsProvider,
    (previous, next) {
      final s = next.valueOrNull;
      if (s == null) return;
      final key = (
        s.bedtimeReminderEnabled,
        s.bedtimeReminderMinutes,
        s.logReminderEnabled,
        s.logReminderMinutes,
      );
      if (key == last) return;
      last = key;
      syncReminders(s, scheduler);
    },
    fireImmediately: true,
  );
});
