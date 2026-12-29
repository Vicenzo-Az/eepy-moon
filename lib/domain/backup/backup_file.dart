import 'dart:convert';

import '../entities/app_settings.dart';
import '../entities/nap_entry.dart';
import '../entities/sleep_entry.dart';
import '../entities/tag.dart';
import '../errors.dart';

/// O arquivo de backup não pôde ser lido. [message] é para a pessoa.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// Conteúdo de um backup: tudo o que o app guarda.
///
/// Só entram registros ativos (o que a pessoa vê). Horários são hora de parede
/// (hora flutuante), gravados com o mesmo valor que o app usa.
class BackupFile {
  const BackupFile({
    required this.exportedAt,
    required this.appVersion,
    required this.tags,
    required this.nights,
    required this.naps,
    this.settings,
  });

  final DateTime exportedAt;

  /// Versão do app que gerou o arquivo (informativo).
  final String appVersion;
  final List<Tag> tags;
  final List<SleepEntry> nights;
  final List<NapEntry> naps;
  final AppSettings? settings;
}

/// Converte [BackupFile] de e para JSON.
///
/// O arquivo traz `format` e `version`. Um arquivo de versão mais nova que a
/// deste app é recusado com uma mensagem clara, em vez de ser lido pela
/// metade. Qualquer registro inválido recusa o arquivo inteiro: é melhor
/// avisar do que importar só uma parte sem a pessoa saber.
class BackupCodec {
  const BackupCodec._();

  static const String format = 'eepy-moon-backup';
  static const int currentVersion = 1;

