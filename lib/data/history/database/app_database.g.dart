// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RecordingsTableTable extends RecordingsTable
    with TableInfo<$RecordingsTableTable, RecordingEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMillisMeta = const VerificationMeta(
    'durationMillis',
  );
  @override
  late final GeneratedColumn<int> durationMillis = GeneratedColumn<int>(
    'duration_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    filePath,
    startTime,
    endTime,
    durationMillis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recordings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordingEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    }
    if (data.containsKey('duration_millis')) {
      context.handle(
        _durationMillisMeta,
        durationMillis.isAcceptableOrUnknown(
          data['duration_millis']!,
          _durationMillisMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordingEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordingEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      ),
      durationMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_millis'],
      ),
    );
  }

  @override
  $RecordingsTableTable createAlias(String alias) {
    return $RecordingsTableTable(attachedDatabase, alias);
  }
}

class RecordingEntity extends DataClass implements Insertable<RecordingEntity> {
  /// Unique identifier for the recording.
  final String id;

  /// Path to the audio file on disk.
  final String filePath;

  /// When the recording started.
  final DateTime startTime;

  /// When the recording ended.
  final DateTime? endTime;

  /// Duration of the recording in milliseconds.
  final int? durationMillis;
  const RecordingEntity({
    required this.id,
    required this.filePath,
    required this.startTime,
    this.endTime,
    this.durationMillis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_path'] = Variable<String>(filePath);
    map['start_time'] = Variable<DateTime>(startTime);
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<DateTime>(endTime);
    }
    if (!nullToAbsent || durationMillis != null) {
      map['duration_millis'] = Variable<int>(durationMillis);
    }
    return map;
  }

