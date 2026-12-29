// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SleepEntriesTable extends SleepEntries
    with TableInfo<$SleepEntriesTable, SleepEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bedtimeMeta =
      const VerificationMeta('bedtime');
  @override
  late final GeneratedColumn<DateTime> bedtime = GeneratedColumn<DateTime>(
      'bedtime', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _solMinutesMeta =
      const VerificationMeta('solMinutes');
  @override
  late final GeneratedColumn<int> solMinutes = GeneratedColumn<int>(
      'sol_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _wakeTimeMeta =
      const VerificationMeta('wakeTime');
  @override
  late final GeneratedColumn<DateTime> wakeTime = GeneratedColumn<DateTime>(
      'wake_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _logDateMeta =
      const VerificationMeta('logDate');
  @override
  late final GeneratedColumn<DateTime> logDate = GeneratedColumn<DateTime>(
      'log_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _qualityRatingMeta =
      const VerificationMeta('qualityRating');
  @override
  late final GeneratedColumn<int> qualityRating = GeneratedColumn<int>(
      'quality_rating', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        bedtime,
        solMinutes,
        wakeTime,
        logDate,
        qualityRating,
        notes,
        updatedAt,
        isDeleted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_entries';
  @override
  VerificationContext validateIntegrity(Insertable<SleepEntryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bedtime')) {
      context.handle(_bedtimeMeta,
          bedtime.isAcceptableOrUnknown(data['bedtime']!, _bedtimeMeta));
    } else if (isInserting) {
      context.missing(_bedtimeMeta);
    }
    if (data.containsKey('sol_minutes')) {
      context.handle(
          _solMinutesMeta,
          solMinutes.isAcceptableOrUnknown(
              data['sol_minutes']!, _solMinutesMeta));
    } else if (isInserting) {
      context.missing(_solMinutesMeta);
    }
    if (data.containsKey('wake_time')) {
      context.handle(_wakeTimeMeta,
          wakeTime.isAcceptableOrUnknown(data['wake_time']!, _wakeTimeMeta));
    } else if (isInserting) {
      context.missing(_wakeTimeMeta);
    }
    if (data.containsKey('log_date')) {
      context.handle(_logDateMeta,
          logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta));
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('quality_rating')) {
      context.handle(
          _qualityRatingMeta,
          qualityRating.isAcceptableOrUnknown(
              data['quality_rating']!, _qualityRatingMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SleepEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepEntryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      bedtime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}bedtime'])!,
      solMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sol_minutes'])!,
      wakeTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}wake_time'])!,
      logDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}log_date'])!,
      qualityRating: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quality_rating']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
    );
  }

  @override
  $SleepEntriesTable createAlias(String alias) {
    return $SleepEntriesTable(attachedDatabase, alias);
  }
}

class SleepEntryRow extends DataClass implements Insertable<SleepEntryRow> {
  final String id;
  final DateTime bedtime;
  final int solMinutes;
  final DateTime wakeTime;

  /// Dia (meia-noite) em que a pessoa acordou. Derivado, mas guardado para o
  /// índice único e para filtrar por dia.
  final DateTime logDate;
  final int? qualityRating;
  final String? notes;
  final DateTime updatedAt;
  final bool isDeleted;
  const SleepEntryRow(
      {required this.id,
      required this.bedtime,
      required this.solMinutes,
      required this.wakeTime,
      required this.logDate,
      this.qualityRating,
      this.notes,
      required this.updatedAt,
      required this.isDeleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bedtime'] = Variable<DateTime>(bedtime);
    map['sol_minutes'] = Variable<int>(solMinutes);
    map['wake_time'] = Variable<DateTime>(wakeTime);
    map['log_date'] = Variable<DateTime>(logDate);
    if (!nullToAbsent || qualityRating != null) {
      map['quality_rating'] = Variable<int>(qualityRating);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  SleepEntriesCompanion toCompanion(bool nullToAbsent) {
    return SleepEntriesCompanion(
      id: Value(id),
      bedtime: Value(bedtime),
      solMinutes: Value(solMinutes),
      wakeTime: Value(wakeTime),
      logDate: Value(logDate),
      qualityRating: qualityRating == null && nullToAbsent
          ? const Value.absent()
          : Value(qualityRating),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      updatedAt: Value(updatedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory SleepEntryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SleepEntryRow(
      id: serializer.fromJson<String>(json['id']),
      bedtime: serializer.fromJson<DateTime>(json['bedtime']),
      solMinutes: serializer.fromJson<int>(json['solMinutes']),
      wakeTime: serializer.fromJson<DateTime>(json['wakeTime']),
      logDate: serializer.fromJson<DateTime>(json['logDate']),
      qualityRating: serializer.fromJson<int?>(json['qualityRating']),
      notes: serializer.fromJson<String?>(json['notes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bedtime': serializer.toJson<DateTime>(bedtime),
      'solMinutes': serializer.toJson<int>(solMinutes),
      'wakeTime': serializer.toJson<DateTime>(wakeTime),
      'logDate': serializer.toJson<DateTime>(logDate),
      'qualityRating': serializer.toJson<int?>(qualityRating),
      'notes': serializer.toJson<String?>(notes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  SleepEntryRow copyWith(
          {String? id,
          DateTime? bedtime,
          int? solMinutes,
          DateTime? wakeTime,
          DateTime? logDate,
          Value<int?> qualityRating = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          DateTime? updatedAt,
          bool? isDeleted}) =>
      SleepEntryRow(
        id: id ?? this.id,
        bedtime: bedtime ?? this.bedtime,
        solMinutes: solMinutes ?? this.solMinutes,
        wakeTime: wakeTime ?? this.wakeTime,
        logDate: logDate ?? this.logDate,
        qualityRating:
            qualityRating.present ? qualityRating.value : this.qualityRating,
        notes: notes.present ? notes.value : this.notes,
        updatedAt: updatedAt ?? this.updatedAt,
        isDeleted: isDeleted ?? this.isDeleted,
      );
  SleepEntryRow copyWithCompanion(SleepEntriesCompanion data) {
    return SleepEntryRow(
      id: data.id.present ? data.id.value : this.id,
      bedtime: data.bedtime.present ? data.bedtime.value : this.bedtime,
      solMinutes:
          data.solMinutes.present ? data.solMinutes.value : this.solMinutes,
      wakeTime: data.wakeTime.present ? data.wakeTime.value : this.wakeTime,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      qualityRating: data.qualityRating.present
          ? data.qualityRating.value
          : this.qualityRating,
      notes: data.notes.present ? data.notes.value : this.notes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SleepEntryRow(')
          ..write('id: $id, ')
          ..write('bedtime: $bedtime, ')
          ..write('solMinutes: $solMinutes, ')
          ..write('wakeTime: $wakeTime, ')
          ..write('logDate: $logDate, ')
          ..write('qualityRating: $qualityRating, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bedtime, solMinutes, wakeTime, logDate,
      qualityRating, notes, updatedAt, isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SleepEntryRow &&
          other.id == this.id &&
          other.bedtime == this.bedtime &&
          other.solMinutes == this.solMinutes &&
          other.wakeTime == this.wakeTime &&
          other.logDate == this.logDate &&
          other.qualityRating == this.qualityRating &&
          other.notes == this.notes &&
          other.updatedAt == this.updatedAt &&
          other.isDeleted == this.isDeleted);
}

class SleepEntriesCompanion extends UpdateCompanion<SleepEntryRow> {
  final Value<String> id;
  final Value<DateTime> bedtime;
  final Value<int> solMinutes;
  final Value<DateTime> wakeTime;
  final Value<DateTime> logDate;
  final Value<int?> qualityRating;
  final Value<String?> notes;
  final Value<DateTime> updatedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const SleepEntriesCompanion({
    this.id = const Value.absent(),
    this.bedtime = const Value.absent(),
    this.solMinutes = const Value.absent(),
    this.wakeTime = const Value.absent(),
    this.logDate = const Value.absent(),
    this.qualityRating = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepEntriesCompanion.insert({
    required String id,
    required DateTime bedtime,
    required int solMinutes,
    required DateTime wakeTime,
    required DateTime logDate,
    this.qualityRating = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime updatedAt,
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        bedtime = Value(bedtime),
        solMinutes = Value(solMinutes),
        wakeTime = Value(wakeTime),
        logDate = Value(logDate),
        updatedAt = Value(updatedAt);
  static Insertable<SleepEntryRow> custom({
    Expression<String>? id,
    Expression<DateTime>? bedtime,
    Expression<int>? solMinutes,
    Expression<DateTime>? wakeTime,
    Expression<DateTime>? logDate,
    Expression<int>? qualityRating,
    Expression<String>? notes,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bedtime != null) 'bedtime': bedtime,
      if (solMinutes != null) 'sol_minutes': solMinutes,
      if (wakeTime != null) 'wake_time': wakeTime,
      if (logDate != null) 'log_date': logDate,
      if (qualityRating != null) 'quality_rating': qualityRating,
      if (notes != null) 'notes': notes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepEntriesCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? bedtime,
      Value<int>? solMinutes,
      Value<DateTime>? wakeTime,
      Value<DateTime>? logDate,
      Value<int?>? qualityRating,
      Value<String?>? notes,
      Value<DateTime>? updatedAt,
      Value<bool>? isDeleted,
      Value<int>? rowid}) {
    return SleepEntriesCompanion(
      id: id ?? this.id,
      bedtime: bedtime ?? this.bedtime,
      solMinutes: solMinutes ?? this.solMinutes,
      wakeTime: wakeTime ?? this.wakeTime,
      logDate: logDate ?? this.logDate,
      qualityRating: qualityRating ?? this.qualityRating,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bedtime.present) {
      map['bedtime'] = Variable<DateTime>(bedtime.value);
    }
    if (solMinutes.present) {
      map['sol_minutes'] = Variable<int>(solMinutes.value);
    }
    if (wakeTime.present) {
      map['wake_time'] = Variable<DateTime>(wakeTime.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<DateTime>(logDate.value);
    }
    if (qualityRating.present) {
      map['quality_rating'] = Variable<int>(qualityRating.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepEntriesCompanion(')
          ..write('id: $id, ')
          ..write('bedtime: $bedtime, ')
          ..write('solMinutes: $solMinutes, ')
          ..write('wakeTime: $wakeTime, ')
          ..write('logDate: $logDate, ')
          ..write('qualityRating: $qualityRating, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NapEntriesTable extends NapEntries
    with TableInfo<$NapEntriesTable, NapEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NapEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
      'start', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endTimeMeta =
      const VerificationMeta('endTime');
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
      'end_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _logDateMeta =
      const VerificationMeta('logDate');
  @override
  late final GeneratedColumn<DateTime> logDate = GeneratedColumn<DateTime>(
      'log_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, start, endTime, logDate, updatedAt, isDeleted];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nap_entries';
  @override
  VerificationContext validateIntegrity(Insertable<NapEntryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
          _startMeta, start.isAcceptableOrUnknown(data['start']!, _startMeta));
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(_endTimeMeta,
          endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta));
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('log_date')) {
      context.handle(_logDateMeta,
          logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta));
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NapEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NapEntryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      start: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start'])!,
      endTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_time'])!,
      logDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}log_date'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
    );
  }

  @override
  $NapEntriesTable createAlias(String alias) {
    return $NapEntriesTable(attachedDatabase, alias);
  }
}

class NapEntryRow extends DataClass implements Insertable<NapEntryRow> {
  final String id;
  final DateTime start;
  final DateTime endTime;

  /// Dia em que a soneca começou.
  final DateTime logDate;
  final DateTime updatedAt;
  final bool isDeleted;
  const NapEntryRow(
      {required this.id,
      required this.start,
      required this.endTime,
      required this.logDate,
      required this.updatedAt,
      required this.isDeleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['start'] = Variable<DateTime>(start);
    map['end_time'] = Variable<DateTime>(endTime);
    map['log_date'] = Variable<DateTime>(logDate);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  NapEntriesCompanion toCompanion(bool nullToAbsent) {
    return NapEntriesCompanion(
      id: Value(id),
      start: Value(start),
      endTime: Value(endTime),
      logDate: Value(logDate),
      updatedAt: Value(updatedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory NapEntryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NapEntryRow(
      id: serializer.fromJson<String>(json['id']),
      start: serializer.fromJson<DateTime>(json['start']),
      endTime: serializer.fromJson<DateTime>(json['endTime']),
      logDate: serializer.fromJson<DateTime>(json['logDate']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'start': serializer.toJson<DateTime>(start),
      'endTime': serializer.toJson<DateTime>(endTime),
      'logDate': serializer.toJson<DateTime>(logDate),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  NapEntryRow copyWith(
          {String? id,
          DateTime? start,
          DateTime? endTime,
          DateTime? logDate,
          DateTime? updatedAt,
          bool? isDeleted}) =>
      NapEntryRow(
        id: id ?? this.id,
        start: start ?? this.start,
        endTime: endTime ?? this.endTime,
        logDate: logDate ?? this.logDate,
        updatedAt: updatedAt ?? this.updatedAt,
        isDeleted: isDeleted ?? this.isDeleted,
      );
  NapEntryRow copyWithCompanion(NapEntriesCompanion data) {
    return NapEntryRow(
      id: data.id.present ? data.id.value : this.id,
      start: data.start.present ? data.start.value : this.start,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NapEntryRow(')
          ..write('id: $id, ')
          ..write('start: $start, ')
          ..write('endTime: $endTime, ')
          ..write('logDate: $logDate, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, start, endTime, logDate, updatedAt, isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NapEntryRow &&
          other.id == this.id &&
          other.start == this.start &&
          other.endTime == this.endTime &&
          other.logDate == this.logDate &&
          other.updatedAt == this.updatedAt &&
          other.isDeleted == this.isDeleted);
}

class NapEntriesCompanion extends UpdateCompanion<NapEntryRow> {
  final Value<String> id;
  final Value<DateTime> start;
  final Value<DateTime> endTime;
  final Value<DateTime> logDate;
  final Value<DateTime> updatedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const NapEntriesCompanion({
    this.id = const Value.absent(),
    this.start = const Value.absent(),
    this.endTime = const Value.absent(),
    this.logDate = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NapEntriesCompanion.insert({
    required String id,
    required DateTime start,
    required DateTime endTime,
    required DateTime logDate,
    required DateTime updatedAt,
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        start = Value(start),
        endTime = Value(endTime),
        logDate = Value(logDate),
        updatedAt = Value(updatedAt);
  static Insertable<NapEntryRow> custom({
    Expression<String>? id,
    Expression<DateTime>? start,
    Expression<DateTime>? endTime,
    Expression<DateTime>? logDate,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (start != null) 'start': start,
      if (endTime != null) 'end_time': endTime,
      if (logDate != null) 'log_date': logDate,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NapEntriesCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? start,
      Value<DateTime>? endTime,
      Value<DateTime>? logDate,
      Value<DateTime>? updatedAt,
      Value<bool>? isDeleted,
      Value<int>? rowid}) {
    return NapEntriesCompanion(
      id: id ?? this.id,
      start: start ?? this.start,
      endTime: endTime ?? this.endTime,
      logDate: logDate ?? this.logDate,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<DateTime>(logDate.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NapEntriesCompanion(')
          ..write('id: $id, ')
          ..write('start: $start, ')
          ..write('endTime: $endTime, ')
          ..write('logDate: $logDate, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, TagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('before'));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, kind, updatedAt, isDeleted, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(Insertable<TagRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class TagRow extends DataClass implements Insertable<TagRow> {
  final String id;
  final String name;

  /// 'before' (antes de dormir) ou 'during' (durante a noite).
  final String kind;
  final DateTime updatedAt;
  final bool isDeleted;

  /// Ordem escolhida pela pessoa dentro da família (menor = primeiro).
  final int position;
  const TagRow(
      {required this.id,
      required this.name,
      required this.kind,
      required this.updatedAt,
      required this.isDeleted,
      required this.position});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['position'] = Variable<int>(position);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      updatedAt: Value(updatedAt),
      isDeleted: Value(isDeleted),
      position: Value(position),
    );
  }

  factory TagRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'position': serializer.toJson<int>(position),
    };
  }

  TagRow copyWith(
          {String? id,
          String? name,
          String? kind,
          DateTime? updatedAt,
          bool? isDeleted,
          int? position}) =>
      TagRow(
        id: id ?? this.id,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        updatedAt: updatedAt ?? this.updatedAt,
        isDeleted: isDeleted ?? this.isDeleted,
        position: position ?? this.position,
      );
  TagRow copyWithCompanion(TagsCompanion data) {
    return TagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, kind, updatedAt, isDeleted, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.updatedAt == this.updatedAt &&
          other.isDeleted == this.isDeleted &&
          other.position == this.position);
}

class TagsCompanion extends UpdateCompanion<TagRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<DateTime> updatedAt;
  final Value<bool> isDeleted;
  final Value<int> position;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String name,
    this.kind = const Value.absent(),
    required DateTime updatedAt,
    this.isDeleted = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        updatedAt = Value(updatedAt);
  static Insertable<TagRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDeleted,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? kind,
      Value<DateTime>? updatedAt,
      Value<bool>? isDeleted,
      Value<int>? position,
      Value<int>? rowid}) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SleepEntryTagsTable extends SleepEntryTags
    with TableInfo<$SleepEntryTagsTable, SleepEntryTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepEntryTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta =
      const VerificationMeta('entryId');
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
      'entry_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
      'tag_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [entryId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_entry_tags';
  @override
  VerificationContext validateIntegrity(Insertable<SleepEntryTagRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(_entryIdMeta,
          entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta));
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
          _tagIdMeta, tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta));
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, tagId};
  @override
  SleepEntryTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepEntryTagRow(
      entryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_id'])!,
      tagId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tag_id'])!,
    );
  }

  @override
  $SleepEntryTagsTable createAlias(String alias) {
    return $SleepEntryTagsTable(attachedDatabase, alias);
  }
}

class SleepEntryTagRow extends DataClass
    implements Insertable<SleepEntryTagRow> {
  final String entryId;
  final String tagId;
  const SleepEntryTagRow({required this.entryId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  SleepEntryTagsCompanion toCompanion(bool nullToAbsent) {
    return SleepEntryTagsCompanion(
      entryId: Value(entryId),
      tagId: Value(tagId),
    );
  }

  factory SleepEntryTagRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SleepEntryTagRow(
      entryId: serializer.fromJson<String>(json['entryId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<String>(entryId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  SleepEntryTagRow copyWith({String? entryId, String? tagId}) =>
      SleepEntryTagRow(
        entryId: entryId ?? this.entryId,
        tagId: tagId ?? this.tagId,
      );
  SleepEntryTagRow copyWithCompanion(SleepEntryTagsCompanion data) {
    return SleepEntryTagRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SleepEntryTagRow(')
          ..write('entryId: $entryId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SleepEntryTagRow &&
          other.entryId == this.entryId &&
          other.tagId == this.tagId);
}

class SleepEntryTagsCompanion extends UpdateCompanion<SleepEntryTagRow> {
  final Value<String> entryId;
  final Value<String> tagId;
  final Value<int> rowid;
  const SleepEntryTagsCompanion({
    this.entryId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepEntryTagsCompanion.insert({
    required String entryId,
    required String tagId,
    this.rowid = const Value.absent(),
  })  : entryId = Value(entryId),
        tagId = Value(tagId);
  static Insertable<SleepEntryTagRow> custom({
    Expression<String>? entryId,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepEntryTagsCompanion copyWith(
      {Value<String>? entryId, Value<String>? tagId, Value<int>? rowid}) {
    return SleepEntryTagsCompanion(
      entryId: entryId ?? this.entryId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepEntryTagsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _sleepGoalMinutesMeta =
      const VerificationMeta('sleepGoalMinutes');
  @override
  late final GeneratedColumn<int> sleepGoalMinutes = GeneratedColumn<int>(
      'sleep_goal_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _themePresetMeta =
      const VerificationMeta('themePreset');
  @override
  late final GeneratedColumn<String> themePreset = GeneratedColumn<String>(
      'theme_preset', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sriWindowDaysMeta =
      const VerificationMeta('sriWindowDays');
  @override
  late final GeneratedColumn<int> sriWindowDays = GeneratedColumn<int>(
      'sri_window_days', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _bedtimeReminderEnabledMeta =
      const VerificationMeta('bedtimeReminderEnabled');
  @override
  late final GeneratedColumn<bool> bedtimeReminderEnabled =
      GeneratedColumn<bool>('bedtime_reminder_enabled', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: true,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("bedtime_reminder_enabled" IN (0, 1))'));
  static const VerificationMeta _bedtimeReminderMinutesMeta =
      const VerificationMeta('bedtimeReminderMinutes');
  @override
  late final GeneratedColumn<int> bedtimeReminderMinutes = GeneratedColumn<int>(
      'bedtime_reminder_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _logReminderEnabledMeta =
      const VerificationMeta('logReminderEnabled');
  @override
  late final GeneratedColumn<bool> logReminderEnabled = GeneratedColumn<bool>(
      'log_reminder_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("log_reminder_enabled" IN (0, 1))'));
  static const VerificationMeta _logReminderMinutesMeta =
      const VerificationMeta('logReminderMinutes');
  @override
  late final GeneratedColumn<int> logReminderMinutes = GeneratedColumn<int>(
      'log_reminder_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lastBackupAtMeta =
      const VerificationMeta('lastBackupAt');
  @override
  late final GeneratedColumn<DateTime> lastBackupAt = GeneratedColumn<DateTime>(
      'last_backup_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        sleepGoalMinutes,
        themePreset,
        sriWindowDays,
        bedtimeReminderEnabled,
        bedtimeReminderMinutes,
        logReminderEnabled,
        logReminderMinutes,
        lastBackupAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(Insertable<AppSettingsRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sleep_goal_minutes')) {
      context.handle(
          _sleepGoalMinutesMeta,
          sleepGoalMinutes.isAcceptableOrUnknown(
              data['sleep_goal_minutes']!, _sleepGoalMinutesMeta));
    } else if (isInserting) {
      context.missing(_sleepGoalMinutesMeta);
    }
    if (data.containsKey('theme_preset')) {
      context.handle(
          _themePresetMeta,
          themePreset.isAcceptableOrUnknown(
              data['theme_preset']!, _themePresetMeta));
    } else if (isInserting) {
      context.missing(_themePresetMeta);
    }
    if (data.containsKey('sri_window_days')) {
      context.handle(
          _sriWindowDaysMeta,
          sriWindowDays.isAcceptableOrUnknown(
              data['sri_window_days']!, _sriWindowDaysMeta));
    } else if (isInserting) {
      context.missing(_sriWindowDaysMeta);
    }
    if (data.containsKey('bedtime_reminder_enabled')) {
      context.handle(
          _bedtimeReminderEnabledMeta,
          bedtimeReminderEnabled.isAcceptableOrUnknown(
              data['bedtime_reminder_enabled']!, _bedtimeReminderEnabledMeta));
    } else if (isInserting) {
      context.missing(_bedtimeReminderEnabledMeta);
    }
    if (data.containsKey('bedtime_reminder_minutes')) {
      context.handle(
          _bedtimeReminderMinutesMeta,
          bedtimeReminderMinutes.isAcceptableOrUnknown(
              data['bedtime_reminder_minutes']!, _bedtimeReminderMinutesMeta));
    } else if (isInserting) {
      context.missing(_bedtimeReminderMinutesMeta);
    }
    if (data.containsKey('log_reminder_enabled')) {
      context.handle(
          _logReminderEnabledMeta,
          logReminderEnabled.isAcceptableOrUnknown(
              data['log_reminder_enabled']!, _logReminderEnabledMeta));
    } else if (isInserting) {
      context.missing(_logReminderEnabledMeta);
    }
    if (data.containsKey('log_reminder_minutes')) {
      context.handle(
          _logReminderMinutesMeta,
          logReminderMinutes.isAcceptableOrUnknown(
              data['log_reminder_minutes']!, _logReminderMinutesMeta));
    } else if (isInserting) {
      context.missing(_logReminderMinutesMeta);
    }
    if (data.containsKey('last_backup_at')) {
      context.handle(
          _lastBackupAtMeta,
          lastBackupAt.isAcceptableOrUnknown(
              data['last_backup_at']!, _lastBackupAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sleepGoalMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}sleep_goal_minutes'])!,
      themePreset: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}theme_preset'])!,
      sriWindowDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sri_window_days'])!,
      bedtimeReminderEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}bedtime_reminder_enabled'])!,
      bedtimeReminderMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}bedtime_reminder_minutes'])!,
      logReminderEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}log_reminder_enabled'])!,
      logReminderMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}log_reminder_minutes'])!,
      lastBackupAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_backup_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final int sleepGoalMinutes;
  final String themePreset;
  final int sriWindowDays;
  final bool bedtimeReminderEnabled;
  final int bedtimeReminderMinutes;
  final bool logReminderEnabled;
  final int logReminderMinutes;
  final DateTime? lastBackupAt;
  final DateTime updatedAt;
  const AppSettingsRow(
      {required this.id,
      required this.sleepGoalMinutes,
      required this.themePreset,
      required this.sriWindowDays,
      required this.bedtimeReminderEnabled,
      required this.bedtimeReminderMinutes,
      required this.logReminderEnabled,
      required this.logReminderMinutes,
      this.lastBackupAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sleep_goal_minutes'] = Variable<int>(sleepGoalMinutes);
    map['theme_preset'] = Variable<String>(themePreset);
    map['sri_window_days'] = Variable<int>(sriWindowDays);
    map['bedtime_reminder_enabled'] = Variable<bool>(bedtimeReminderEnabled);
    map['bedtime_reminder_minutes'] = Variable<int>(bedtimeReminderMinutes);
    map['log_reminder_enabled'] = Variable<bool>(logReminderEnabled);
    map['log_reminder_minutes'] = Variable<int>(logReminderMinutes);
    if (!nullToAbsent || lastBackupAt != null) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      sleepGoalMinutes: Value(sleepGoalMinutes),
      themePreset: Value(themePreset),
      sriWindowDays: Value(sriWindowDays),
      bedtimeReminderEnabled: Value(bedtimeReminderEnabled),
      bedtimeReminderMinutes: Value(bedtimeReminderMinutes),
      logReminderEnabled: Value(logReminderEnabled),
      logReminderMinutes: Value(logReminderMinutes),
      lastBackupAt: lastBackupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingsRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      sleepGoalMinutes: serializer.fromJson<int>(json['sleepGoalMinutes']),
      themePreset: serializer.fromJson<String>(json['themePreset']),
      sriWindowDays: serializer.fromJson<int>(json['sriWindowDays']),
      bedtimeReminderEnabled:
          serializer.fromJson<bool>(json['bedtimeReminderEnabled']),
      bedtimeReminderMinutes:
          serializer.fromJson<int>(json['bedtimeReminderMinutes']),
      logReminderEnabled: serializer.fromJson<bool>(json['logReminderEnabled']),
      logReminderMinutes: serializer.fromJson<int>(json['logReminderMinutes']),
      lastBackupAt: serializer.fromJson<DateTime?>(json['lastBackupAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sleepGoalMinutes': serializer.toJson<int>(sleepGoalMinutes),
      'themePreset': serializer.toJson<String>(themePreset),
      'sriWindowDays': serializer.toJson<int>(sriWindowDays),
      'bedtimeReminderEnabled': serializer.toJson<bool>(bedtimeReminderEnabled),
      'bedtimeReminderMinutes': serializer.toJson<int>(bedtimeReminderMinutes),
      'logReminderEnabled': serializer.toJson<bool>(logReminderEnabled),
      'logReminderMinutes': serializer.toJson<int>(logReminderMinutes),
      'lastBackupAt': serializer.toJson<DateTime?>(lastBackupAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSettingsRow copyWith(
          {int? id,
          int? sleepGoalMinutes,
          String? themePreset,
          int? sriWindowDays,
          bool? bedtimeReminderEnabled,
          int? bedtimeReminderMinutes,
          bool? logReminderEnabled,
          int? logReminderMinutes,
          Value<DateTime?> lastBackupAt = const Value.absent(),
          DateTime? updatedAt}) =>
      AppSettingsRow(
        id: id ?? this.id,
        sleepGoalMinutes: sleepGoalMinutes ?? this.sleepGoalMinutes,
        themePreset: themePreset ?? this.themePreset,
        sriWindowDays: sriWindowDays ?? this.sriWindowDays,
        bedtimeReminderEnabled:
            bedtimeReminderEnabled ?? this.bedtimeReminderEnabled,
        bedtimeReminderMinutes:
            bedtimeReminderMinutes ?? this.bedtimeReminderMinutes,
        logReminderEnabled: logReminderEnabled ?? this.logReminderEnabled,
        logReminderMinutes: logReminderMinutes ?? this.logReminderMinutes,
        lastBackupAt:
            lastBackupAt.present ? lastBackupAt.value : this.lastBackupAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingsRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      sleepGoalMinutes: data.sleepGoalMinutes.present
          ? data.sleepGoalMinutes.value
          : this.sleepGoalMinutes,
      themePreset:
          data.themePreset.present ? data.themePreset.value : this.themePreset,
      sriWindowDays: data.sriWindowDays.present
          ? data.sriWindowDays.value
          : this.sriWindowDays,
      bedtimeReminderEnabled: data.bedtimeReminderEnabled.present
          ? data.bedtimeReminderEnabled.value
          : this.bedtimeReminderEnabled,
      bedtimeReminderMinutes: data.bedtimeReminderMinutes.present
          ? data.bedtimeReminderMinutes.value
          : this.bedtimeReminderMinutes,
      logReminderEnabled: data.logReminderEnabled.present
          ? data.logReminderEnabled.value
          : this.logReminderEnabled,
      logReminderMinutes: data.logReminderMinutes.present
          ? data.logReminderMinutes.value
          : this.logReminderMinutes,
      lastBackupAt: data.lastBackupAt.present
          ? data.lastBackupAt.value
          : this.lastBackupAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('sleepGoalMinutes: $sleepGoalMinutes, ')
          ..write('themePreset: $themePreset, ')
          ..write('sriWindowDays: $sriWindowDays, ')
          ..write('bedtimeReminderEnabled: $bedtimeReminderEnabled, ')
          ..write('bedtimeReminderMinutes: $bedtimeReminderMinutes, ')
          ..write('logReminderEnabled: $logReminderEnabled, ')
          ..write('logReminderMinutes: $logReminderMinutes, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      sleepGoalMinutes,
      themePreset,
      sriWindowDays,
      bedtimeReminderEnabled,
      bedtimeReminderMinutes,
      logReminderEnabled,
      logReminderMinutes,
      lastBackupAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.sleepGoalMinutes == this.sleepGoalMinutes &&
          other.themePreset == this.themePreset &&
          other.sriWindowDays == this.sriWindowDays &&
          other.bedtimeReminderEnabled == this.bedtimeReminderEnabled &&
          other.bedtimeReminderMinutes == this.bedtimeReminderMinutes &&
          other.logReminderEnabled == this.logReminderEnabled &&
          other.logReminderMinutes == this.logReminderMinutes &&
          other.lastBackupAt == this.lastBackupAt &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<int> sleepGoalMinutes;
  final Value<String> themePreset;
  final Value<int> sriWindowDays;
  final Value<bool> bedtimeReminderEnabled;
  final Value<int> bedtimeReminderMinutes;
  final Value<bool> logReminderEnabled;
  final Value<int> logReminderMinutes;
  final Value<DateTime?> lastBackupAt;
  final Value<DateTime> updatedAt;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.sleepGoalMinutes = const Value.absent(),
    this.themePreset = const Value.absent(),
    this.sriWindowDays = const Value.absent(),
    this.bedtimeReminderEnabled = const Value.absent(),
    this.bedtimeReminderMinutes = const Value.absent(),
    this.logReminderEnabled = const Value.absent(),
    this.logReminderMinutes = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required int sleepGoalMinutes,
    required String themePreset,
    required int sriWindowDays,
    required bool bedtimeReminderEnabled,
    required int bedtimeReminderMinutes,
    required bool logReminderEnabled,
    required int logReminderMinutes,
    this.lastBackupAt = const Value.absent(),
    required DateTime updatedAt,
  })  : sleepGoalMinutes = Value(sleepGoalMinutes),
        themePreset = Value(themePreset),
        sriWindowDays = Value(sriWindowDays),
        bedtimeReminderEnabled = Value(bedtimeReminderEnabled),
        bedtimeReminderMinutes = Value(bedtimeReminderMinutes),
        logReminderEnabled = Value(logReminderEnabled),
        logReminderMinutes = Value(logReminderMinutes),
        updatedAt = Value(updatedAt);
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<int>? sleepGoalMinutes,
    Expression<String>? themePreset,
    Expression<int>? sriWindowDays,
    Expression<bool>? bedtimeReminderEnabled,
    Expression<int>? bedtimeReminderMinutes,
    Expression<bool>? logReminderEnabled,
    Expression<int>? logReminderMinutes,
    Expression<DateTime>? lastBackupAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sleepGoalMinutes != null) 'sleep_goal_minutes': sleepGoalMinutes,
      if (themePreset != null) 'theme_preset': themePreset,
      if (sriWindowDays != null) 'sri_window_days': sriWindowDays,
      if (bedtimeReminderEnabled != null)
        'bedtime_reminder_enabled': bedtimeReminderEnabled,
      if (bedtimeReminderMinutes != null)
        'bedtime_reminder_minutes': bedtimeReminderMinutes,
      if (logReminderEnabled != null)
        'log_reminder_enabled': logReminderEnabled,
      if (logReminderMinutes != null)
        'log_reminder_minutes': logReminderMinutes,
      if (lastBackupAt != null) 'last_backup_at': lastBackupAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AppSettingsTableCompanion copyWith(
      {Value<int>? id,
      Value<int>? sleepGoalMinutes,
      Value<String>? themePreset,
      Value<int>? sriWindowDays,
      Value<bool>? bedtimeReminderEnabled,
      Value<int>? bedtimeReminderMinutes,
      Value<bool>? logReminderEnabled,
      Value<int>? logReminderMinutes,
      Value<DateTime?>? lastBackupAt,
      Value<DateTime>? updatedAt}) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      sleepGoalMinutes: sleepGoalMinutes ?? this.sleepGoalMinutes,
      themePreset: themePreset ?? this.themePreset,
      sriWindowDays: sriWindowDays ?? this.sriWindowDays,
      bedtimeReminderEnabled:
          bedtimeReminderEnabled ?? this.bedtimeReminderEnabled,
      bedtimeReminderMinutes:
          bedtimeReminderMinutes ?? this.bedtimeReminderMinutes,
      logReminderEnabled: logReminderEnabled ?? this.logReminderEnabled,
      logReminderMinutes: logReminderMinutes ?? this.logReminderMinutes,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sleepGoalMinutes.present) {
      map['sleep_goal_minutes'] = Variable<int>(sleepGoalMinutes.value);
    }
    if (themePreset.present) {
      map['theme_preset'] = Variable<String>(themePreset.value);
    }
    if (sriWindowDays.present) {
      map['sri_window_days'] = Variable<int>(sriWindowDays.value);
    }
    if (bedtimeReminderEnabled.present) {
      map['bedtime_reminder_enabled'] =
          Variable<bool>(bedtimeReminderEnabled.value);
    }
    if (bedtimeReminderMinutes.present) {
      map['bedtime_reminder_minutes'] =
          Variable<int>(bedtimeReminderMinutes.value);
    }
    if (logReminderEnabled.present) {
      map['log_reminder_enabled'] = Variable<bool>(logReminderEnabled.value);
    }
    if (logReminderMinutes.present) {
      map['log_reminder_minutes'] = Variable<int>(logReminderMinutes.value);
    }
    if (lastBackupAt.present) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('sleepGoalMinutes: $sleepGoalMinutes, ')
          ..write('themePreset: $themePreset, ')
          ..write('sriWindowDays: $sriWindowDays, ')
          ..write('bedtimeReminderEnabled: $bedtimeReminderEnabled, ')
          ..write('bedtimeReminderMinutes: $bedtimeReminderMinutes, ')
          ..write('logReminderEnabled: $logReminderEnabled, ')
          ..write('logReminderMinutes: $logReminderMinutes, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SleepEntriesTable sleepEntries = $SleepEntriesTable(this);
  late final $NapEntriesTable napEntries = $NapEntriesTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $SleepEntryTagsTable sleepEntryTags = $SleepEntryTagsTable(this);
  late final $AppSettingsTableTable appSettingsTable =
      $AppSettingsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [sleepEntries, napEntries, tags, sleepEntryTags, appSettingsTable];
}

typedef $$SleepEntriesTableCreateCompanionBuilder = SleepEntriesCompanion
    Function({
  required String id,
  required DateTime bedtime,
  required int solMinutes,
  required DateTime wakeTime,
  required DateTime logDate,
  Value<int?> qualityRating,
  Value<String?> notes,
  required DateTime updatedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$SleepEntriesTableUpdateCompanionBuilder = SleepEntriesCompanion
    Function({
  Value<String> id,
  Value<DateTime> bedtime,
  Value<int> solMinutes,
  Value<DateTime> wakeTime,
  Value<DateTime> logDate,
  Value<int?> qualityRating,
  Value<String?> notes,
  Value<DateTime> updatedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$SleepEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get bedtime => $composableBuilder(
      column: $table.bedtime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get solMinutes => $composableBuilder(
      column: $table.solMinutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get wakeTime => $composableBuilder(
      column: $table.wakeTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get logDate => $composableBuilder(
      column: $table.logDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get qualityRating => $composableBuilder(
      column: $table.qualityRating, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));
}

class $$SleepEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get bedtime => $composableBuilder(
      column: $table.bedtime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get solMinutes => $composableBuilder(
      column: $table.solMinutes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get wakeTime => $composableBuilder(
      column: $table.wakeTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get logDate => $composableBuilder(
      column: $table.logDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get qualityRating => $composableBuilder(
      column: $table.qualityRating,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));
}

class $$SleepEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get bedtime =>
      $composableBuilder(column: $table.bedtime, builder: (column) => column);

  GeneratedColumn<int> get solMinutes => $composableBuilder(
      column: $table.solMinutes, builder: (column) => column);

  GeneratedColumn<DateTime> get wakeTime =>
      $composableBuilder(column: $table.wakeTime, builder: (column) => column);

  GeneratedColumn<DateTime> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<int> get qualityRating => $composableBuilder(
      column: $table.qualityRating, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);
}

class $$SleepEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SleepEntriesTable,
    SleepEntryRow,
    $$SleepEntriesTableFilterComposer,
    $$SleepEntriesTableOrderingComposer,
    $$SleepEntriesTableAnnotationComposer,
    $$SleepEntriesTableCreateCompanionBuilder,
    $$SleepEntriesTableUpdateCompanionBuilder,
    (
      SleepEntryRow,
      BaseReferences<_$AppDatabase, $SleepEntriesTable, SleepEntryRow>
    ),
    SleepEntryRow,
    PrefetchHooks Function()> {
  $$SleepEntriesTableTableManager(_$AppDatabase db, $SleepEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SleepEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SleepEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SleepEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> bedtime = const Value.absent(),
            Value<int> solMinutes = const Value.absent(),
            Value<DateTime> wakeTime = const Value.absent(),
            Value<DateTime> logDate = const Value.absent(),
            Value<int?> qualityRating = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SleepEntriesCompanion(
            id: id,
            bedtime: bedtime,
            solMinutes: solMinutes,
            wakeTime: wakeTime,
            logDate: logDate,
            qualityRating: qualityRating,
            notes: notes,
            updatedAt: updatedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime bedtime,
            required int solMinutes,
            required DateTime wakeTime,
            required DateTime logDate,
            Value<int?> qualityRating = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required DateTime updatedAt,
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SleepEntriesCompanion.insert(
            id: id,
            bedtime: bedtime,
            solMinutes: solMinutes,
            wakeTime: wakeTime,
            logDate: logDate,
            qualityRating: qualityRating,
            notes: notes,
            updatedAt: updatedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SleepEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SleepEntriesTable,
    SleepEntryRow,
    $$SleepEntriesTableFilterComposer,
    $$SleepEntriesTableOrderingComposer,
    $$SleepEntriesTableAnnotationComposer,
    $$SleepEntriesTableCreateCompanionBuilder,
    $$SleepEntriesTableUpdateCompanionBuilder,
    (
      SleepEntryRow,
      BaseReferences<_$AppDatabase, $SleepEntriesTable, SleepEntryRow>
    ),
    SleepEntryRow,
    PrefetchHooks Function()>;
typedef $$NapEntriesTableCreateCompanionBuilder = NapEntriesCompanion Function({
  required String id,
  required DateTime start,
  required DateTime endTime,
  required DateTime logDate,
  required DateTime updatedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$NapEntriesTableUpdateCompanionBuilder = NapEntriesCompanion Function({
  Value<String> id,
  Value<DateTime> start,
  Value<DateTime> endTime,
  Value<DateTime> logDate,
  Value<DateTime> updatedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$NapEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $NapEntriesTable> {
  $$NapEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get start => $composableBuilder(
      column: $table.start, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endTime => $composableBuilder(
      column: $table.endTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get logDate => $composableBuilder(
      column: $table.logDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));
}

class $$NapEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $NapEntriesTable> {
  $$NapEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get start => $composableBuilder(
      column: $table.start, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
      column: $table.endTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get logDate => $composableBuilder(
      column: $table.logDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));
}

class $$NapEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NapEntriesTable> {
  $$NapEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<DateTime> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);
}

class $$NapEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NapEntriesTable,
    NapEntryRow,
    $$NapEntriesTableFilterComposer,
    $$NapEntriesTableOrderingComposer,
    $$NapEntriesTableAnnotationComposer,
    $$NapEntriesTableCreateCompanionBuilder,
    $$NapEntriesTableUpdateCompanionBuilder,
    (NapEntryRow, BaseReferences<_$AppDatabase, $NapEntriesTable, NapEntryRow>),
    NapEntryRow,
    PrefetchHooks Function()> {
  $$NapEntriesTableTableManager(_$AppDatabase db, $NapEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NapEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NapEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NapEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> start = const Value.absent(),
            Value<DateTime> endTime = const Value.absent(),
            Value<DateTime> logDate = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NapEntriesCompanion(
            id: id,
            start: start,
            endTime: endTime,
            logDate: logDate,
            updatedAt: updatedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime start,
            required DateTime endTime,
            required DateTime logDate,
            required DateTime updatedAt,
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NapEntriesCompanion.insert(
            id: id,
            start: start,
            endTime: endTime,
            logDate: logDate,
            updatedAt: updatedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NapEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NapEntriesTable,
    NapEntryRow,
    $$NapEntriesTableFilterComposer,
    $$NapEntriesTableOrderingComposer,
    $$NapEntriesTableAnnotationComposer,
    $$NapEntriesTableCreateCompanionBuilder,
    $$NapEntriesTableUpdateCompanionBuilder,
    (NapEntryRow, BaseReferences<_$AppDatabase, $NapEntriesTable, NapEntryRow>),
    NapEntryRow,
    PrefetchHooks Function()>;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  required String id,
  required String name,
  Value<String> kind,
  required DateTime updatedAt,
  Value<bool> isDeleted,
  Value<int> position,
  Value<int> rowid,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> kind,
  Value<DateTime> updatedAt,
  Value<bool> isDeleted,
  Value<int> position,
  Value<int> rowid,
});

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$TagsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TagsTable,
    TagRow,
    $$TagsTableFilterComposer,
    $$TagsTableOrderingComposer,
    $$TagsTableAnnotationComposer,
    $$TagsTableCreateCompanionBuilder,
    $$TagsTableUpdateCompanionBuilder,
    (TagRow, BaseReferences<_$AppDatabase, $TagsTable, TagRow>),
    TagRow,
    PrefetchHooks Function()> {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TagsCompanion(
            id: id,
            name: name,
            kind: kind,
            updatedAt: updatedAt,
            isDeleted: isDeleted,
            position: position,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String> kind = const Value.absent(),
            required DateTime updatedAt,
            Value<bool> isDeleted = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TagsCompanion.insert(
            id: id,
            name: name,
            kind: kind,
            updatedAt: updatedAt,
            isDeleted: isDeleted,
            position: position,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TagsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TagsTable,
    TagRow,
    $$TagsTableFilterComposer,
    $$TagsTableOrderingComposer,
    $$TagsTableAnnotationComposer,
    $$TagsTableCreateCompanionBuilder,
    $$TagsTableUpdateCompanionBuilder,
    (TagRow, BaseReferences<_$AppDatabase, $TagsTable, TagRow>),
    TagRow,
    PrefetchHooks Function()>;
typedef $$SleepEntryTagsTableCreateCompanionBuilder = SleepEntryTagsCompanion
    Function({
  required String entryId,
  required String tagId,
  Value<int> rowid,
});
typedef $$SleepEntryTagsTableUpdateCompanionBuilder = SleepEntryTagsCompanion
    Function({
  Value<String> entryId,
  Value<String> tagId,
  Value<int> rowid,
});

class $$SleepEntryTagsTableFilterComposer
    extends Composer<_$AppDatabase, $SleepEntryTagsTable> {
  $$SleepEntryTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entryId => $composableBuilder(
      column: $table.entryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagId => $composableBuilder(
      column: $table.tagId, builder: (column) => ColumnFilters(column));
}

class $$SleepEntryTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $SleepEntryTagsTable> {
  $$SleepEntryTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entryId => $composableBuilder(
      column: $table.entryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagId => $composableBuilder(
      column: $table.tagId, builder: (column) => ColumnOrderings(column));
}

class $$SleepEntryTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SleepEntryTagsTable> {
  $$SleepEntryTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);
}

class $$SleepEntryTagsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SleepEntryTagsTable,
    SleepEntryTagRow,
    $$SleepEntryTagsTableFilterComposer,
    $$SleepEntryTagsTableOrderingComposer,
    $$SleepEntryTagsTableAnnotationComposer,
    $$SleepEntryTagsTableCreateCompanionBuilder,
    $$SleepEntryTagsTableUpdateCompanionBuilder,
    (
      SleepEntryTagRow,
      BaseReferences<_$AppDatabase, $SleepEntryTagsTable, SleepEntryTagRow>
    ),
    SleepEntryTagRow,
    PrefetchHooks Function()> {
  $$SleepEntryTagsTableTableManager(
      _$AppDatabase db, $SleepEntryTagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SleepEntryTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SleepEntryTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SleepEntryTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> entryId = const Value.absent(),
            Value<String> tagId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SleepEntryTagsCompanion(
            entryId: entryId,
            tagId: tagId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String entryId,
            required String tagId,
            Value<int> rowid = const Value.absent(),
          }) =>
              SleepEntryTagsCompanion.insert(
            entryId: entryId,
            tagId: tagId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SleepEntryTagsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SleepEntryTagsTable,
    SleepEntryTagRow,
    $$SleepEntryTagsTableFilterComposer,
    $$SleepEntryTagsTableOrderingComposer,
    $$SleepEntryTagsTableAnnotationComposer,
    $$SleepEntryTagsTableCreateCompanionBuilder,
    $$SleepEntryTagsTableUpdateCompanionBuilder,
    (
      SleepEntryTagRow,
      BaseReferences<_$AppDatabase, $SleepEntryTagsTable, SleepEntryTagRow>
    ),
    SleepEntryTagRow,
    PrefetchHooks Function()>;
typedef $$AppSettingsTableTableCreateCompanionBuilder
    = AppSettingsTableCompanion Function({
  Value<int> id,
  required int sleepGoalMinutes,
  required String themePreset,
  required int sriWindowDays,
  required bool bedtimeReminderEnabled,
  required int bedtimeReminderMinutes,
  required bool logReminderEnabled,
  required int logReminderMinutes,
  Value<DateTime?> lastBackupAt,
  required DateTime updatedAt,
});
typedef $$AppSettingsTableTableUpdateCompanionBuilder
    = AppSettingsTableCompanion Function({
  Value<int> id,
  Value<int> sleepGoalMinutes,
  Value<String> themePreset,
  Value<int> sriWindowDays,
  Value<bool> bedtimeReminderEnabled,
  Value<int> bedtimeReminderMinutes,
  Value<bool> logReminderEnabled,
  Value<int> logReminderMinutes,
  Value<DateTime?> lastBackupAt,
  Value<DateTime> updatedAt,
});

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sleepGoalMinutes => $composableBuilder(
      column: $table.sleepGoalMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get themePreset => $composableBuilder(
      column: $table.themePreset, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sriWindowDays => $composableBuilder(
      column: $table.sriWindowDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get bedtimeReminderEnabled => $composableBuilder(
      column: $table.bedtimeReminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bedtimeReminderMinutes => $composableBuilder(
      column: $table.bedtimeReminderMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get logReminderEnabled => $composableBuilder(
      column: $table.logReminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get logReminderMinutes => $composableBuilder(
      column: $table.logReminderMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastBackupAt => $composableBuilder(
      column: $table.lastBackupAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sleepGoalMinutes => $composableBuilder(
      column: $table.sleepGoalMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get themePreset => $composableBuilder(
      column: $table.themePreset, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sriWindowDays => $composableBuilder(
      column: $table.sriWindowDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get bedtimeReminderEnabled => $composableBuilder(
      column: $table.bedtimeReminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bedtimeReminderMinutes => $composableBuilder(
      column: $table.bedtimeReminderMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get logReminderEnabled => $composableBuilder(
      column: $table.logReminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get logReminderMinutes => $composableBuilder(
      column: $table.logReminderMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastBackupAt => $composableBuilder(
      column: $table.lastBackupAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sleepGoalMinutes => $composableBuilder(
      column: $table.sleepGoalMinutes, builder: (column) => column);

  GeneratedColumn<String> get themePreset => $composableBuilder(
      column: $table.themePreset, builder: (column) => column);

  GeneratedColumn<int> get sriWindowDays => $composableBuilder(
      column: $table.sriWindowDays, builder: (column) => column);

  GeneratedColumn<bool> get bedtimeReminderEnabled => $composableBuilder(
      column: $table.bedtimeReminderEnabled, builder: (column) => column);

  GeneratedColumn<int> get bedtimeReminderMinutes => $composableBuilder(
      column: $table.bedtimeReminderMinutes, builder: (column) => column);

  GeneratedColumn<bool> get logReminderEnabled => $composableBuilder(
      column: $table.logReminderEnabled, builder: (column) => column);

  GeneratedColumn<int> get logReminderMinutes => $composableBuilder(
      column: $table.logReminderMinutes, builder: (column) => column);

  GeneratedColumn<DateTime> get lastBackupAt => $composableBuilder(
      column: $table.lastBackupAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppSettingsTableTable,
    AppSettingsRow,
    $$AppSettingsTableTableFilterComposer,
    $$AppSettingsTableTableOrderingComposer,
    $$AppSettingsTableTableAnnotationComposer,
    $$AppSettingsTableTableCreateCompanionBuilder,
    $$AppSettingsTableTableUpdateCompanionBuilder,
    (
      AppSettingsRow,
      BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingsRow>
    ),
    AppSettingsRow,
    PrefetchHooks Function()> {
  $$AppSettingsTableTableTableManager(
      _$AppDatabase db, $AppSettingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> sleepGoalMinutes = const Value.absent(),
            Value<String> themePreset = const Value.absent(),
            Value<int> sriWindowDays = const Value.absent(),
            Value<bool> bedtimeReminderEnabled = const Value.absent(),
            Value<int> bedtimeReminderMinutes = const Value.absent(),
            Value<bool> logReminderEnabled = const Value.absent(),
            Value<int> logReminderMinutes = const Value.absent(),
            Value<DateTime?> lastBackupAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AppSettingsTableCompanion(
            id: id,
            sleepGoalMinutes: sleepGoalMinutes,
            themePreset: themePreset,
            sriWindowDays: sriWindowDays,
            bedtimeReminderEnabled: bedtimeReminderEnabled,
            bedtimeReminderMinutes: bedtimeReminderMinutes,
            logReminderEnabled: logReminderEnabled,
            logReminderMinutes: logReminderMinutes,
            lastBackupAt: lastBackupAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int sleepGoalMinutes,
            required String themePreset,
            required int sriWindowDays,
            required bool bedtimeReminderEnabled,
            required int bedtimeReminderMinutes,
            required bool logReminderEnabled,
            required int logReminderMinutes,
            Value<DateTime?> lastBackupAt = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              AppSettingsTableCompanion.insert(
            id: id,
            sleepGoalMinutes: sleepGoalMinutes,
            themePreset: themePreset,
            sriWindowDays: sriWindowDays,
            bedtimeReminderEnabled: bedtimeReminderEnabled,
            bedtimeReminderMinutes: bedtimeReminderMinutes,
            logReminderEnabled: logReminderEnabled,
            logReminderMinutes: logReminderMinutes,
            lastBackupAt: lastBackupAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppSettingsTableTable,
    AppSettingsRow,
    $$AppSettingsTableTableFilterComposer,
    $$AppSettingsTableTableOrderingComposer,
    $$AppSettingsTableTableAnnotationComposer,
    $$AppSettingsTableTableCreateCompanionBuilder,
    $$AppSettingsTableTableUpdateCompanionBuilder,
    (
      AppSettingsRow,
      BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingsRow>
    ),
    AppSettingsRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SleepEntriesTableTableManager get sleepEntries =>
      $$SleepEntriesTableTableManager(_db, _db.sleepEntries);
  $$NapEntriesTableTableManager get napEntries =>
      $$NapEntriesTableTableManager(_db, _db.napEntries);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$SleepEntryTagsTableTableManager get sleepEntryTags =>
      $$SleepEntryTagsTableTableManager(_db, _db.sleepEntryTags);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}
