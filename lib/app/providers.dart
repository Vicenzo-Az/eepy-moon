import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/clock.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/nap_entry.dart';
import '../domain/entities/sleep_entry.dart';
import '../domain/entities/tag.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/repositories/sleep_repository.dart';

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

final napsProvider = StreamProvider<List<NapEntry>>(
  (ref) => ref.watch(sleepRepositoryProvider).watchNaps(),
);