  RecordingsTableCompanion toCompanion(bool nullToAbsent) {
    return RecordingsTableCompanion(
      id: Value(id),
      filePath: Value(filePath),
      startTime: Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      durationMillis: durationMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMillis),
    );
  }

  factory RecordingEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordingEntity(
      id: serializer.fromJson<String>(json['id']),
      filePath: serializer.fromJson<String>(json['filePath']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime?>(json['endTime']),
      durationMillis: serializer.fromJson<int?>(json['durationMillis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'filePath': serializer.toJson<String>(filePath),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime?>(endTime),
      'durationMillis': serializer.toJson<int?>(durationMillis),
    };
  }

  RecordingEntity copyWith({
    String? id,
    String? filePath,
    DateTime? startTime,
    Value<DateTime?> endTime = const Value.absent(),
    Value<int?> durationMillis = const Value.absent(),
  }) => RecordingEntity(
    id: id ?? this.id,
    filePath: filePath ?? this.filePath,
    startTime: startTime ?? this.startTime,
    endTime: endTime.present ? endTime.value : this.endTime,
    durationMillis: durationMillis.present
        ? durationMillis.value
        : this.durationMillis,
  );
  RecordingEntity copyWithCompanion(RecordingsTableCompanion data) {
    return RecordingEntity(
      id: data.id.present ? data.id.value : this.id,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      durationMillis: data.durationMillis.present
          ? data.durationMillis.value
          : this.durationMillis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordingEntity(')
          ..write('id: $id, ')
          ..write('filePath: $filePath, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('durationMillis: $durationMillis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, filePath, startTime, endTime, durationMillis);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordingEntity &&
          other.id == this.id &&
          other.filePath == this.filePath &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.durationMillis == this.durationMillis);
}

class RecordingsTableCompanion extends UpdateCompanion<RecordingEntity> {
  final Value<String> id;
  final Value<String> filePath;
  final Value<DateTime> startTime;
  final Value<DateTime?> endTime;
  final Value<int?> durationMillis;
  final Value<int> rowid;
  const RecordingsTableCompanion({
    this.id = const Value.absent(),
    this.filePath = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.durationMillis = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordingsTableCompanion.insert({
    required String id,
    required String filePath,
    required DateTime startTime,
    this.endTime = const Value.absent(),
    this.durationMillis = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       filePath = Value(filePath),
       startTime = Value(startTime);
  static Insertable<RecordingEntity> custom({
    Expression<String>? id,
    Expression<String>? filePath,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<int>? durationMillis,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (filePath != null) 'file_path': filePath,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (durationMillis != null) 'duration_millis': durationMillis,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordingsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? filePath,
    Value<DateTime>? startTime,
    Value<DateTime?>? endTime,
    Value<int?>? durationMillis,
    Value<int>? rowid,
  }) {
    return RecordingsTableCompanion(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMillis: durationMillis ?? this.durationMillis,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (durationMillis.present) {
      map['duration_millis'] = Variable<int>(durationMillis.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordingsTableCompanion(')
          ..write('id: $id, ')
          ..write('filePath: $filePath, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('durationMillis: $durationMillis, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnalysisResultsTableTable extends AnalysisResultsTable
    with TableInfo<$AnalysisResultsTableTable, AnalysisResultEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysisResultsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _recordingIdMeta = const VerificationMeta(
    'recordingId',
  );
  @override
  late final GeneratedColumn<String> recordingId = GeneratedColumn<String>(
    'recording_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recordings_table (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, recordingId, type, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analysis_results_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisResultEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recording_id')) {
      context.handle(
        _recordingIdMeta,
        recordingId.isAcceptableOrUnknown(
          data['recording_id']!,
          _recordingIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordingIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnalysisResultEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisResultEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recordingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recording_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $AnalysisResultsTableTable createAlias(String alias) {
    return $AnalysisResultsTableTable(attachedDatabase, alias);
  }
}

class AnalysisResultEntity extends DataClass
    implements Insertable<AnalysisResultEntity> {
  /// Unique identifier (auto-increment).
  final int id;

  /// Reference to the recording this analysis belongs to.
  final String recordingId;

  /// The type of analysis (as an enum string).
  final String type;

  /// The actual content of the analysis.
  final String content;
  const AnalysisResultEntity({
    required this.id,
    required this.recordingId,
    required this.type,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recording_id'] = Variable<String>(recordingId);
    map['type'] = Variable<String>(type);
    map['content'] = Variable<String>(content);
    return map;
  }

  AnalysisResultsTableCompanion toCompanion(bool nullToAbsent) {
    return AnalysisResultsTableCompanion(
      id: Value(id),
      recordingId: Value(recordingId),
      type: Value(type),
      content: Value(content),
    );
  }

  factory AnalysisResultEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisResultEntity(
      id: serializer.fromJson<int>(json['id']),
      recordingId: serializer.fromJson<String>(json['recordingId']),
      type: serializer.fromJson<String>(json['type']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recordingId': serializer.toJson<String>(recordingId),
      'type': serializer.toJson<String>(type),
      'content': serializer.toJson<String>(content),
    };
  }

  AnalysisResultEntity copyWith({
    int? id,
    String? recordingId,
    String? type,
    String? content,
  }) => AnalysisResultEntity(
    id: id ?? this.id,
    recordingId: recordingId ?? this.recordingId,
    type: type ?? this.type,
    content: content ?? this.content,
  );
  AnalysisResultEntity copyWithCompanion(AnalysisResultsTableCompanion data) {
    return AnalysisResultEntity(
      id: data.id.present ? data.id.value : this.id,
      recordingId: data.recordingId.present
          ? data.recordingId.value
          : this.recordingId,
      type: data.type.present ? data.type.value : this.type,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisResultEntity(')
          ..write('id: $id, ')
          ..write('recordingId: $recordingId, ')
          ..write('type: $type, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recordingId, type, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisResultEntity &&
          other.id == this.id &&
          other.recordingId == this.recordingId &&
          other.type == this.type &&
          other.content == this.content);
}

class AnalysisResultsTableCompanion
    extends UpdateCompanion<AnalysisResultEntity> {
  final Value<int> id;
  final Value<String> recordingId;
  final Value<String> type;
  final Value<String> content;
  const AnalysisResultsTableCompanion({
    this.id = const Value.absent(),
    this.recordingId = const Value.absent(),
    this.type = const Value.absent(),
    this.content = const Value.absent(),
  });
  AnalysisResultsTableCompanion.insert({
    this.id = const Value.absent(),
    required String recordingId,
    required String type,
    required String content,
  }) : recordingId = Value(recordingId),
       type = Value(type),
       content = Value(content);
  static Insertable<AnalysisResultEntity> custom({
    Expression<int>? id,
    Expression<String>? recordingId,
    Expression<String>? type,
    Expression<String>? content,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordingId != null) 'recording_id': recordingId,
      if (type != null) 'type': type,
      if (content != null) 'content': content,
    });
  }

  AnalysisResultsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? recordingId,
    Value<String>? type,
    Value<String>? content,
  }) {
    return AnalysisResultsTableCompanion(
      id: id ?? this.id,
      recordingId: recordingId ?? this.recordingId,
      type: type ?? this.type,
      content: content ?? this.content,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recordingId.present) {
      map['recording_id'] = Variable<String>(recordingId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisResultsTableCompanion(')
          ..write('id: $id, ')
          ..write('recordingId: $recordingId, ')
          ..write('type: $type, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RecordingsTableTable recordingsTable = $RecordingsTableTable(
    this,
  );
  late final $AnalysisResultsTableTable analysisResultsTable =
      $AnalysisResultsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    recordingsTable,
    analysisResultsTable,
  ];
}

typedef $$RecordingsTableTableCreateCompanionBuilder =
    RecordingsTableCompanion Function({
      required String id,
      required String filePath,
      required DateTime startTime,
      Value<DateTime?> endTime,
      Value<int?> durationMillis,
      Value<int> rowid,
    });
typedef $$RecordingsTableTableUpdateCompanionBuilder =
    RecordingsTableCompanion Function({
      Value<String> id,
      Value<String> filePath,
      Value<DateTime> startTime,
      Value<DateTime?> endTime,
      Value<int?> durationMillis,
      Value<int> rowid,
    });

final class $$RecordingsTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $RecordingsTableTable, RecordingEntity> {
  $$RecordingsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $AnalysisResultsTableTable,
    List<AnalysisResultEntity>
  >
  _analysisResultsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.analysisResultsTable,
        aliasName: $_aliasNameGenerator(
          db.recordingsTable.id,
          db.analysisResultsTable.recordingId,
        ),
      );

  $$AnalysisResultsTableTableProcessedTableManager
  get analysisResultsTableRefs {
    final manager = $$AnalysisResultsTableTableTableManager(
      $_db,
      $_db.analysisResultsTable,
    ).filter((f) => f.recordingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _analysisResultsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecordingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $RecordingsTableTable> {
  $$RecordingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMillis => $composableBuilder(
    column: $table.durationMillis,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> analysisResultsTableRefs(
    Expression<bool> Function($$AnalysisResultsTableTableFilterComposer f) f,
  ) {
    final $$AnalysisResultsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisResultsTable,
      getReferencedColumn: (t) => t.recordingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisResultsTableTableFilterComposer(
            $db: $db,
            $table: $db.analysisResultsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecordingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordingsTableTable> {
  $$RecordingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMillis => $composableBuilder(
    column: $table.durationMillis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordingsTableTable> {
  $$RecordingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<int> get durationMillis => $composableBuilder(
    column: $table.durationMillis,
    builder: (column) => column,
  );

  Expression<T> analysisResultsTableRefs<T extends Object>(
    Expression<T> Function($$AnalysisResultsTableTableAnnotationComposer a) f,
  ) {
    final $$AnalysisResultsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.analysisResultsTable,
          getReferencedColumn: (t) => t.recordingId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AnalysisResultsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.analysisResultsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RecordingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordingsTableTable,
          RecordingEntity,
          $$RecordingsTableTableFilterComposer,
          $$RecordingsTableTableOrderingComposer,
          $$RecordingsTableTableAnnotationComposer,
          $$RecordingsTableTableCreateCompanionBuilder,
          $$RecordingsTableTableUpdateCompanionBuilder,
          (RecordingEntity, $$RecordingsTableTableReferences),
          RecordingEntity,
          PrefetchHooks Function({bool analysisResultsTableRefs})
        > {
  $$RecordingsTableTableTableManager(
    _$AppDatabase db,
    $RecordingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime?> endTime = const Value.absent(),
                Value<int?> durationMillis = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingsTableCompanion(
                id: id,
                filePath: filePath,
                startTime: startTime,
                endTime: endTime,
                durationMillis: durationMillis,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String filePath,
                required DateTime startTime,
                Value<DateTime?> endTime = const Value.absent(),
                Value<int?> durationMillis = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingsTableCompanion.insert(
                id: id,
                filePath: filePath,
                startTime: startTime,
                endTime: endTime,
                durationMillis: durationMillis,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RecordingsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({analysisResultsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (analysisResultsTableRefs) db.analysisResultsTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (analysisResultsTableRefs)
                    await $_getPrefetchedData<
                      RecordingEntity,
                      $RecordingsTableTable,
                      AnalysisResultEntity
                    >(
                      currentTable: table,
                      referencedTable: $$RecordingsTableTableReferences
                          ._analysisResultsTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RecordingsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).analysisResultsTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.recordingId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RecordingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordingsTableTable,
      RecordingEntity,
      $$RecordingsTableTableFilterComposer,
      $$RecordingsTableTableOrderingComposer,
      $$RecordingsTableTableAnnotationComposer,
      $$RecordingsTableTableCreateCompanionBuilder,
      $$RecordingsTableTableUpdateCompanionBuilder,
      (RecordingEntity, $$RecordingsTableTableReferences),
      RecordingEntity,
      PrefetchHooks Function({bool analysisResultsTableRefs})
    >;
typedef $$AnalysisResultsTableTableCreateCompanionBuilder =
    AnalysisResultsTableCompanion Function({
      Value<int> id,
      required String recordingId,
      required String type,
      required String content,
    });
typedef $$AnalysisResultsTableTableUpdateCompanionBuilder =
    AnalysisResultsTableCompanion Function({
      Value<int> id,
      Value<String> recordingId,
      Value<String> type,
      Value<String> content,
    });

final class $$AnalysisResultsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AnalysisResultsTableTable,
          AnalysisResultEntity
        > {
  $$AnalysisResultsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecordingsTableTable _recordingIdTable(_$AppDatabase db) =>
      db.recordingsTable.createAlias(
        $_aliasNameGenerator(
          db.analysisResultsTable.recordingId,
          db.recordingsTable.id,
        ),
      );

  $$RecordingsTableTableProcessedTableManager get recordingId {
    final $_column = $_itemColumn<String>('recording_id')!;

    final manager = $$RecordingsTableTableTableManager(
      $_db,
      $_db.recordingsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnalysisResultsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTableTable> {
  $$AnalysisResultsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  $$RecordingsTableTableFilterComposer get recordingId {
    final $$RecordingsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordingsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableTableFilterComposer(
            $db: $db,
            $table: $db.recordingsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisResultsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTableTable> {
  $$AnalysisResultsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecordingsTableTableOrderingComposer get recordingId {
    final $$RecordingsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordingsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableTableOrderingComposer(
            $db: $db,
            $table: $db.recordingsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisResultsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysisResultsTableTable> {
  $$AnalysisResultsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  $$RecordingsTableTableAnnotationComposer get recordingId {
    final $$RecordingsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.recordingsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordingsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.recordingsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisResultsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysisResultsTableTable,
          AnalysisResultEntity,
          $$AnalysisResultsTableTableFilterComposer,
          $$AnalysisResultsTableTableOrderingComposer,
          $$AnalysisResultsTableTableAnnotationComposer,
          $$AnalysisResultsTableTableCreateCompanionBuilder,
          $$AnalysisResultsTableTableUpdateCompanionBuilder,
          (AnalysisResultEntity, $$AnalysisResultsTableTableReferences),
          AnalysisResultEntity,
          PrefetchHooks Function({bool recordingId})
        > {
  $$AnalysisResultsTableTableTableManager(
    _$AppDatabase db,
    $AnalysisResultsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalysisResultsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalysisResultsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AnalysisResultsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> recordingId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> content = const Value.absent(),
              }) => AnalysisResultsTableCompanion(
                id: id,
                recordingId: recordingId,
                type: type,
                content: content,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String recordingId,
                required String type,
                required String content,
              }) => AnalysisResultsTableCompanion.insert(
                id: id,
                recordingId: recordingId,
                type: type,
                content: content,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AnalysisResultsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (recordingId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.recordingId,
                                referencedTable:
                                    $$AnalysisResultsTableTableReferences
                                        ._recordingIdTable(db),
                                referencedColumn:
                                    $$AnalysisResultsTableTableReferences
                                        ._recordingIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnalysisResultsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysisResultsTableTable,
      AnalysisResultEntity,
      $$AnalysisResultsTableTableFilterComposer,
      $$AnalysisResultsTableTableOrderingComposer,
      $$AnalysisResultsTableTableAnnotationComposer,
      $$AnalysisResultsTableTableCreateCompanionBuilder,
      $$AnalysisResultsTableTableUpdateCompanionBuilder,
      (AnalysisResultEntity, $$AnalysisResultsTableTableReferences),
      AnalysisResultEntity,
      PrefetchHooks Function({bool recordingId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RecordingsTableTableTableManager get recordingsTable =>
      $$RecordingsTableTableTableManager(_db, _db.recordingsTable);
  $$AnalysisResultsTableTableTableManager get analysisResultsTable =>
      $$AnalysisResultsTableTableTableManager(_db, _db.analysisResultsTable);
}
