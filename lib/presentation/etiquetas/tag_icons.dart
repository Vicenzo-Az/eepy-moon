import 'package:flutter/material.dart';

import '../../domain/entities/tag.dart';

extension TagKindIcon on TagKind {
  IconData get icon => switch (this) {
        TagKind.beforeSleep => Icons.wb_twilight_outlined,
        TagKind.duringNight => Icons.dark_mode_outlined,
      };
}