  static String encode(BackupFile f) {
    final s = f.settings;
    final map = <String, Object?>{
      'format': format,
      'version': currentVersion,
      'exportedAt': _instant(f.exportedAt),
      'appVersion': f.appVersion,
      'tags': [
        for (final t in f.tags)
          {
            'id': t.id,
            'name': t.name,
            'kind': t.kind.dbValue,
            'position': t.position,
            'updatedAt': _instant(t.updatedAt),
          },
      ],
      'nights': [
        for (final n in f.nights)
          {
            'id': n.id,
            'bedtime': _wall(n.bedtime),
            'solMinutes': n.solMinutes,
            'wakeTime': _wall(n.wakeTime),
            'qualityRating': n.qualityRating,
            'notes': n.notes,
            'tagIds': n.tagIds,
            'updatedAt': _instant(n.updatedAt),
          },
      ],
      'naps': [
        for (final n in f.naps)
          {
            'id': n.id,
            'start': _wall(n.start),
            'end': _wall(n.end),
            'updatedAt': _instant(n.updatedAt),
          },
      ],
      if (s != null)
        'settings': {
          'sleepGoalMinutes': s.sleepGoalMinutes,
          'themePreset': s.themePreset,
          'sriWindowDays': s.sriWindowDays,
          'bedtimeReminderEnabled': s.bedtimeReminderEnabled,
          'bedtimeReminderMinutes': s.bedtimeReminderMinutes,
          'logReminderEnabled': s.logReminderEnabled,
          'logReminderMinutes': s.logReminderMinutes,
        },
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  static BackupFile decode(String raw) {
    final Object? root;
    try {
      root = jsonDecode(raw);
    } on FormatException {
      throw const BackupFormatException(
        'Esse arquivo não é um backup do Eepy Moon.',
      );
    }
    if (root is! Map<String, dynamic> || root['format'] != format) {
      throw const BackupFormatException(
        'Esse arquivo não é um backup do Eepy Moon.',
      );
    }
    final version = root['version'];
    if (version is! int || version < 1) {
      throw const BackupFormatException('Backup com versão inválida.');
    }
    if (version > currentVersion) {
      throw const BackupFormatException(
        'Esse backup foi criado por uma versão mais nova do Eepy Moon. '
        'Atualize o app para importá-lo.',
      );
    }

    String where = 'cabeçalho';
    try {
      final exportedAt = _parseInstant(root['exportedAt']);
      final appVersion = (root['appVersion'] as String?) ?? '';

      where = 'etiqueta';
      final tags = <Tag>[
        for (final (i, t) in _list(root['tags']).indexed)
          _tag(t, i),
      ];
      where = 'noite';
      final nights = <SleepEntry>[
        for (final (i, n) in _list(root['nights']).indexed) _night(n, i),
      ];
      where = 'soneca';
      final naps = <NapEntry>[
        for (final (i, n) in _list(root['naps']).indexed) _nap(n, i),
      ];
      where = 'configurações';
      final settings = root['settings'] == null
          ? null
          : _settings(root['settings'] as Map<String, dynamic>);

      _requireUniqueIds('etiquetas', tags.map((t) => t.id));
      _requireUniqueIds('noites', nights.map((n) => n.id));
      _requireUniqueIds('sonecas', naps.map((n) => n.id));

      return BackupFile(
        exportedAt: exportedAt,
        appVersion: appVersion,
        tags: tags,
        nights: nights,
        naps: naps,
        settings: settings,
      );
    } on BackupFormatException {
      rethrow;
    } on InvalidEntryException catch (e) {
      throw BackupFormatException('Registro inválido ($where): ${e.message}');
    } on Object {
      // Campo ausente, tipo errado, data ilegível...
      throw BackupFormatException(
        'O arquivo está incompleto ou corrompido (problema em: $where).',
      );
    }
  }

  // --- partes ---------------------------------------------------------

  static List<Map<String, dynamic>> _list(Object? v) =>
      v == null ? const [] : (v as List).cast<Map<String, dynamic>>();

  static Tag _tag(Map<String, dynamic> m, int i) => Tag(
        id: _id(m['id']),
        name: m['name'] as String,
        kind: TagKind.fromDb(m['kind'] as String? ?? 'before'),
        position: (m['position'] as int?) ?? i,
        updatedAt: _parseInstant(m['updatedAt']),
      );

  static SleepEntry _night(Map<String, dynamic> m, int i) => SleepEntry(
        id: _id(m['id']),
        bedtime: _parseWall(m['bedtime']),
        solMinutes: m['solMinutes'] as int,
        wakeTime: _parseWall(m['wakeTime']),
        qualityRating: m['qualityRating'] as int?,
        notes: m['notes'] as String?,
        tagIds: [for (final t in (m['tagIds'] as List? ?? const [])) t as String],
        updatedAt: _parseInstant(m['updatedAt']),
      );

  static NapEntry _nap(Map<String, dynamic> m, int i) => NapEntry(
        id: _id(m['id']),
        start: _parseWall(m['start']),
        end: _parseWall(m['end']),
        updatedAt: _parseInstant(m['updatedAt']),
      );

  static AppSettings _settings(Map<String, dynamic> m) {
    final d = AppSettings();
    return AppSettings(
      sleepGoalMinutes: (m['sleepGoalMinutes'] as int?) ?? d.sleepGoalMinutes,
      themePreset: (m['themePreset'] as String?) ?? d.themePreset,
      sriWindowDays: (m['sriWindowDays'] as int?) ?? d.sriWindowDays,
      bedtimeReminderEnabled:
          (m['bedtimeReminderEnabled'] as bool?) ?? d.bedtimeReminderEnabled,
      bedtimeReminderMinutes:
          (m['bedtimeReminderMinutes'] as int?) ?? d.bedtimeReminderMinutes,
      logReminderEnabled:
          (m['logReminderEnabled'] as bool?) ?? d.logReminderEnabled,
      logReminderMinutes:
          (m['logReminderMinutes'] as int?) ?? d.logReminderMinutes,
    );
  }

  static String _id(Object? v) {
    final s = v as String;
    if (s.isEmpty) throw const FormatException('id vazio');
    return s;
  }

  static void _requireUniqueIds(String what, Iterable<String> ids) {
    final seen = <String>{};
    for (final id in ids) {
      if (!seen.add(id)) {
        throw BackupFormatException('O arquivo repete um id em $what.');
      }
    }
  }

  /// Instante real (updatedAt, exportedAt): sempre em UTC.
  static String _instant(DateTime d) => d.toUtc().toIso8601String();

  static DateTime _parseInstant(Object? v) => DateTime.parse(v as String).toUtc();

  /// Hora de parede (hora flutuante): os componentes, marcados como UTC.
  static String _wall(DateTime d) => DateTime.utc(
        d.year,
        d.month,
        d.day,
        d.hour,
        d.minute,
        d.second,
      ).toIso8601String();

  /// Lê o texto como hora de parede, com ou sem "Z".
  static DateTime _parseWall(Object? v) {
    final d = DateTime.parse(v as String);
    return DateTime.utc(d.year, d.month, d.day, d.hour, d.minute, d.second);
  }
}
