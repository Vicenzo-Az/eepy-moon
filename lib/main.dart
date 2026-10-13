import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'data/local/connection.dart';
import 'data/repositories/drift_settings_repository.dart';
import 'data/repositories/drift_sleep_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = openAppDatabase();

  runApp(
    ProviderScope(
      overrides: [
        sleepRepositoryProvider.overrideWithValue(DriftSleepRepository(db)),
        settingsRepositoryProvider
            .overrideWithValue(DriftSettingsRepository(db)),
      ],
      child: const EepyMoonApp(),
    ),
  );
}
