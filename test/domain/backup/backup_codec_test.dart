import 'dart:convert';

import 'package:eepy_moon/domain/backup/backup_file.dart';
import 'package:eepy_moon/domain/entities/app_settings.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/backup_fixtures.dart';
import '../../support/fixtures.dart';

BackupFile _sample() => BackupFile(
      exportedAt: DateTime.utc(2026, 12, 25, 17, 30),
      appVersion: '1.0.0',
      tags: [
        tagOf('t1', 'café', position: 0),
        tagOf('t2', 'barulho', kind: TagKind.duringNight, position: 3),
      ],
      nights: [
        night(10, '23:30', '07:00', sol: 15, quality: 4, tags: ['t1']),
        night(11, '00:20', '06:45'),
      ],
      naps: [nap(10, '14:00', '14:30')],
      settings: AppSettings(
        sleepGoalMinutes: 450,
        themePreset: 'amethyst',
        bedtimeReminderEnabled: true,
        bedtimeReminderMinutes: 22 * 60 + 30,
      ),
    );

void main() {
  group('BackupCodec', () {
    test('ida e volta preserva tudo, inclusive hora de parede', () {
      final file = _sample();
      final back = BackupCodec.decode(BackupCodec.encode(file));

      expect(back.exportedAt, file.exportedAt);
      expect(back.appVersion, '1.0.0');

      expect(back.tags.map((t) => (t.id, t.name, t.kind, t.position)), [
        ('t1', 'café', TagKind.beforeSleep, 0),
        ('t2', 'barulho', TagKind.duringNight, 3),
      ]);

      final n = back.nights.first;
      expect(n.id, 'n10');
      expect(n.bedtime, DateTime.utc(2026, 10, 9, 23, 30));
      expect(n.wakeTime, DateTime.utc(2026, 10, 10, 7));
      expect(n.bedtime.isUtc, isTrue);
      expect(n.solMinutes, 15);
      expect(n.qualityRating, 4);
      expect(n.tagIds, ['t1']);

      expect(back.nights.last.bedtime, DateTime.utc(2026, 10, 11, 0, 20));

      expect(back.naps.single.start, DateTime.utc(2026, 10, 10, 14));
      expect(back.naps.single.end, DateTime.utc(2026, 10, 10, 14, 30));

      final s = back.settings!;
      expect(s.sleepGoalMinutes, 450);
      expect(s.themePreset, 'amethyst');
      expect(s.bedtimeReminderEnabled, isTrue);
      expect(s.bedtimeReminderMinutes, 22 * 60 + 30);
    });

    test('o arquivo traz formato e versão', () {
      final map = jsonDecode(BackupCodec.encode(_sample())) as Map;
      expect(map['format'], BackupCodec.format);
      expect(map['version'], BackupCodec.currentVersion);
    });

    test('não grava a data do último backup (é do aparelho)', () {
      final file = BackupFile(
        exportedAt: DateTime.utc(2026, 12, 25),
        appVersion: '1',
        tags: const [],
        nights: const [],
        naps: const [],
        settings: AppSettings(lastBackupAt: DateTime.utc(2026, 12, 1)),
      );
      expect(BackupCodec.encode(file), isNot(contains('lastBackupAt')));
    });

    test('arquivo sem configurações é aceito', () {
      final file = BackupFile(
        exportedAt: DateTime.utc(2026, 12, 25),
        appVersion: '1',
        tags: const [],
        nights: [night(10, '23:00', '07:00')],
        naps: const [],
      );
      final back = BackupCodec.decode(BackupCodec.encode(file));
      expect(back.settings, isNull);
      expect(back.nights, hasLength(1));
    });

    test('texto que não é JSON é recusado', () {
      expect(
        () => BackupCodec.decode('isto não é um backup'),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('JSON de outro tipo é recusado', () {
      expect(
        () => BackupCodec.decode('{"format":"outra-coisa","version":1}'),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => BackupCodec.decode('[1,2,3]'),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('versão mais nova que a do app é recusada com mensagem clara', () {
      final raw = jsonEncode({
        'format': BackupCodec.format,
        'version': BackupCodec.currentVersion + 1,
      });
      expect(
        () => BackupCodec.decode(raw),
        throwsA(
          isA<BackupFormatException>().having(
            (e) => e.message,
            'message',
            contains('versão mais nova'),
          ),
        ),
      );
    });

    test('uma noite inválida recusa o arquivo inteiro e diz onde', () {
      final map = jsonDecode(BackupCodec.encode(_sample())) as Map<String, dynamic>;
      (map['nights'] as List).first['qualityRating'] = 9;
      expect(
        () => BackupCodec.decode(jsonEncode(map)),
        throwsA(
          isA<BackupFormatException>().having(
            (e) => e.message,
            'message',
            allOf(contains('noite'), contains('1 a 5')),
          ),
        ),
      );
    });

    test('campo faltando recusa o arquivo (sem estourar outra exceção)', () {
      final map = jsonDecode(BackupCodec.encode(_sample())) as Map<String, dynamic>;
      (map['nights'] as List).first.remove('wakeTime');
      expect(
        () => BackupCodec.decode(jsonEncode(map)),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('ids repetidos recusam o arquivo', () {
      final map = jsonDecode(BackupCodec.encode(_sample())) as Map<String, dynamic>;
      final nights = map['nights'] as List;
      nights.add(Map<String, dynamic>.from(nights.first as Map));
      expect(
        () => BackupCodec.decode(jsonEncode(map)),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('data sem "Z" é lida como hora de parede, sem deslocar', () {
      final map = jsonDecode(BackupCodec.encode(_sample())) as Map<String, dynamic>;
      (map['nights'] as List).first['wakeTime'] = '2026-10-10T07:00:00';
      final back = BackupCodec.decode(jsonEncode(map));
      expect(back.nights.first.wakeTime, DateTime.utc(2026, 10, 10, 7));
    });
  });
}
