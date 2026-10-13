import 'package:drift_flutter/drift_flutter.dart';

import 'database.dart';

/// Banco do aparelho (arquivo SQLite em "eepy_moon.sqlite").
AppDatabase openAppDatabase() => AppDatabase(
      driftDatabase(name: 'eepy_moon'),
      seedDefaultTags: true,
    );
