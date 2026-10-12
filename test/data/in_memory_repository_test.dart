import 'package:eepy_moon/data/memory/in_memory_repositories.dart';

import 'settings_repository_contract.dart';
import 'sleep_repository_contract.dart';

void main() {
  sleepRepositoryContract(
    'em memória',
    () async => (InMemorySleepRepository(), () async {}),
  );
  settingsRepositoryContract(
    'em memória',
    () async => (InMemorySettingsRepository(), () async {}),
  );
}
