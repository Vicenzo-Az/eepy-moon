import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'data/local/connection.dart';
import 'data/notifications/local_notifications_scheduler.dart';
import 'data/repositories/drift_settings_repository.dart';
import 'data/repositories/drift_sleep_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A fonte está nos assets: nunca baixar da rede (funciona offline e sem
  // trocar de fonte no primeiro uso).
  GoogleFonts.config.allowRuntimeFetching = false;
  final db = openAppDatabase();
  final reminders = LocalNotificationsScheduler();
  await reminders.init();

  runApp(
    ProviderScope(
      overrides: [
        sleepRepositoryProvider.overrideWithValue(DriftSleepRepository(db)),
        settingsRepositoryProvider
            .overrideWithValue(DriftSettingsRepository(db)),
        reminderSchedulerProvider.overrideWithValue(reminders),
      ],
      child: const EepyMoonApp(),
    ),
  );
}
