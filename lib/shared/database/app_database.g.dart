// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TripRecordsTable extends TripRecords
    with TableInfo<$TripRecordsTable, TripRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMsMeta = const VerificationMeta(
    'endedAtMs',
  );
  @override
  late final GeneratedColumn<int> endedAtMs = GeneratedColumn<int>(
    'ended_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedMsMeta = const VerificationMeta(
    'pausedMs',
  );
  @override
  late final GeneratedColumn<int> pausedMs = GeneratedColumn<int>(
    'paused_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interruptReasonMeta = const VerificationMeta(
    'interruptReason',
  );
  @override
  late final GeneratedColumn<String> interruptReason = GeneratedColumn<String>(
    'interrupt_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeqMeta = const VerificationMeta(
    'lastSeq',
  );
  @override
  late final GeneratedColumn<int> lastSeq = GeneratedColumn<int>(
    'last_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncedSeqMeta = const VerificationMeta(
    'syncedSeq',
  );
  @override
  late final GeneratedColumn<int> syncedSeq = GeneratedColumn<int>(
    'synced_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _metaVersionMeta = const VerificationMeta(
    'metaVersion',
  );
  @override
  late final GeneratedColumn<int> metaVersion = GeneratedColumn<int>(
    'meta_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncedMetaVersionMeta = const VerificationMeta(
    'syncedMetaVersion',
  );
  @override
  late final GeneratedColumn<int> syncedMetaVersion = GeneratedColumn<int>(
    'synced_meta_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _journalDeletedMeta = const VerificationMeta(
    'journalDeleted',
  );
  @override
  late final GeneratedColumn<bool> journalDeleted = GeneratedColumn<bool>(
    'journal_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("journal_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAtMs,
    endedAtMs,
    pausedMs,
    status,
    interruptReason,
    distanceM,
    lastSeq,
    syncedSeq,
    metaVersion,
    syncedMetaVersion,
    ownerId,
    journalDeleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trips';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMsMeta);
    }
    if (data.containsKey('ended_at_ms')) {
      context.handle(
        _endedAtMsMeta,
        endedAtMs.isAcceptableOrUnknown(data['ended_at_ms']!, _endedAtMsMeta),
      );
    }
    if (data.containsKey('paused_ms')) {
      context.handle(
        _pausedMsMeta,
        pausedMs.isAcceptableOrUnknown(data['paused_ms']!, _pausedMsMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('interrupt_reason')) {
      context.handle(
        _interruptReasonMeta,
        interruptReason.isAcceptableOrUnknown(
          data['interrupt_reason']!,
          _interruptReasonMeta,
        ),
      );
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('last_seq')) {
      context.handle(
        _lastSeqMeta,
        lastSeq.isAcceptableOrUnknown(data['last_seq']!, _lastSeqMeta),
      );
    }
    if (data.containsKey('synced_seq')) {
      context.handle(
        _syncedSeqMeta,
        syncedSeq.isAcceptableOrUnknown(data['synced_seq']!, _syncedSeqMeta),
      );
    }
    if (data.containsKey('meta_version')) {
      context.handle(
        _metaVersionMeta,
        metaVersion.isAcceptableOrUnknown(
          data['meta_version']!,
          _metaVersionMeta,
        ),
      );
    }
    if (data.containsKey('synced_meta_version')) {
      context.handle(
        _syncedMetaVersionMeta,
        syncedMetaVersion.isAcceptableOrUnknown(
          data['synced_meta_version']!,
          _syncedMetaVersionMeta,
        ),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('journal_deleted')) {
      context.handle(
        _journalDeletedMeta,
        journalDeleted.isAcceptableOrUnknown(
          data['journal_deleted']!,
          _journalDeletedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      endedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_ms'],
      ),
      pausedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_ms'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      interruptReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interrupt_reason'],
      ),
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      ),
      lastSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seq'],
      )!,
      syncedSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_seq'],
      )!,
      metaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meta_version'],
      )!,
      syncedMetaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_meta_version'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      journalDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}journal_deleted'],
      )!,
    );
  }

  @override
  $TripRecordsTable createAlias(String alias) {
    return $TripRecordsTable(attachedDatabase, alias);
  }
}

class TripRow extends DataClass implements Insertable<TripRow> {
  /// Id do native tạo (UUID) – cũng là id trên server.
  final String id;
  final int startedAtMs;

  /// Kết thúc: giờ kết thúc. Đang gián đoạn: giờ dừng ghi (ghi tiếp → xoá);
  /// kết thúc lúc còn gián đoạn → giữ giá trị này làm giờ kết thúc.
  final int? endedAtMs;

  /// Tổng thời gian không ghi (app bị tắt / gián đoạn rồi ghi tiếp). Thời lượng
  /// chuyến = `endedAtMs − startedAtMs − pausedMs`.
  final int pausedMs;

  /// `recording` / `interrupted` / `finished`.
  final String status;
  final String? interruptReason;
  final double? distanceM;

  /// seq lớn nhất đã nhập từ journal.
  final int lastSeq;

  /// seq server xác nhận có đủ (liền mạch từ 1) – gửi tiếp từ `syncedSeq + 1`.
  final int syncedSeq;

  /// Tăng mỗi lần thông tin chuyến đổi. Gửi xong ghi lại bản đã gửi: đổi trong
  /// lúc đang gửi vẫn còn chênh → gửi lại, không mất cập nhật.
  final int metaVersion;
  final int syncedMetaVersion;

  /// Id người dùng ghi chuyến (lúc tạo hàng). `null`: hàng có từ trước khi có
  /// cột này, hoặc ghi khi chưa đăng nhập → người đăng nhập kế tiếp nhận.
  /// Chỉ gửi / hiện chuyến của người đang đăng nhập.
  final String? ownerId;

  /// Journal native đã xoá (đã nhập đủ, chuyến đã kết thúc).
  final bool journalDeleted;
  const TripRow({
    required this.id,
    required this.startedAtMs,
    this.endedAtMs,
    required this.pausedMs,
    required this.status,
    this.interruptReason,
    this.distanceM,
    required this.lastSeq,
    required this.syncedSeq,
    required this.metaVersion,
    required this.syncedMetaVersion,
    this.ownerId,
    required this.journalDeleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at_ms'] = Variable<int>(startedAtMs);
    if (!nullToAbsent || endedAtMs != null) {
      map['ended_at_ms'] = Variable<int>(endedAtMs);
    }
    map['paused_ms'] = Variable<int>(pausedMs);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || interruptReason != null) {
      map['interrupt_reason'] = Variable<String>(interruptReason);
    }
    if (!nullToAbsent || distanceM != null) {
      map['distance_m'] = Variable<double>(distanceM);
    }
    map['last_seq'] = Variable<int>(lastSeq);
    map['synced_seq'] = Variable<int>(syncedSeq);
    map['meta_version'] = Variable<int>(metaVersion);
    map['synced_meta_version'] = Variable<int>(syncedMetaVersion);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['journal_deleted'] = Variable<bool>(journalDeleted);
    return map;
  }

  TripRecordsCompanion toCompanion(bool nullToAbsent) {
    return TripRecordsCompanion(
      id: Value(id),
      startedAtMs: Value(startedAtMs),
      endedAtMs: endedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAtMs),
      pausedMs: Value(pausedMs),
      status: Value(status),
      interruptReason: interruptReason == null && nullToAbsent
          ? const Value.absent()
          : Value(interruptReason),
      distanceM: distanceM == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceM),
      lastSeq: Value(lastSeq),
      syncedSeq: Value(syncedSeq),
      metaVersion: Value(metaVersion),
      syncedMetaVersion: Value(syncedMetaVersion),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      journalDeleted: Value(journalDeleted),
    );
  }

  factory TripRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripRow(
      id: serializer.fromJson<String>(json['id']),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      endedAtMs: serializer.fromJson<int?>(json['endedAtMs']),
      pausedMs: serializer.fromJson<int>(json['pausedMs']),
      status: serializer.fromJson<String>(json['status']),
      interruptReason: serializer.fromJson<String?>(json['interruptReason']),
      distanceM: serializer.fromJson<double?>(json['distanceM']),
      lastSeq: serializer.fromJson<int>(json['lastSeq']),
      syncedSeq: serializer.fromJson<int>(json['syncedSeq']),
      metaVersion: serializer.fromJson<int>(json['metaVersion']),
      syncedMetaVersion: serializer.fromJson<int>(json['syncedMetaVersion']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      journalDeleted: serializer.fromJson<bool>(json['journalDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'endedAtMs': serializer.toJson<int?>(endedAtMs),
      'pausedMs': serializer.toJson<int>(pausedMs),
      'status': serializer.toJson<String>(status),
      'interruptReason': serializer.toJson<String?>(interruptReason),
      'distanceM': serializer.toJson<double?>(distanceM),
      'lastSeq': serializer.toJson<int>(lastSeq),
      'syncedSeq': serializer.toJson<int>(syncedSeq),
      'metaVersion': serializer.toJson<int>(metaVersion),
      'syncedMetaVersion': serializer.toJson<int>(syncedMetaVersion),
      'ownerId': serializer.toJson<String?>(ownerId),
      'journalDeleted': serializer.toJson<bool>(journalDeleted),
    };
  }

  TripRow copyWith({
    String? id,
    int? startedAtMs,
    Value<int?> endedAtMs = const Value.absent(),
    int? pausedMs,
    String? status,
    Value<String?> interruptReason = const Value.absent(),
    Value<double?> distanceM = const Value.absent(),
    int? lastSeq,
    int? syncedSeq,
    int? metaVersion,
    int? syncedMetaVersion,
    Value<String?> ownerId = const Value.absent(),
    bool? journalDeleted,
  }) => TripRow(
    id: id ?? this.id,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    endedAtMs: endedAtMs.present ? endedAtMs.value : this.endedAtMs,
    pausedMs: pausedMs ?? this.pausedMs,
    status: status ?? this.status,
    interruptReason: interruptReason.present
        ? interruptReason.value
        : this.interruptReason,
    distanceM: distanceM.present ? distanceM.value : this.distanceM,
    lastSeq: lastSeq ?? this.lastSeq,
    syncedSeq: syncedSeq ?? this.syncedSeq,
    metaVersion: metaVersion ?? this.metaVersion,
    syncedMetaVersion: syncedMetaVersion ?? this.syncedMetaVersion,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    journalDeleted: journalDeleted ?? this.journalDeleted,
  );
  TripRow copyWithCompanion(TripRecordsCompanion data) {
    return TripRow(
      id: data.id.present ? data.id.value : this.id,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      endedAtMs: data.endedAtMs.present ? data.endedAtMs.value : this.endedAtMs,
      pausedMs: data.pausedMs.present ? data.pausedMs.value : this.pausedMs,
      status: data.status.present ? data.status.value : this.status,
      interruptReason: data.interruptReason.present
          ? data.interruptReason.value
          : this.interruptReason,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      lastSeq: data.lastSeq.present ? data.lastSeq.value : this.lastSeq,
      syncedSeq: data.syncedSeq.present ? data.syncedSeq.value : this.syncedSeq,
      metaVersion: data.metaVersion.present
          ? data.metaVersion.value
          : this.metaVersion,
      syncedMetaVersion: data.syncedMetaVersion.present
          ? data.syncedMetaVersion.value
          : this.syncedMetaVersion,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      journalDeleted: data.journalDeleted.present
          ? data.journalDeleted.value
          : this.journalDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripRow(')
          ..write('id: $id, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('endedAtMs: $endedAtMs, ')
          ..write('pausedMs: $pausedMs, ')
          ..write('status: $status, ')
          ..write('interruptReason: $interruptReason, ')
          ..write('distanceM: $distanceM, ')
          ..write('lastSeq: $lastSeq, ')
          ..write('syncedSeq: $syncedSeq, ')
          ..write('metaVersion: $metaVersion, ')
          ..write('syncedMetaVersion: $syncedMetaVersion, ')
          ..write('ownerId: $ownerId, ')
          ..write('journalDeleted: $journalDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAtMs,
    endedAtMs,
    pausedMs,
    status,
    interruptReason,
    distanceM,
    lastSeq,
    syncedSeq,
    metaVersion,
    syncedMetaVersion,
    ownerId,
    journalDeleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripRow &&
          other.id == this.id &&
          other.startedAtMs == this.startedAtMs &&
          other.endedAtMs == this.endedAtMs &&
          other.pausedMs == this.pausedMs &&
          other.status == this.status &&
          other.interruptReason == this.interruptReason &&
          other.distanceM == this.distanceM &&
          other.lastSeq == this.lastSeq &&
          other.syncedSeq == this.syncedSeq &&
          other.metaVersion == this.metaVersion &&
          other.syncedMetaVersion == this.syncedMetaVersion &&
          other.ownerId == this.ownerId &&
          other.journalDeleted == this.journalDeleted);
}

class TripRecordsCompanion extends UpdateCompanion<TripRow> {
  final Value<String> id;
  final Value<int> startedAtMs;
  final Value<int?> endedAtMs;
  final Value<int> pausedMs;
  final Value<String> status;
  final Value<String?> interruptReason;
  final Value<double?> distanceM;
  final Value<int> lastSeq;
  final Value<int> syncedSeq;
  final Value<int> metaVersion;
  final Value<int> syncedMetaVersion;
  final Value<String?> ownerId;
  final Value<bool> journalDeleted;
  final Value<int> rowid;
  const TripRecordsCompanion({
    this.id = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.endedAtMs = const Value.absent(),
    this.pausedMs = const Value.absent(),
    this.status = const Value.absent(),
    this.interruptReason = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.lastSeq = const Value.absent(),
    this.syncedSeq = const Value.absent(),
    this.metaVersion = const Value.absent(),
    this.syncedMetaVersion = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.journalDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripRecordsCompanion.insert({
    required String id,
    required int startedAtMs,
    this.endedAtMs = const Value.absent(),
    this.pausedMs = const Value.absent(),
    required String status,
    this.interruptReason = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.lastSeq = const Value.absent(),
    this.syncedSeq = const Value.absent(),
    this.metaVersion = const Value.absent(),
    this.syncedMetaVersion = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.journalDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAtMs = Value(startedAtMs),
       status = Value(status);
  static Insertable<TripRow> custom({
    Expression<String>? id,
    Expression<int>? startedAtMs,
    Expression<int>? endedAtMs,
    Expression<int>? pausedMs,
    Expression<String>? status,
    Expression<String>? interruptReason,
    Expression<double>? distanceM,
    Expression<int>? lastSeq,
    Expression<int>? syncedSeq,
    Expression<int>? metaVersion,
    Expression<int>? syncedMetaVersion,
    Expression<String>? ownerId,
    Expression<bool>? journalDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (endedAtMs != null) 'ended_at_ms': endedAtMs,
      if (pausedMs != null) 'paused_ms': pausedMs,
      if (status != null) 'status': status,
      if (interruptReason != null) 'interrupt_reason': interruptReason,
      if (distanceM != null) 'distance_m': distanceM,
      if (lastSeq != null) 'last_seq': lastSeq,
      if (syncedSeq != null) 'synced_seq': syncedSeq,
      if (metaVersion != null) 'meta_version': metaVersion,
      if (syncedMetaVersion != null) 'synced_meta_version': syncedMetaVersion,
      if (ownerId != null) 'owner_id': ownerId,
      if (journalDeleted != null) 'journal_deleted': journalDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripRecordsCompanion copyWith({
    Value<String>? id,
    Value<int>? startedAtMs,
    Value<int?>? endedAtMs,
    Value<int>? pausedMs,
    Value<String>? status,
    Value<String?>? interruptReason,
    Value<double?>? distanceM,
    Value<int>? lastSeq,
    Value<int>? syncedSeq,
    Value<int>? metaVersion,
    Value<int>? syncedMetaVersion,
    Value<String?>? ownerId,
    Value<bool>? journalDeleted,
    Value<int>? rowid,
  }) {
    return TripRecordsCompanion(
      id: id ?? this.id,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      endedAtMs: endedAtMs ?? this.endedAtMs,
      pausedMs: pausedMs ?? this.pausedMs,
      status: status ?? this.status,
      interruptReason: interruptReason ?? this.interruptReason,
      distanceM: distanceM ?? this.distanceM,
      lastSeq: lastSeq ?? this.lastSeq,
      syncedSeq: syncedSeq ?? this.syncedSeq,
      metaVersion: metaVersion ?? this.metaVersion,
      syncedMetaVersion: syncedMetaVersion ?? this.syncedMetaVersion,
      ownerId: ownerId ?? this.ownerId,
      journalDeleted: journalDeleted ?? this.journalDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (endedAtMs.present) {
      map['ended_at_ms'] = Variable<int>(endedAtMs.value);
    }
    if (pausedMs.present) {
      map['paused_ms'] = Variable<int>(pausedMs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (interruptReason.present) {
      map['interrupt_reason'] = Variable<String>(interruptReason.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (lastSeq.present) {
      map['last_seq'] = Variable<int>(lastSeq.value);
    }
    if (syncedSeq.present) {
      map['synced_seq'] = Variable<int>(syncedSeq.value);
    }
    if (metaVersion.present) {
      map['meta_version'] = Variable<int>(metaVersion.value);
    }
    if (syncedMetaVersion.present) {
      map['synced_meta_version'] = Variable<int>(syncedMetaVersion.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (journalDeleted.present) {
      map['journal_deleted'] = Variable<bool>(journalDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripRecordsCompanion(')
          ..write('id: $id, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('endedAtMs: $endedAtMs, ')
          ..write('pausedMs: $pausedMs, ')
          ..write('status: $status, ')
          ..write('interruptReason: $interruptReason, ')
          ..write('distanceM: $distanceM, ')
          ..write('lastSeq: $lastSeq, ')
          ..write('syncedSeq: $syncedSeq, ')
          ..write('metaVersion: $metaVersion, ')
          ..write('syncedMetaVersion: $syncedMetaVersion, ')
          ..write('ownerId: $ownerId, ')
          ..write('journalDeleted: $journalDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripPointsTable extends TripPoints
    with TableInfo<$TripPointsTable, TripPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMsMeta = const VerificationMeta(
    'recordedAtMs',
  );
  @override
  late final GeneratedColumn<int> recordedAtMs = GeneratedColumn<int>(
    'recorded_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedMpsMeta = const VerificationMeta(
    'speedMps',
  );
  @override
  late final GeneratedColumn<double> speedMps = GeneratedColumn<double>(
    'speed_mps',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headingDegMeta = const VerificationMeta(
    'headingDeg',
  );
  @override
  late final GeneratedColumn<double> headingDeg = GeneratedColumn<double>(
    'heading_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tripId,
    seq,
    lat,
    lng,
    recordedAtMs,
    speedMps,
    headingDeg,
    accuracyM,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('recorded_at_ms')) {
      context.handle(
        _recordedAtMsMeta,
        recordedAtMs.isAcceptableOrUnknown(
          data['recorded_at_ms']!,
          _recordedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMsMeta);
    }
    if (data.containsKey('speed_mps')) {
      context.handle(
        _speedMpsMeta,
        speedMps.isAcceptableOrUnknown(data['speed_mps']!, _speedMpsMeta),
      );
    }
    if (data.containsKey('heading_deg')) {
      context.handle(
        _headingDegMeta,
        headingDeg.isAcceptableOrUnknown(data['heading_deg']!, _headingDegMeta),
      );
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tripId, seq};
  @override
  TripPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripPointRow(
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      recordedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at_ms'],
      )!,
      speedMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_mps'],
      ),
      headingDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}heading_deg'],
      ),
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      ),
    );
  }

  @override
  $TripPointsTable createAlias(String alias) {
    return $TripPointsTable(attachedDatabase, alias);
  }
}

class TripPointRow extends DataClass implements Insertable<TripPointRow> {
  final String tripId;
  final int seq;
  final double lat;
  final double lng;

  /// Giờ GPS (ms, UTC).
  final int recordedAtMs;
  final double? speedMps;
  final double? headingDeg;
  final double? accuracyM;
  const TripPointRow({
    required this.tripId,
    required this.seq,
    required this.lat,
    required this.lng,
    required this.recordedAtMs,
    this.speedMps,
    this.headingDeg,
    this.accuracyM,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['trip_id'] = Variable<String>(tripId);
    map['seq'] = Variable<int>(seq);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    map['recorded_at_ms'] = Variable<int>(recordedAtMs);
    if (!nullToAbsent || speedMps != null) {
      map['speed_mps'] = Variable<double>(speedMps);
    }
    if (!nullToAbsent || headingDeg != null) {
      map['heading_deg'] = Variable<double>(headingDeg);
    }
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    return map;
  }

  TripPointsCompanion toCompanion(bool nullToAbsent) {
    return TripPointsCompanion(
      tripId: Value(tripId),
      seq: Value(seq),
      lat: Value(lat),
      lng: Value(lng),
      recordedAtMs: Value(recordedAtMs),
      speedMps: speedMps == null && nullToAbsent
          ? const Value.absent()
          : Value(speedMps),
      headingDeg: headingDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(headingDeg),
      accuracyM: accuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyM),
    );
  }

  factory TripPointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripPointRow(
      tripId: serializer.fromJson<String>(json['tripId']),
      seq: serializer.fromJson<int>(json['seq']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      recordedAtMs: serializer.fromJson<int>(json['recordedAtMs']),
      speedMps: serializer.fromJson<double?>(json['speedMps']),
      headingDeg: serializer.fromJson<double?>(json['headingDeg']),
      accuracyM: serializer.fromJson<double?>(json['accuracyM']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tripId': serializer.toJson<String>(tripId),
      'seq': serializer.toJson<int>(seq),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'recordedAtMs': serializer.toJson<int>(recordedAtMs),
      'speedMps': serializer.toJson<double?>(speedMps),
      'headingDeg': serializer.toJson<double?>(headingDeg),
      'accuracyM': serializer.toJson<double?>(accuracyM),
    };
  }

  TripPointRow copyWith({
    String? tripId,
    int? seq,
    double? lat,
    double? lng,
    int? recordedAtMs,
    Value<double?> speedMps = const Value.absent(),
    Value<double?> headingDeg = const Value.absent(),
    Value<double?> accuracyM = const Value.absent(),
  }) => TripPointRow(
    tripId: tripId ?? this.tripId,
    seq: seq ?? this.seq,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    recordedAtMs: recordedAtMs ?? this.recordedAtMs,
    speedMps: speedMps.present ? speedMps.value : this.speedMps,
    headingDeg: headingDeg.present ? headingDeg.value : this.headingDeg,
    accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
  );
  TripPointRow copyWithCompanion(TripPointsCompanion data) {
    return TripPointRow(
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      seq: data.seq.present ? data.seq.value : this.seq,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      recordedAtMs: data.recordedAtMs.present
          ? data.recordedAtMs.value
          : this.recordedAtMs,
      speedMps: data.speedMps.present ? data.speedMps.value : this.speedMps,
      headingDeg: data.headingDeg.present
          ? data.headingDeg.value
          : this.headingDeg,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripPointRow(')
          ..write('tripId: $tripId, ')
          ..write('seq: $seq, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('recordedAtMs: $recordedAtMs, ')
          ..write('speedMps: $speedMps, ')
          ..write('headingDeg: $headingDeg, ')
          ..write('accuracyM: $accuracyM')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tripId,
    seq,
    lat,
    lng,
    recordedAtMs,
    speedMps,
    headingDeg,
    accuracyM,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripPointRow &&
          other.tripId == this.tripId &&
          other.seq == this.seq &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.recordedAtMs == this.recordedAtMs &&
          other.speedMps == this.speedMps &&
          other.headingDeg == this.headingDeg &&
          other.accuracyM == this.accuracyM);
}

class TripPointsCompanion extends UpdateCompanion<TripPointRow> {
  final Value<String> tripId;
  final Value<int> seq;
  final Value<double> lat;
  final Value<double> lng;
  final Value<int> recordedAtMs;
  final Value<double?> speedMps;
  final Value<double?> headingDeg;
  final Value<double?> accuracyM;
  final Value<int> rowid;
  const TripPointsCompanion({
    this.tripId = const Value.absent(),
    this.seq = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.recordedAtMs = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.headingDeg = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripPointsCompanion.insert({
    required String tripId,
    required int seq,
    required double lat,
    required double lng,
    required int recordedAtMs,
    this.speedMps = const Value.absent(),
    this.headingDeg = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tripId = Value(tripId),
       seq = Value(seq),
       lat = Value(lat),
       lng = Value(lng),
       recordedAtMs = Value(recordedAtMs);
  static Insertable<TripPointRow> custom({
    Expression<String>? tripId,
    Expression<int>? seq,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? recordedAtMs,
    Expression<double>? speedMps,
    Expression<double>? headingDeg,
    Expression<double>? accuracyM,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tripId != null) 'trip_id': tripId,
      if (seq != null) 'seq': seq,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (recordedAtMs != null) 'recorded_at_ms': recordedAtMs,
      if (speedMps != null) 'speed_mps': speedMps,
      if (headingDeg != null) 'heading_deg': headingDeg,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripPointsCompanion copyWith({
    Value<String>? tripId,
    Value<int>? seq,
    Value<double>? lat,
    Value<double>? lng,
    Value<int>? recordedAtMs,
    Value<double?>? speedMps,
    Value<double?>? headingDeg,
    Value<double?>? accuracyM,
    Value<int>? rowid,
  }) {
    return TripPointsCompanion(
      tripId: tripId ?? this.tripId,
      seq: seq ?? this.seq,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      recordedAtMs: recordedAtMs ?? this.recordedAtMs,
      speedMps: speedMps ?? this.speedMps,
      headingDeg: headingDeg ?? this.headingDeg,
      accuracyM: accuracyM ?? this.accuracyM,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (recordedAtMs.present) {
      map['recorded_at_ms'] = Variable<int>(recordedAtMs.value);
    }
    if (speedMps.present) {
      map['speed_mps'] = Variable<double>(speedMps.value);
    }
    if (headingDeg.present) {
      map['heading_deg'] = Variable<double>(headingDeg.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripPointsCompanion(')
          ..write('tripId: $tripId, ')
          ..write('seq: $seq, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('recordedAtMs: $recordedAtMs, ')
          ..write('speedMps: $speedMps, ')
          ..write('headingDeg: $headingDeg, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncJobsTable extends SyncJobs
    with TableInfo<$SyncJobsTable, SyncJobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMsMeta = const VerificationMeta(
    'nextAttemptAtMs',
  );
  @override
  late final GeneratedColumn<int> nextAttemptAtMs = GeneratedColumn<int>(
    'next_attempt_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failedMeta = const VerificationMeta('failed');
  @override
  late final GeneratedColumn<bool> failed = GeneratedColumn<bool>(
    'failed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("failed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    attempts,
    nextAttemptAtMs,
    lastError,
    failed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncJobRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_attempt_at_ms')) {
      context.handle(
        _nextAttemptAtMsMeta,
        nextAttemptAtMs.isAcceptableOrUnknown(
          data['next_attempt_at_ms']!,
          _nextAttemptAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('failed')) {
      context.handle(
        _failedMeta,
        failed.isAcceptableOrUnknown(data['failed']!, _failedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncJobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncJobRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_attempt_at_ms'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      failed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}failed'],
      )!,
    );
  }

  @override
  $SyncJobsTable createAlias(String alias) {
    return $SyncJobsTable(attachedDatabase, alias);
  }
}

class SyncJobRow extends DataClass implements Insertable<SyncJobRow> {
  /// `<loại>:<id>`, vd `trip:7f3c…`.
  final String key;
  final int attempts;
  final int nextAttemptAtMs;
  final String? lastError;

  /// Lỗi không thử lại được (4xx): dừng tới khi người dùng bấm thử lại.
  final bool failed;
  const SyncJobRow({
    required this.key,
    required this.attempts,
    required this.nextAttemptAtMs,
    this.lastError,
    required this.failed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['attempts'] = Variable<int>(attempts);
    map['next_attempt_at_ms'] = Variable<int>(nextAttemptAtMs);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['failed'] = Variable<bool>(failed);
    return map;
  }

  SyncJobsCompanion toCompanion(bool nullToAbsent) {
    return SyncJobsCompanion(
      key: Value(key),
      attempts: Value(attempts),
      nextAttemptAtMs: Value(nextAttemptAtMs),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      failed: Value(failed),
    );
  }

  factory SyncJobRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncJobRow(
      key: serializer.fromJson<String>(json['key']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAtMs: serializer.fromJson<int>(json['nextAttemptAtMs']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      failed: serializer.fromJson<bool>(json['failed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAtMs': serializer.toJson<int>(nextAttemptAtMs),
      'lastError': serializer.toJson<String?>(lastError),
      'failed': serializer.toJson<bool>(failed),
    };
  }

  SyncJobRow copyWith({
    String? key,
    int? attempts,
    int? nextAttemptAtMs,
    Value<String?> lastError = const Value.absent(),
    bool? failed,
  }) => SyncJobRow(
    key: key ?? this.key,
    attempts: attempts ?? this.attempts,
    nextAttemptAtMs: nextAttemptAtMs ?? this.nextAttemptAtMs,
    lastError: lastError.present ? lastError.value : this.lastError,
    failed: failed ?? this.failed,
  );
  SyncJobRow copyWithCompanion(SyncJobsCompanion data) {
    return SyncJobRow(
      key: data.key.present ? data.key.value : this.key,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAtMs: data.nextAttemptAtMs.present
          ? data.nextAttemptAtMs.value
          : this.nextAttemptAtMs,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      failed: data.failed.present ? data.failed.value : this.failed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncJobRow(')
          ..write('key: $key, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAtMs: $nextAttemptAtMs, ')
          ..write('lastError: $lastError, ')
          ..write('failed: $failed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(key, attempts, nextAttemptAtMs, lastError, failed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncJobRow &&
          other.key == this.key &&
          other.attempts == this.attempts &&
          other.nextAttemptAtMs == this.nextAttemptAtMs &&
          other.lastError == this.lastError &&
          other.failed == this.failed);
}

class SyncJobsCompanion extends UpdateCompanion<SyncJobRow> {
  final Value<String> key;
  final Value<int> attempts;
  final Value<int> nextAttemptAtMs;
  final Value<String?> lastError;
  final Value<bool> failed;
  final Value<int> rowid;
  const SyncJobsCompanion({
    this.key = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAtMs = const Value.absent(),
    this.lastError = const Value.absent(),
    this.failed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncJobsCompanion.insert({
    required String key,
    this.attempts = const Value.absent(),
    this.nextAttemptAtMs = const Value.absent(),
    this.lastError = const Value.absent(),
    this.failed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<SyncJobRow> custom({
    Expression<String>? key,
    Expression<int>? attempts,
    Expression<int>? nextAttemptAtMs,
    Expression<String>? lastError,
    Expression<bool>? failed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAtMs != null) 'next_attempt_at_ms': nextAttemptAtMs,
      if (lastError != null) 'last_error': lastError,
      if (failed != null) 'failed': failed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncJobsCompanion copyWith({
    Value<String>? key,
    Value<int>? attempts,
    Value<int>? nextAttemptAtMs,
    Value<String?>? lastError,
    Value<bool>? failed,
    Value<int>? rowid,
  }) {
    return SyncJobsCompanion(
      key: key ?? this.key,
      attempts: attempts ?? this.attempts,
      nextAttemptAtMs: nextAttemptAtMs ?? this.nextAttemptAtMs,
      lastError: lastError ?? this.lastError,
      failed: failed ?? this.failed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAtMs.present) {
      map['next_attempt_at_ms'] = Variable<int>(nextAttemptAtMs.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (failed.present) {
      map['failed'] = Variable<bool>(failed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncJobsCompanion(')
          ..write('key: $key, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAtMs: $nextAttemptAtMs, ')
          ..write('lastError: $lastError, ')
          ..write('failed: $failed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IncidentsTable extends Incidents
    with TableInfo<$IncidentsTable, IncidentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncidentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMsMeta = const VerificationMeta(
    'occurredAtMs',
  );
  @override
  late final GeneratedColumn<int> occurredAtMs = GeneratedColumn<int>(
    'occurred_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _submittedAtMsMeta = const VerificationMeta(
    'submittedAtMs',
  );
  @override
  late final GeneratedColumn<int> submittedAtMs = GeneratedColumn<int>(
    'submitted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metaVersionMeta = const VerificationMeta(
    'metaVersion',
  );
  @override
  late final GeneratedColumn<int> metaVersion = GeneratedColumn<int>(
    'meta_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncedMetaVersionMeta = const VerificationMeta(
    'syncedMetaVersion',
  );
  @override
  late final GeneratedColumn<int> syncedMetaVersion = GeneratedColumn<int>(
    'synced_meta_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    type,
    note,
    lat,
    lng,
    occurredAtMs,
    submittedAtMs,
    metaVersion,
    syncedMetaVersion,
    ownerId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'incidents';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncidentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('occurred_at_ms')) {
      context.handle(
        _occurredAtMsMeta,
        occurredAtMs.isAcceptableOrUnknown(
          data['occurred_at_ms']!,
          _occurredAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMsMeta);
    }
    if (data.containsKey('submitted_at_ms')) {
      context.handle(
        _submittedAtMsMeta,
        submittedAtMs.isAcceptableOrUnknown(
          data['submitted_at_ms']!,
          _submittedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('meta_version')) {
      context.handle(
        _metaVersionMeta,
        metaVersion.isAcceptableOrUnknown(
          data['meta_version']!,
          _metaVersionMeta,
        ),
      );
    }
    if (data.containsKey('synced_meta_version')) {
      context.handle(
        _syncedMetaVersionMeta,
        syncedMetaVersion.isAcceptableOrUnknown(
          data['synced_meta_version']!,
          _syncedMetaVersionMeta,
        ),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IncidentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncidentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      occurredAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_ms'],
      )!,
      submittedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}submitted_at_ms'],
      ),
      metaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meta_version'],
      )!,
      syncedMetaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_meta_version'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
    );
  }

  @override
  $IncidentsTable createAlias(String alias) {
    return $IncidentsTable(attachedDatabase, alias);
  }
}

class IncidentRow extends DataClass implements Insertable<IncidentRow> {
  final String id;
  final String? tripId;

  /// `dtc` / `lowFuel` / `other` (tên lạ → `other` khi đọc).
  final String type;
  final String note;
  final double? lat;
  final double? lng;
  final int occurredAtMs;

  /// `null` = nháp (không gửi gì). Có giá trị = người dùng đã bấm "Gửi sự cố".
  final int? submittedAtMs;
  final int metaVersion;
  final int syncedMetaVersion;

  /// Id người tạo sự cố; bằng chứng thuộc chủ của sự cố (không có cột riêng).
  /// `null`: hàng có từ trước khi có cột này → người đăng nhập kế tiếp nhận.
  final String? ownerId;
  const IncidentRow({
    required this.id,
    this.tripId,
    required this.type,
    required this.note,
    this.lat,
    this.lng,
    required this.occurredAtMs,
    this.submittedAtMs,
    required this.metaVersion,
    required this.syncedMetaVersion,
    this.ownerId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || tripId != null) {
      map['trip_id'] = Variable<String>(tripId);
    }
    map['type'] = Variable<String>(type);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    map['occurred_at_ms'] = Variable<int>(occurredAtMs);
    if (!nullToAbsent || submittedAtMs != null) {
      map['submitted_at_ms'] = Variable<int>(submittedAtMs);
    }
    map['meta_version'] = Variable<int>(metaVersion);
    map['synced_meta_version'] = Variable<int>(syncedMetaVersion);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    return map;
  }

  IncidentsCompanion toCompanion(bool nullToAbsent) {
    return IncidentsCompanion(
      id: Value(id),
      tripId: tripId == null && nullToAbsent
          ? const Value.absent()
          : Value(tripId),
      type: Value(type),
      note: Value(note),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      occurredAtMs: Value(occurredAtMs),
      submittedAtMs: submittedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(submittedAtMs),
      metaVersion: Value(metaVersion),
      syncedMetaVersion: Value(syncedMetaVersion),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
    );
  }

  factory IncidentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncidentRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String?>(json['tripId']),
      type: serializer.fromJson<String>(json['type']),
      note: serializer.fromJson<String>(json['note']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      occurredAtMs: serializer.fromJson<int>(json['occurredAtMs']),
      submittedAtMs: serializer.fromJson<int?>(json['submittedAtMs']),
      metaVersion: serializer.fromJson<int>(json['metaVersion']),
      syncedMetaVersion: serializer.fromJson<int>(json['syncedMetaVersion']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tripId': serializer.toJson<String?>(tripId),
      'type': serializer.toJson<String>(type),
      'note': serializer.toJson<String>(note),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'occurredAtMs': serializer.toJson<int>(occurredAtMs),
      'submittedAtMs': serializer.toJson<int?>(submittedAtMs),
      'metaVersion': serializer.toJson<int>(metaVersion),
      'syncedMetaVersion': serializer.toJson<int>(syncedMetaVersion),
      'ownerId': serializer.toJson<String?>(ownerId),
    };
  }

  IncidentRow copyWith({
    String? id,
    Value<String?> tripId = const Value.absent(),
    String? type,
    String? note,
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    int? occurredAtMs,
    Value<int?> submittedAtMs = const Value.absent(),
    int? metaVersion,
    int? syncedMetaVersion,
    Value<String?> ownerId = const Value.absent(),
  }) => IncidentRow(
    id: id ?? this.id,
    tripId: tripId.present ? tripId.value : this.tripId,
    type: type ?? this.type,
    note: note ?? this.note,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    occurredAtMs: occurredAtMs ?? this.occurredAtMs,
    submittedAtMs: submittedAtMs.present
        ? submittedAtMs.value
        : this.submittedAtMs,
    metaVersion: metaVersion ?? this.metaVersion,
    syncedMetaVersion: syncedMetaVersion ?? this.syncedMetaVersion,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
  );
  IncidentRow copyWithCompanion(IncidentsCompanion data) {
    return IncidentRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      type: data.type.present ? data.type.value : this.type,
      note: data.note.present ? data.note.value : this.note,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      occurredAtMs: data.occurredAtMs.present
          ? data.occurredAtMs.value
          : this.occurredAtMs,
      submittedAtMs: data.submittedAtMs.present
          ? data.submittedAtMs.value
          : this.submittedAtMs,
      metaVersion: data.metaVersion.present
          ? data.metaVersion.value
          : this.metaVersion,
      syncedMetaVersion: data.syncedMetaVersion.present
          ? data.syncedMetaVersion.value
          : this.syncedMetaVersion,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncidentRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('occurredAtMs: $occurredAtMs, ')
          ..write('submittedAtMs: $submittedAtMs, ')
          ..write('metaVersion: $metaVersion, ')
          ..write('syncedMetaVersion: $syncedMetaVersion, ')
          ..write('ownerId: $ownerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    type,
    note,
    lat,
    lng,
    occurredAtMs,
    submittedAtMs,
    metaVersion,
    syncedMetaVersion,
    ownerId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncidentRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.type == this.type &&
          other.note == this.note &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.occurredAtMs == this.occurredAtMs &&
          other.submittedAtMs == this.submittedAtMs &&
          other.metaVersion == this.metaVersion &&
          other.syncedMetaVersion == this.syncedMetaVersion &&
          other.ownerId == this.ownerId);
}

class IncidentsCompanion extends UpdateCompanion<IncidentRow> {
  final Value<String> id;
  final Value<String?> tripId;
  final Value<String> type;
  final Value<String> note;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<int> occurredAtMs;
  final Value<int?> submittedAtMs;
  final Value<int> metaVersion;
  final Value<int> syncedMetaVersion;
  final Value<String?> ownerId;
  final Value<int> rowid;
  const IncidentsCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.type = const Value.absent(),
    this.note = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.occurredAtMs = const Value.absent(),
    this.submittedAtMs = const Value.absent(),
    this.metaVersion = const Value.absent(),
    this.syncedMetaVersion = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IncidentsCompanion.insert({
    required String id,
    this.tripId = const Value.absent(),
    required String type,
    this.note = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    required int occurredAtMs,
    this.submittedAtMs = const Value.absent(),
    this.metaVersion = const Value.absent(),
    this.syncedMetaVersion = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       occurredAtMs = Value(occurredAtMs);
  static Insertable<IncidentRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? type,
    Expression<String>? note,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? occurredAtMs,
    Expression<int>? submittedAtMs,
    Expression<int>? metaVersion,
    Expression<int>? syncedMetaVersion,
    Expression<String>? ownerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (type != null) 'type': type,
      if (note != null) 'note': note,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (occurredAtMs != null) 'occurred_at_ms': occurredAtMs,
      if (submittedAtMs != null) 'submitted_at_ms': submittedAtMs,
      if (metaVersion != null) 'meta_version': metaVersion,
      if (syncedMetaVersion != null) 'synced_meta_version': syncedMetaVersion,
      if (ownerId != null) 'owner_id': ownerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IncidentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? tripId,
    Value<String>? type,
    Value<String>? note,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<int>? occurredAtMs,
    Value<int?>? submittedAtMs,
    Value<int>? metaVersion,
    Value<int>? syncedMetaVersion,
    Value<String?>? ownerId,
    Value<int>? rowid,
  }) {
    return IncidentsCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      type: type ?? this.type,
      note: note ?? this.note,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      occurredAtMs: occurredAtMs ?? this.occurredAtMs,
      submittedAtMs: submittedAtMs ?? this.submittedAtMs,
      metaVersion: metaVersion ?? this.metaVersion,
      syncedMetaVersion: syncedMetaVersion ?? this.syncedMetaVersion,
      ownerId: ownerId ?? this.ownerId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (occurredAtMs.present) {
      map['occurred_at_ms'] = Variable<int>(occurredAtMs.value);
    }
    if (submittedAtMs.present) {
      map['submitted_at_ms'] = Variable<int>(submittedAtMs.value);
    }
    if (metaVersion.present) {
      map['meta_version'] = Variable<int>(metaVersion.value);
    }
    if (syncedMetaVersion.present) {
      map['synced_meta_version'] = Variable<int>(syncedMetaVersion.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncidentsCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('occurredAtMs: $occurredAtMs, ')
          ..write('submittedAtMs: $submittedAtMs, ')
          ..write('metaVersion: $metaVersion, ')
          ..write('syncedMetaVersion: $syncedMetaVersion, ')
          ..write('ownerId: $ownerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EvidenceItemsTable extends EvidenceItems
    with TableInfo<$EvidenceItemsTable, EvidenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvidenceItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incidentIdMeta = const VerificationMeta(
    'incidentId',
  );
  @override
  late final GeneratedColumn<String> incidentId = GeneratedColumn<String>(
    'incident_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadIdMeta = const VerificationMeta(
    'uploadId',
  );
  @override
  late final GeneratedColumn<String> uploadId = GeneratedColumn<String>(
    'upload_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadedBytesMeta = const VerificationMeta(
    'uploadedBytes',
  );
  @override
  late final GeneratedColumn<int> uploadedBytes = GeneratedColumn<int>(
    'uploaded_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _chunkSizeMeta = const VerificationMeta(
    'chunkSize',
  );
  @override
  late final GeneratedColumn<int> chunkSize = GeneratedColumn<int>(
    'chunk_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1 << 20),
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    incidentId,
    path,
    fileName,
    mime,
    sizeBytes,
    sha256,
    state,
    uploadId,
    uploadedBytes,
    chunkSize,
    createdAtMs,
    durationMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evidence';
  @override
  VerificationContext validateIntegrity(
    Insertable<EvidenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('incident_id')) {
      context.handle(
        _incidentIdMeta,
        incidentId.isAcceptableOrUnknown(data['incident_id']!, _incidentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_incidentIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('upload_id')) {
      context.handle(
        _uploadIdMeta,
        uploadId.isAcceptableOrUnknown(data['upload_id']!, _uploadIdMeta),
      );
    }
    if (data.containsKey('uploaded_bytes')) {
      context.handle(
        _uploadedBytesMeta,
        uploadedBytes.isAcceptableOrUnknown(
          data['uploaded_bytes']!,
          _uploadedBytesMeta,
        ),
      );
    }
    if (data.containsKey('chunk_size')) {
      context.handle(
        _chunkSizeMeta,
        chunkSize.isAcceptableOrUnknown(data['chunk_size']!, _chunkSizeMeta),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EvidenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EvidenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      incidentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}incident_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      uploadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_id'],
      ),
      uploadedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uploaded_bytes'],
      )!,
      chunkSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chunk_size'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
    );
  }

  @override
  $EvidenceItemsTable createAlias(String alias) {
    return $EvidenceItemsTable(attachedDatabase, alias);
  }
}

class EvidenceRow extends DataClass implements Insertable<EvidenceRow> {
  final String id;
  final String incidentId;

  /// Đường dẫn file đã copy vào thư mục app.
  final String path;
  final String fileName;
  final String mime;
  final int sizeBytes;

  /// `null` = chưa tính xong (app chết giữa lúc hash → bước gửi tính lại).
  final String? sha256;

  /// `hashing` / `hashed` / `uploading` / `verified` / `mismatch` / `missingFile`.
  final String state;
  final String? uploadId;
  final int uploadedBytes;
  final int chunkSize;
  final int createdAtMs;

  /// Thời lượng video (đọc `mvhd` lúc thêm file); `null` = ảnh, hoặc định
  /// dạng không đọc được.
  final int? durationMs;
  const EvidenceRow({
    required this.id,
    required this.incidentId,
    required this.path,
    required this.fileName,
    required this.mime,
    required this.sizeBytes,
    this.sha256,
    required this.state,
    this.uploadId,
    required this.uploadedBytes,
    required this.chunkSize,
    required this.createdAtMs,
    this.durationMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['incident_id'] = Variable<String>(incidentId);
    map['path'] = Variable<String>(path);
    map['file_name'] = Variable<String>(fileName);
    map['mime'] = Variable<String>(mime);
    map['size_bytes'] = Variable<int>(sizeBytes);
    if (!nullToAbsent || sha256 != null) {
      map['sha256'] = Variable<String>(sha256);
    }
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || uploadId != null) {
      map['upload_id'] = Variable<String>(uploadId);
    }
    map['uploaded_bytes'] = Variable<int>(uploadedBytes);
    map['chunk_size'] = Variable<int>(chunkSize);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    return map;
  }

  EvidenceItemsCompanion toCompanion(bool nullToAbsent) {
    return EvidenceItemsCompanion(
      id: Value(id),
      incidentId: Value(incidentId),
      path: Value(path),
      fileName: Value(fileName),
      mime: Value(mime),
      sizeBytes: Value(sizeBytes),
      sha256: sha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(sha256),
      state: Value(state),
      uploadId: uploadId == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadId),
      uploadedBytes: Value(uploadedBytes),
      chunkSize: Value(chunkSize),
      createdAtMs: Value(createdAtMs),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
    );
  }

  factory EvidenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EvidenceRow(
      id: serializer.fromJson<String>(json['id']),
      incidentId: serializer.fromJson<String>(json['incidentId']),
      path: serializer.fromJson<String>(json['path']),
      fileName: serializer.fromJson<String>(json['fileName']),
      mime: serializer.fromJson<String>(json['mime']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String?>(json['sha256']),
      state: serializer.fromJson<String>(json['state']),
      uploadId: serializer.fromJson<String?>(json['uploadId']),
      uploadedBytes: serializer.fromJson<int>(json['uploadedBytes']),
      chunkSize: serializer.fromJson<int>(json['chunkSize']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'incidentId': serializer.toJson<String>(incidentId),
      'path': serializer.toJson<String>(path),
      'fileName': serializer.toJson<String>(fileName),
      'mime': serializer.toJson<String>(mime),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String?>(sha256),
      'state': serializer.toJson<String>(state),
      'uploadId': serializer.toJson<String?>(uploadId),
      'uploadedBytes': serializer.toJson<int>(uploadedBytes),
      'chunkSize': serializer.toJson<int>(chunkSize),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'durationMs': serializer.toJson<int?>(durationMs),
    };
  }

  EvidenceRow copyWith({
    String? id,
    String? incidentId,
    String? path,
    String? fileName,
    String? mime,
    int? sizeBytes,
    Value<String?> sha256 = const Value.absent(),
    String? state,
    Value<String?> uploadId = const Value.absent(),
    int? uploadedBytes,
    int? chunkSize,
    int? createdAtMs,
    Value<int?> durationMs = const Value.absent(),
  }) => EvidenceRow(
    id: id ?? this.id,
    incidentId: incidentId ?? this.incidentId,
    path: path ?? this.path,
    fileName: fileName ?? this.fileName,
    mime: mime ?? this.mime,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256.present ? sha256.value : this.sha256,
    state: state ?? this.state,
    uploadId: uploadId.present ? uploadId.value : this.uploadId,
    uploadedBytes: uploadedBytes ?? this.uploadedBytes,
    chunkSize: chunkSize ?? this.chunkSize,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
  );
  EvidenceRow copyWithCompanion(EvidenceItemsCompanion data) {
    return EvidenceRow(
      id: data.id.present ? data.id.value : this.id,
      incidentId: data.incidentId.present
          ? data.incidentId.value
          : this.incidentId,
      path: data.path.present ? data.path.value : this.path,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      mime: data.mime.present ? data.mime.value : this.mime,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      state: data.state.present ? data.state.value : this.state,
      uploadId: data.uploadId.present ? data.uploadId.value : this.uploadId,
      uploadedBytes: data.uploadedBytes.present
          ? data.uploadedBytes.value
          : this.uploadedBytes,
      chunkSize: data.chunkSize.present ? data.chunkSize.value : this.chunkSize,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceRow(')
          ..write('id: $id, ')
          ..write('incidentId: $incidentId, ')
          ..write('path: $path, ')
          ..write('fileName: $fileName, ')
          ..write('mime: $mime, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('state: $state, ')
          ..write('uploadId: $uploadId, ')
          ..write('uploadedBytes: $uploadedBytes, ')
          ..write('chunkSize: $chunkSize, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('durationMs: $durationMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    incidentId,
    path,
    fileName,
    mime,
    sizeBytes,
    sha256,
    state,
    uploadId,
    uploadedBytes,
    chunkSize,
    createdAtMs,
    durationMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvidenceRow &&
          other.id == this.id &&
          other.incidentId == this.incidentId &&
          other.path == this.path &&
          other.fileName == this.fileName &&
          other.mime == this.mime &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.state == this.state &&
          other.uploadId == this.uploadId &&
          other.uploadedBytes == this.uploadedBytes &&
          other.chunkSize == this.chunkSize &&
          other.createdAtMs == this.createdAtMs &&
          other.durationMs == this.durationMs);
}

class EvidenceItemsCompanion extends UpdateCompanion<EvidenceRow> {
  final Value<String> id;
  final Value<String> incidentId;
  final Value<String> path;
  final Value<String> fileName;
  final Value<String> mime;
  final Value<int> sizeBytes;
  final Value<String?> sha256;
  final Value<String> state;
  final Value<String?> uploadId;
  final Value<int> uploadedBytes;
  final Value<int> chunkSize;
  final Value<int> createdAtMs;
  final Value<int?> durationMs;
  final Value<int> rowid;
  const EvidenceItemsCompanion({
    this.id = const Value.absent(),
    this.incidentId = const Value.absent(),
    this.path = const Value.absent(),
    this.fileName = const Value.absent(),
    this.mime = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.state = const Value.absent(),
    this.uploadId = const Value.absent(),
    this.uploadedBytes = const Value.absent(),
    this.chunkSize = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EvidenceItemsCompanion.insert({
    required String id,
    required String incidentId,
    required String path,
    required String fileName,
    required String mime,
    required int sizeBytes,
    this.sha256 = const Value.absent(),
    required String state,
    this.uploadId = const Value.absent(),
    this.uploadedBytes = const Value.absent(),
    this.chunkSize = const Value.absent(),
    required int createdAtMs,
    this.durationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       incidentId = Value(incidentId),
       path = Value(path),
       fileName = Value(fileName),
       mime = Value(mime),
       sizeBytes = Value(sizeBytes),
       state = Value(state),
       createdAtMs = Value(createdAtMs);
  static Insertable<EvidenceRow> custom({
    Expression<String>? id,
    Expression<String>? incidentId,
    Expression<String>? path,
    Expression<String>? fileName,
    Expression<String>? mime,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<String>? state,
    Expression<String>? uploadId,
    Expression<int>? uploadedBytes,
    Expression<int>? chunkSize,
    Expression<int>? createdAtMs,
    Expression<int>? durationMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (incidentId != null) 'incident_id': incidentId,
      if (path != null) 'path': path,
      if (fileName != null) 'file_name': fileName,
      if (mime != null) 'mime': mime,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (state != null) 'state': state,
      if (uploadId != null) 'upload_id': uploadId,
      if (uploadedBytes != null) 'uploaded_bytes': uploadedBytes,
      if (chunkSize != null) 'chunk_size': chunkSize,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EvidenceItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? incidentId,
    Value<String>? path,
    Value<String>? fileName,
    Value<String>? mime,
    Value<int>? sizeBytes,
    Value<String?>? sha256,
    Value<String>? state,
    Value<String?>? uploadId,
    Value<int>? uploadedBytes,
    Value<int>? chunkSize,
    Value<int>? createdAtMs,
    Value<int?>? durationMs,
    Value<int>? rowid,
  }) {
    return EvidenceItemsCompanion(
      id: id ?? this.id,
      incidentId: incidentId ?? this.incidentId,
      path: path ?? this.path,
      fileName: fileName ?? this.fileName,
      mime: mime ?? this.mime,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      state: state ?? this.state,
      uploadId: uploadId ?? this.uploadId,
      uploadedBytes: uploadedBytes ?? this.uploadedBytes,
      chunkSize: chunkSize ?? this.chunkSize,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      durationMs: durationMs ?? this.durationMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (incidentId.present) {
      map['incident_id'] = Variable<String>(incidentId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (uploadId.present) {
      map['upload_id'] = Variable<String>(uploadId.value);
    }
    if (uploadedBytes.present) {
      map['uploaded_bytes'] = Variable<int>(uploadedBytes.value);
    }
    if (chunkSize.present) {
      map['chunk_size'] = Variable<int>(chunkSize.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceItemsCompanion(')
          ..write('id: $id, ')
          ..write('incidentId: $incidentId, ')
          ..write('path: $path, ')
          ..write('fileName: $fileName, ')
          ..write('mime: $mime, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('state: $state, ')
          ..write('uploadId: $uploadId, ')
          ..write('uploadedBytes: $uploadedBytes, ')
          ..write('chunkSize: $chunkSize, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlertsTable extends Alerts with TableInfo<$AlertsTable, AlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _dedupeKeyMeta = const VerificationMeta(
    'dedupeKey',
  );
  @override
  late final GeneratedColumn<String> dedupeKey = GeneratedColumn<String>(
    'dedupe_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMsMeta = const VerificationMeta(
    'occurredAtMs',
  );
  @override
  late final GeneratedColumn<int> occurredAtMs = GeneratedColumn<int>(
    'occurred_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readMeta = const VerificationMeta('read');
  @override
  late final GeneratedColumn<bool> read = GeneratedColumn<bool>(
    'read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _handledAtMsMeta = const VerificationMeta(
    'handledAtMs',
  );
  @override
  late final GeneratedColumn<int> handledAtMs = GeneratedColumn<int>(
    'handled_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incidentIdMeta = const VerificationMeta(
    'incidentId',
  );
  @override
  late final GeneratedColumn<String> incidentId = GeneratedColumn<String>(
    'incident_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fuelPercentMeta = const VerificationMeta(
    'fuelPercent',
  );
  @override
  late final GeneratedColumn<double> fuelPercent = GeneratedColumn<double>(
    'fuel_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedKmhMeta = const VerificationMeta(
    'speedKmh',
  );
  @override
  late final GeneratedColumn<double> speedKmh = GeneratedColumn<double>(
    'speed_kmh',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    dedupeKey,
    occurredAtMs,
    read,
    handledAtMs,
    tripId,
    incidentId,
    code,
    fuelPercent,
    speedKmh,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('dedupe_key')) {
      context.handle(
        _dedupeKeyMeta,
        dedupeKey.isAcceptableOrUnknown(data['dedupe_key']!, _dedupeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupeKeyMeta);
    }
    if (data.containsKey('occurred_at_ms')) {
      context.handle(
        _occurredAtMsMeta,
        occurredAtMs.isAcceptableOrUnknown(
          data['occurred_at_ms']!,
          _occurredAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMsMeta);
    }
    if (data.containsKey('read')) {
      context.handle(
        _readMeta,
        read.isAcceptableOrUnknown(data['read']!, _readMeta),
      );
    }
    if (data.containsKey('handled_at_ms')) {
      context.handle(
        _handledAtMsMeta,
        handledAtMs.isAcceptableOrUnknown(
          data['handled_at_ms']!,
          _handledAtMsMeta,
        ),
      );
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    }
    if (data.containsKey('incident_id')) {
      context.handle(
        _incidentIdMeta,
        incidentId.isAcceptableOrUnknown(data['incident_id']!, _incidentIdMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('fuel_percent')) {
      context.handle(
        _fuelPercentMeta,
        fuelPercent.isAcceptableOrUnknown(
          data['fuel_percent']!,
          _fuelPercentMeta,
        ),
      );
    }
    if (data.containsKey('speed_kmh')) {
      context.handle(
        _speedKmhMeta,
        speedKmh.isAcceptableOrUnknown(data['speed_kmh']!, _speedKmhMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      dedupeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedupe_key'],
      )!,
      occurredAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_ms'],
      )!,
      read: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read'],
      )!,
      handledAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}handled_at_ms'],
      ),
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      ),
      incidentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}incident_id'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      fuelPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fuel_percent'],
      ),
      speedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_kmh'],
      ),
    );
  }

  @override
  $AlertsTable createAlias(String alias) {
    return $AlertsTable(attachedDatabase, alias);
  }
}

class AlertRow extends DataClass implements Insertable<AlertRow> {
  final String id;

  /// Tên `AlertType`.
  final String type;

  /// Khoá chống lặp (`dtc:P0301`, `lowFuel`) – tìm cảnh báo cùng khoá gần nhất.
  final String dedupeKey;
  final int occurredAtMs;
  final bool read;
  final int? handledAtMs;
  final String? tripId;
  final String? incidentId;
  final String? code;
  final double? fuelPercent;
  final double? speedKmh;
  const AlertRow({
    required this.id,
    required this.type,
    required this.dedupeKey,
    required this.occurredAtMs,
    required this.read,
    this.handledAtMs,
    this.tripId,
    this.incidentId,
    this.code,
    this.fuelPercent,
    this.speedKmh,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['dedupe_key'] = Variable<String>(dedupeKey);
    map['occurred_at_ms'] = Variable<int>(occurredAtMs);
    map['read'] = Variable<bool>(read);
    if (!nullToAbsent || handledAtMs != null) {
      map['handled_at_ms'] = Variable<int>(handledAtMs);
    }
    if (!nullToAbsent || tripId != null) {
      map['trip_id'] = Variable<String>(tripId);
    }
    if (!nullToAbsent || incidentId != null) {
      map['incident_id'] = Variable<String>(incidentId);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    if (!nullToAbsent || fuelPercent != null) {
      map['fuel_percent'] = Variable<double>(fuelPercent);
    }
    if (!nullToAbsent || speedKmh != null) {
      map['speed_kmh'] = Variable<double>(speedKmh);
    }
    return map;
  }

  AlertsCompanion toCompanion(bool nullToAbsent) {
    return AlertsCompanion(
      id: Value(id),
      type: Value(type),
      dedupeKey: Value(dedupeKey),
      occurredAtMs: Value(occurredAtMs),
      read: Value(read),
      handledAtMs: handledAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(handledAtMs),
      tripId: tripId == null && nullToAbsent
          ? const Value.absent()
          : Value(tripId),
      incidentId: incidentId == null && nullToAbsent
          ? const Value.absent()
          : Value(incidentId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      fuelPercent: fuelPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(fuelPercent),
      speedKmh: speedKmh == null && nullToAbsent
          ? const Value.absent()
          : Value(speedKmh),
    );
  }

  factory AlertRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      dedupeKey: serializer.fromJson<String>(json['dedupeKey']),
      occurredAtMs: serializer.fromJson<int>(json['occurredAtMs']),
      read: serializer.fromJson<bool>(json['read']),
      handledAtMs: serializer.fromJson<int?>(json['handledAtMs']),
      tripId: serializer.fromJson<String?>(json['tripId']),
      incidentId: serializer.fromJson<String?>(json['incidentId']),
      code: serializer.fromJson<String?>(json['code']),
      fuelPercent: serializer.fromJson<double?>(json['fuelPercent']),
      speedKmh: serializer.fromJson<double?>(json['speedKmh']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'dedupeKey': serializer.toJson<String>(dedupeKey),
      'occurredAtMs': serializer.toJson<int>(occurredAtMs),
      'read': serializer.toJson<bool>(read),
      'handledAtMs': serializer.toJson<int?>(handledAtMs),
      'tripId': serializer.toJson<String?>(tripId),
      'incidentId': serializer.toJson<String?>(incidentId),
      'code': serializer.toJson<String?>(code),
      'fuelPercent': serializer.toJson<double?>(fuelPercent),
      'speedKmh': serializer.toJson<double?>(speedKmh),
    };
  }

  AlertRow copyWith({
    String? id,
    String? type,
    String? dedupeKey,
    int? occurredAtMs,
    bool? read,
    Value<int?> handledAtMs = const Value.absent(),
    Value<String?> tripId = const Value.absent(),
    Value<String?> incidentId = const Value.absent(),
    Value<String?> code = const Value.absent(),
    Value<double?> fuelPercent = const Value.absent(),
    Value<double?> speedKmh = const Value.absent(),
  }) => AlertRow(
    id: id ?? this.id,
    type: type ?? this.type,
    dedupeKey: dedupeKey ?? this.dedupeKey,
    occurredAtMs: occurredAtMs ?? this.occurredAtMs,
    read: read ?? this.read,
    handledAtMs: handledAtMs.present ? handledAtMs.value : this.handledAtMs,
    tripId: tripId.present ? tripId.value : this.tripId,
    incidentId: incidentId.present ? incidentId.value : this.incidentId,
    code: code.present ? code.value : this.code,
    fuelPercent: fuelPercent.present ? fuelPercent.value : this.fuelPercent,
    speedKmh: speedKmh.present ? speedKmh.value : this.speedKmh,
  );
  AlertRow copyWithCompanion(AlertsCompanion data) {
    return AlertRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      dedupeKey: data.dedupeKey.present ? data.dedupeKey.value : this.dedupeKey,
      occurredAtMs: data.occurredAtMs.present
          ? data.occurredAtMs.value
          : this.occurredAtMs,
      read: data.read.present ? data.read.value : this.read,
      handledAtMs: data.handledAtMs.present
          ? data.handledAtMs.value
          : this.handledAtMs,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      incidentId: data.incidentId.present
          ? data.incidentId.value
          : this.incidentId,
      code: data.code.present ? data.code.value : this.code,
      fuelPercent: data.fuelPercent.present
          ? data.fuelPercent.value
          : this.fuelPercent,
      speedKmh: data.speedKmh.present ? data.speedKmh.value : this.speedKmh,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('occurredAtMs: $occurredAtMs, ')
          ..write('read: $read, ')
          ..write('handledAtMs: $handledAtMs, ')
          ..write('tripId: $tripId, ')
          ..write('incidentId: $incidentId, ')
          ..write('code: $code, ')
          ..write('fuelPercent: $fuelPercent, ')
          ..write('speedKmh: $speedKmh')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    dedupeKey,
    occurredAtMs,
    read,
    handledAtMs,
    tripId,
    incidentId,
    code,
    fuelPercent,
    speedKmh,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.dedupeKey == this.dedupeKey &&
          other.occurredAtMs == this.occurredAtMs &&
          other.read == this.read &&
          other.handledAtMs == this.handledAtMs &&
          other.tripId == this.tripId &&
          other.incidentId == this.incidentId &&
          other.code == this.code &&
          other.fuelPercent == this.fuelPercent &&
          other.speedKmh == this.speedKmh);
}

class AlertsCompanion extends UpdateCompanion<AlertRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> dedupeKey;
  final Value<int> occurredAtMs;
  final Value<bool> read;
  final Value<int?> handledAtMs;
  final Value<String?> tripId;
  final Value<String?> incidentId;
  final Value<String?> code;
  final Value<double?> fuelPercent;
  final Value<double?> speedKmh;
  final Value<int> rowid;
  const AlertsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.occurredAtMs = const Value.absent(),
    this.read = const Value.absent(),
    this.handledAtMs = const Value.absent(),
    this.tripId = const Value.absent(),
    this.incidentId = const Value.absent(),
    this.code = const Value.absent(),
    this.fuelPercent = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlertsCompanion.insert({
    required String id,
    required String type,
    required String dedupeKey,
    required int occurredAtMs,
    this.read = const Value.absent(),
    this.handledAtMs = const Value.absent(),
    this.tripId = const Value.absent(),
    this.incidentId = const Value.absent(),
    this.code = const Value.absent(),
    this.fuelPercent = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       dedupeKey = Value(dedupeKey),
       occurredAtMs = Value(occurredAtMs);
  static Insertable<AlertRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? dedupeKey,
    Expression<int>? occurredAtMs,
    Expression<bool>? read,
    Expression<int>? handledAtMs,
    Expression<String>? tripId,
    Expression<String>? incidentId,
    Expression<String>? code,
    Expression<double>? fuelPercent,
    Expression<double>? speedKmh,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (dedupeKey != null) 'dedupe_key': dedupeKey,
      if (occurredAtMs != null) 'occurred_at_ms': occurredAtMs,
      if (read != null) 'read': read,
      if (handledAtMs != null) 'handled_at_ms': handledAtMs,
      if (tripId != null) 'trip_id': tripId,
      if (incidentId != null) 'incident_id': incidentId,
      if (code != null) 'code': code,
      if (fuelPercent != null) 'fuel_percent': fuelPercent,
      if (speedKmh != null) 'speed_kmh': speedKmh,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlertsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? dedupeKey,
    Value<int>? occurredAtMs,
    Value<bool>? read,
    Value<int?>? handledAtMs,
    Value<String?>? tripId,
    Value<String?>? incidentId,
    Value<String?>? code,
    Value<double?>? fuelPercent,
    Value<double?>? speedKmh,
    Value<int>? rowid,
  }) {
    return AlertsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      occurredAtMs: occurredAtMs ?? this.occurredAtMs,
      read: read ?? this.read,
      handledAtMs: handledAtMs ?? this.handledAtMs,
      tripId: tripId ?? this.tripId,
      incidentId: incidentId ?? this.incidentId,
      code: code ?? this.code,
      fuelPercent: fuelPercent ?? this.fuelPercent,
      speedKmh: speedKmh ?? this.speedKmh,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (dedupeKey.present) {
      map['dedupe_key'] = Variable<String>(dedupeKey.value);
    }
    if (occurredAtMs.present) {
      map['occurred_at_ms'] = Variable<int>(occurredAtMs.value);
    }
    if (read.present) {
      map['read'] = Variable<bool>(read.value);
    }
    if (handledAtMs.present) {
      map['handled_at_ms'] = Variable<int>(handledAtMs.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (incidentId.present) {
      map['incident_id'] = Variable<String>(incidentId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (fuelPercent.present) {
      map['fuel_percent'] = Variable<double>(fuelPercent.value);
    }
    if (speedKmh.present) {
      map['speed_kmh'] = Variable<double>(speedKmh.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('occurredAtMs: $occurredAtMs, ')
          ..write('read: $read, ')
          ..write('handledAtMs: $handledAtMs, ')
          ..write('tripId: $tripId, ')
          ..write('incidentId: $incidentId, ')
          ..write('code: $code, ')
          ..write('fuelPercent: $fuelPercent, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TripRecordsTable tripRecords = $TripRecordsTable(this);
  late final $TripPointsTable tripPoints = $TripPointsTable(this);
  late final $SyncJobsTable syncJobs = $SyncJobsTable(this);
  late final $IncidentsTable incidents = $IncidentsTable(this);
  late final $EvidenceItemsTable evidenceItems = $EvidenceItemsTable(this);
  late final $AlertsTable alerts = $AlertsTable(this);
  late final Index alertsKeyTime = Index(
    'alerts_key_time',
    'CREATE INDEX alerts_key_time ON alerts (dedupe_key, occurred_at_ms)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tripRecords,
    tripPoints,
    syncJobs,
    incidents,
    evidenceItems,
    alerts,
    alertsKeyTime,
  ];
}

typedef $$TripRecordsTableCreateCompanionBuilder =
    TripRecordsCompanion Function({
      required String id,
      required int startedAtMs,
      Value<int?> endedAtMs,
      Value<int> pausedMs,
      required String status,
      Value<String?> interruptReason,
      Value<double?> distanceM,
      Value<int> lastSeq,
      Value<int> syncedSeq,
      Value<int> metaVersion,
      Value<int> syncedMetaVersion,
      Value<String?> ownerId,
      Value<bool> journalDeleted,
      Value<int> rowid,
    });
typedef $$TripRecordsTableUpdateCompanionBuilder =
    TripRecordsCompanion Function({
      Value<String> id,
      Value<int> startedAtMs,
      Value<int?> endedAtMs,
      Value<int> pausedMs,
      Value<String> status,
      Value<String?> interruptReason,
      Value<double?> distanceM,
      Value<int> lastSeq,
      Value<int> syncedSeq,
      Value<int> metaVersion,
      Value<int> syncedMetaVersion,
      Value<String?> ownerId,
      Value<bool> journalDeleted,
      Value<int> rowid,
    });

class $$TripRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $TripRecordsTable> {
  $$TripRecordsTableFilterComposer({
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

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAtMs => $composableBuilder(
    column: $table.endedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedMs => $composableBuilder(
    column: $table.pausedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get interruptReason => $composableBuilder(
    column: $table.interruptReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeq => $composableBuilder(
    column: $table.lastSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedSeq => $composableBuilder(
    column: $table.syncedSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metaVersion => $composableBuilder(
    column: $table.metaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedMetaVersion => $composableBuilder(
    column: $table.syncedMetaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get journalDeleted => $composableBuilder(
    column: $table.journalDeleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripRecordsTable> {
  $$TripRecordsTableOrderingComposer({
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

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtMs => $composableBuilder(
    column: $table.endedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedMs => $composableBuilder(
    column: $table.pausedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interruptReason => $composableBuilder(
    column: $table.interruptReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeq => $composableBuilder(
    column: $table.lastSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedSeq => $composableBuilder(
    column: $table.syncedSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metaVersion => $composableBuilder(
    column: $table.metaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedMetaVersion => $composableBuilder(
    column: $table.syncedMetaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get journalDeleted => $composableBuilder(
    column: $table.journalDeleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripRecordsTable> {
  $$TripRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endedAtMs =>
      $composableBuilder(column: $table.endedAtMs, builder: (column) => column);

  GeneratedColumn<int> get pausedMs =>
      $composableBuilder(column: $table.pausedMs, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get interruptReason => $composableBuilder(
    column: $table.interruptReason,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<int> get lastSeq =>
      $composableBuilder(column: $table.lastSeq, builder: (column) => column);

  GeneratedColumn<int> get syncedSeq =>
      $composableBuilder(column: $table.syncedSeq, builder: (column) => column);

  GeneratedColumn<int> get metaVersion => $composableBuilder(
    column: $table.metaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncedMetaVersion => $composableBuilder(
    column: $table.syncedMetaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<bool> get journalDeleted => $composableBuilder(
    column: $table.journalDeleted,
    builder: (column) => column,
  );
}

class $$TripRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripRecordsTable,
          TripRow,
          $$TripRecordsTableFilterComposer,
          $$TripRecordsTableOrderingComposer,
          $$TripRecordsTableAnnotationComposer,
          $$TripRecordsTableCreateCompanionBuilder,
          $$TripRecordsTableUpdateCompanionBuilder,
          (TripRow, BaseReferences<_$AppDatabase, $TripRecordsTable, TripRow>),
          TripRow,
          PrefetchHooks Function()
        > {
  $$TripRecordsTableTableManager(_$AppDatabase db, $TripRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<int?> endedAtMs = const Value.absent(),
                Value<int> pausedMs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> interruptReason = const Value.absent(),
                Value<double?> distanceM = const Value.absent(),
                Value<int> lastSeq = const Value.absent(),
                Value<int> syncedSeq = const Value.absent(),
                Value<int> metaVersion = const Value.absent(),
                Value<int> syncedMetaVersion = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<bool> journalDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripRecordsCompanion(
                id: id,
                startedAtMs: startedAtMs,
                endedAtMs: endedAtMs,
                pausedMs: pausedMs,
                status: status,
                interruptReason: interruptReason,
                distanceM: distanceM,
                lastSeq: lastSeq,
                syncedSeq: syncedSeq,
                metaVersion: metaVersion,
                syncedMetaVersion: syncedMetaVersion,
                ownerId: ownerId,
                journalDeleted: journalDeleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int startedAtMs,
                Value<int?> endedAtMs = const Value.absent(),
                Value<int> pausedMs = const Value.absent(),
                required String status,
                Value<String?> interruptReason = const Value.absent(),
                Value<double?> distanceM = const Value.absent(),
                Value<int> lastSeq = const Value.absent(),
                Value<int> syncedSeq = const Value.absent(),
                Value<int> metaVersion = const Value.absent(),
                Value<int> syncedMetaVersion = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<bool> journalDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripRecordsCompanion.insert(
                id: id,
                startedAtMs: startedAtMs,
                endedAtMs: endedAtMs,
                pausedMs: pausedMs,
                status: status,
                interruptReason: interruptReason,
                distanceM: distanceM,
                lastSeq: lastSeq,
                syncedSeq: syncedSeq,
                metaVersion: metaVersion,
                syncedMetaVersion: syncedMetaVersion,
                ownerId: ownerId,
                journalDeleted: journalDeleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripRecordsTable, TripRow>(table),
                  BaseReferences<_$AppDatabase, $TripRecordsTable, TripRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TripRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripRecordsTable,
      TripRow,
      $$TripRecordsTableFilterComposer,
      $$TripRecordsTableOrderingComposer,
      $$TripRecordsTableAnnotationComposer,
      $$TripRecordsTableCreateCompanionBuilder,
      $$TripRecordsTableUpdateCompanionBuilder,
      (TripRow, BaseReferences<_$AppDatabase, $TripRecordsTable, TripRow>),
      TripRow,
      PrefetchHooks Function()
    >;
typedef $$TripPointsTableCreateCompanionBuilder = TripPointsCompanion Function({
  required String tripId,
  required int seq,
  required double lat,
  required double lng,
  required int recordedAtMs,
  Value<double?> speedMps,
  Value<double?> headingDeg,
  Value<double?> accuracyM,
  Value<int> rowid,
});
typedef $$TripPointsTableUpdateCompanionBuilder = TripPointsCompanion Function({
  Value<String> tripId,
  Value<int> seq,
  Value<double> lat,
  Value<double> lng,
  Value<int> recordedAtMs,
  Value<double?> speedMps,
  Value<double?> headingDeg,
  Value<double?> accuracyM,
  Value<int> rowid,
});

class $$TripPointsTableFilterComposer
    extends Composer<_$AppDatabase, $TripPointsTable> {
  $$TripPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripPointsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripPointsTable> {
  $$TripPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripPointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripPointsTable> {
  $$TripPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speedMps =>
      $composableBuilder(column: $table.speedMps, builder: (column) => column);

  GeneratedColumn<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);
}

class $$TripPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripPointsTable,
          TripPointRow,
          $$TripPointsTableFilterComposer,
          $$TripPointsTableOrderingComposer,
          $$TripPointsTableAnnotationComposer,
          $$TripPointsTableCreateCompanionBuilder,
          $$TripPointsTableUpdateCompanionBuilder,
          (
            TripPointRow,
            BaseReferences<_$AppDatabase, $TripPointsTable, TripPointRow>,
          ),
          TripPointRow,
          PrefetchHooks Function()
        > {
  $$TripPointsTableTableManager(_$AppDatabase db, $TripPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tripId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<int> recordedAtMs = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<double?> headingDeg = const Value.absent(),
                Value<double?> accuracyM = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripPointsCompanion(
                tripId: tripId,
                seq: seq,
                lat: lat,
                lng: lng,
                recordedAtMs: recordedAtMs,
                speedMps: speedMps,
                headingDeg: headingDeg,
                accuracyM: accuracyM,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tripId,
                required int seq,
                required double lat,
                required double lng,
                required int recordedAtMs,
                Value<double?> speedMps = const Value.absent(),
                Value<double?> headingDeg = const Value.absent(),
                Value<double?> accuracyM = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripPointsCompanion.insert(
                tripId: tripId,
                seq: seq,
                lat: lat,
                lng: lng,
                recordedAtMs: recordedAtMs,
                speedMps: speedMps,
                headingDeg: headingDeg,
                accuracyM: accuracyM,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripPointsTable, TripPointRow>(table),
                  BaseReferences<_$AppDatabase, $TripPointsTable, TripPointRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TripPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripPointsTable,
      TripPointRow,
      $$TripPointsTableFilterComposer,
      $$TripPointsTableOrderingComposer,
      $$TripPointsTableAnnotationComposer,
      $$TripPointsTableCreateCompanionBuilder,
      $$TripPointsTableUpdateCompanionBuilder,
      (
        TripPointRow,
        BaseReferences<_$AppDatabase, $TripPointsTable, TripPointRow>,
      ),
      TripPointRow,
      PrefetchHooks Function()
    >;
typedef $$SyncJobsTableCreateCompanionBuilder = SyncJobsCompanion Function({
  required String key,
  Value<int> attempts,
  Value<int> nextAttemptAtMs,
  Value<String?> lastError,
  Value<bool> failed,
  Value<int> rowid,
});
typedef $$SyncJobsTableUpdateCompanionBuilder = SyncJobsCompanion Function({
  Value<String> key,
  Value<int> attempts,
  Value<int> nextAttemptAtMs,
  Value<String?> lastError,
  Value<bool> failed,
  Value<int> rowid,
});

class $$SyncJobsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncJobsTable> {
  $$SyncJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextAttemptAtMs => $composableBuilder(
    column: $table.nextAttemptAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncJobsTable> {
  $$SyncJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextAttemptAtMs => $composableBuilder(
    column: $table.nextAttemptAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncJobsTable> {
  $$SyncJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextAttemptAtMs => $composableBuilder(
    column: $table.nextAttemptAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<bool> get failed =>
      $composableBuilder(column: $table.failed, builder: (column) => column);
}

class $$SyncJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncJobsTable,
          SyncJobRow,
          $$SyncJobsTableFilterComposer,
          $$SyncJobsTableOrderingComposer,
          $$SyncJobsTableAnnotationComposer,
          $$SyncJobsTableCreateCompanionBuilder,
          $$SyncJobsTableUpdateCompanionBuilder,
          (
            SyncJobRow,
            BaseReferences<_$AppDatabase, $SyncJobsTable, SyncJobRow>,
          ),
          SyncJobRow,
          PrefetchHooks Function()
        > {
  $$SyncJobsTableTableManager(_$AppDatabase db, $SyncJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> nextAttemptAtMs = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncJobsCompanion(
                key: key,
                attempts: attempts,
                nextAttemptAtMs: nextAttemptAtMs,
                lastError: lastError,
                failed: failed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<int> attempts = const Value.absent(),
                Value<int> nextAttemptAtMs = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncJobsCompanion.insert(
                key: key,
                attempts: attempts,
                nextAttemptAtMs: nextAttemptAtMs,
                lastError: lastError,
                failed: failed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncJobsTable, SyncJobRow>(table),
                  BaseReferences<_$AppDatabase, $SyncJobsTable, SyncJobRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncJobsTable,
      SyncJobRow,
      $$SyncJobsTableFilterComposer,
      $$SyncJobsTableOrderingComposer,
      $$SyncJobsTableAnnotationComposer,
      $$SyncJobsTableCreateCompanionBuilder,
      $$SyncJobsTableUpdateCompanionBuilder,
      (SyncJobRow, BaseReferences<_$AppDatabase, $SyncJobsTable, SyncJobRow>),
      SyncJobRow,
      PrefetchHooks Function()
    >;
typedef $$IncidentsTableCreateCompanionBuilder = IncidentsCompanion Function({
  required String id,
  Value<String?> tripId,
  required String type,
  Value<String> note,
  Value<double?> lat,
  Value<double?> lng,
  required int occurredAtMs,
  Value<int?> submittedAtMs,
  Value<int> metaVersion,
  Value<int> syncedMetaVersion,
  Value<String?> ownerId,
  Value<int> rowid,
});
typedef $$IncidentsTableUpdateCompanionBuilder = IncidentsCompanion Function({
  Value<String> id,
  Value<String?> tripId,
  Value<String> type,
  Value<String> note,
  Value<double?> lat,
  Value<double?> lng,
  Value<int> occurredAtMs,
  Value<int?> submittedAtMs,
  Value<int> metaVersion,
  Value<int> syncedMetaVersion,
  Value<String?> ownerId,
  Value<int> rowid,
});

class $$IncidentsTableFilterComposer
    extends Composer<_$AppDatabase, $IncidentsTable> {
  $$IncidentsTableFilterComposer({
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

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get submittedAtMs => $composableBuilder(
    column: $table.submittedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metaVersion => $composableBuilder(
    column: $table.metaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedMetaVersion => $composableBuilder(
    column: $table.syncedMetaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IncidentsTableOrderingComposer
    extends Composer<_$AppDatabase, $IncidentsTable> {
  $$IncidentsTableOrderingComposer({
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

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get submittedAtMs => $composableBuilder(
    column: $table.submittedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metaVersion => $composableBuilder(
    column: $table.metaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedMetaVersion => $composableBuilder(
    column: $table.syncedMetaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IncidentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncidentsTable> {
  $$IncidentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get submittedAtMs => $composableBuilder(
    column: $table.submittedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get metaVersion => $composableBuilder(
    column: $table.metaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncedMetaVersion => $composableBuilder(
    column: $table.syncedMetaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);
}

class $$IncidentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncidentsTable,
          IncidentRow,
          $$IncidentsTableFilterComposer,
          $$IncidentsTableOrderingComposer,
          $$IncidentsTableAnnotationComposer,
          $$IncidentsTableCreateCompanionBuilder,
          $$IncidentsTableUpdateCompanionBuilder,
          (
            IncidentRow,
            BaseReferences<_$AppDatabase, $IncidentsTable, IncidentRow>,
          ),
          IncidentRow,
          PrefetchHooks Function()
        > {
  $$IncidentsTableTableManager(_$AppDatabase db, $IncidentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncidentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncidentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncidentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> tripId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<int> occurredAtMs = const Value.absent(),
                Value<int?> submittedAtMs = const Value.absent(),
                Value<int> metaVersion = const Value.absent(),
                Value<int> syncedMetaVersion = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncidentsCompanion(
                id: id,
                tripId: tripId,
                type: type,
                note: note,
                lat: lat,
                lng: lng,
                occurredAtMs: occurredAtMs,
                submittedAtMs: submittedAtMs,
                metaVersion: metaVersion,
                syncedMetaVersion: syncedMetaVersion,
                ownerId: ownerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> tripId = const Value.absent(),
                required String type,
                Value<String> note = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                required int occurredAtMs,
                Value<int?> submittedAtMs = const Value.absent(),
                Value<int> metaVersion = const Value.absent(),
                Value<int> syncedMetaVersion = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncidentsCompanion.insert(
                id: id,
                tripId: tripId,
                type: type,
                note: note,
                lat: lat,
                lng: lng,
                occurredAtMs: occurredAtMs,
                submittedAtMs: submittedAtMs,
                metaVersion: metaVersion,
                syncedMetaVersion: syncedMetaVersion,
                ownerId: ownerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncidentsTable, IncidentRow>(table),
                  BaseReferences<_$AppDatabase, $IncidentsTable, IncidentRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IncidentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncidentsTable,
      IncidentRow,
      $$IncidentsTableFilterComposer,
      $$IncidentsTableOrderingComposer,
      $$IncidentsTableAnnotationComposer,
      $$IncidentsTableCreateCompanionBuilder,
      $$IncidentsTableUpdateCompanionBuilder,
      (
        IncidentRow,
        BaseReferences<_$AppDatabase, $IncidentsTable, IncidentRow>,
      ),
      IncidentRow,
      PrefetchHooks Function()
    >;
typedef $$EvidenceItemsTableCreateCompanionBuilder =
    EvidenceItemsCompanion Function({
      required String id,
      required String incidentId,
      required String path,
      required String fileName,
      required String mime,
      required int sizeBytes,
      Value<String?> sha256,
      required String state,
      Value<String?> uploadId,
      Value<int> uploadedBytes,
      Value<int> chunkSize,
      required int createdAtMs,
      Value<int?> durationMs,
      Value<int> rowid,
    });
typedef $$EvidenceItemsTableUpdateCompanionBuilder =
    EvidenceItemsCompanion Function({
      Value<String> id,
      Value<String> incidentId,
      Value<String> path,
      Value<String> fileName,
      Value<String> mime,
      Value<int> sizeBytes,
      Value<String?> sha256,
      Value<String> state,
      Value<String?> uploadId,
      Value<int> uploadedBytes,
      Value<int> chunkSize,
      Value<int> createdAtMs,
      Value<int?> durationMs,
      Value<int> rowid,
    });

class $$EvidenceItemsTableFilterComposer
    extends Composer<_$AppDatabase, $EvidenceItemsTable> {
  $$EvidenceItemsTableFilterComposer({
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

  ColumnFilters<String> get incidentId => $composableBuilder(
    column: $table.incidentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadId => $composableBuilder(
    column: $table.uploadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uploadedBytes => $composableBuilder(
    column: $table.uploadedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chunkSize => $composableBuilder(
    column: $table.chunkSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EvidenceItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $EvidenceItemsTable> {
  $$EvidenceItemsTableOrderingComposer({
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

  ColumnOrderings<String> get incidentId => $composableBuilder(
    column: $table.incidentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadId => $composableBuilder(
    column: $table.uploadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uploadedBytes => $composableBuilder(
    column: $table.uploadedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chunkSize => $composableBuilder(
    column: $table.chunkSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EvidenceItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EvidenceItemsTable> {
  $$EvidenceItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get incidentId => $composableBuilder(
    column: $table.incidentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get uploadId =>
      $composableBuilder(column: $table.uploadId, builder: (column) => column);

  GeneratedColumn<int> get uploadedBytes => $composableBuilder(
    column: $table.uploadedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chunkSize =>
      $composableBuilder(column: $table.chunkSize, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );
}

class $$EvidenceItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EvidenceItemsTable,
          EvidenceRow,
          $$EvidenceItemsTableFilterComposer,
          $$EvidenceItemsTableOrderingComposer,
          $$EvidenceItemsTableAnnotationComposer,
          $$EvidenceItemsTableCreateCompanionBuilder,
          $$EvidenceItemsTableUpdateCompanionBuilder,
          (
            EvidenceRow,
            BaseReferences<_$AppDatabase, $EvidenceItemsTable, EvidenceRow>,
          ),
          EvidenceRow,
          PrefetchHooks Function()
        > {
  $$EvidenceItemsTableTableManager(_$AppDatabase db, $EvidenceItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvidenceItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvidenceItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvidenceItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> incidentId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> uploadId = const Value.absent(),
                Value<int> uploadedBytes = const Value.absent(),
                Value<int> chunkSize = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EvidenceItemsCompanion(
                id: id,
                incidentId: incidentId,
                path: path,
                fileName: fileName,
                mime: mime,
                sizeBytes: sizeBytes,
                sha256: sha256,
                state: state,
                uploadId: uploadId,
                uploadedBytes: uploadedBytes,
                chunkSize: chunkSize,
                createdAtMs: createdAtMs,
                durationMs: durationMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String incidentId,
                required String path,
                required String fileName,
                required String mime,
                required int sizeBytes,
                Value<String?> sha256 = const Value.absent(),
                required String state,
                Value<String?> uploadId = const Value.absent(),
                Value<int> uploadedBytes = const Value.absent(),
                Value<int> chunkSize = const Value.absent(),
                required int createdAtMs,
                Value<int?> durationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EvidenceItemsCompanion.insert(
                id: id,
                incidentId: incidentId,
                path: path,
                fileName: fileName,
                mime: mime,
                sizeBytes: sizeBytes,
                sha256: sha256,
                state: state,
                uploadId: uploadId,
                uploadedBytes: uploadedBytes,
                chunkSize: chunkSize,
                createdAtMs: createdAtMs,
                durationMs: durationMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EvidenceItemsTable, EvidenceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EvidenceItemsTable,
                    EvidenceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EvidenceItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EvidenceItemsTable,
      EvidenceRow,
      $$EvidenceItemsTableFilterComposer,
      $$EvidenceItemsTableOrderingComposer,
      $$EvidenceItemsTableAnnotationComposer,
      $$EvidenceItemsTableCreateCompanionBuilder,
      $$EvidenceItemsTableUpdateCompanionBuilder,
      (
        EvidenceRow,
        BaseReferences<_$AppDatabase, $EvidenceItemsTable, EvidenceRow>,
      ),
      EvidenceRow,
      PrefetchHooks Function()
    >;
typedef $$AlertsTableCreateCompanionBuilder = AlertsCompanion Function({
  required String id,
  required String type,
  required String dedupeKey,
  required int occurredAtMs,
  Value<bool> read,
  Value<int?> handledAtMs,
  Value<String?> tripId,
  Value<String?> incidentId,
  Value<String?> code,
  Value<double?> fuelPercent,
  Value<double?> speedKmh,
  Value<int> rowid,
});
typedef $$AlertsTableUpdateCompanionBuilder = AlertsCompanion Function({
  Value<String> id,
  Value<String> type,
  Value<String> dedupeKey,
  Value<int> occurredAtMs,
  Value<bool> read,
  Value<int?> handledAtMs,
  Value<String?> tripId,
  Value<String?> incidentId,
  Value<String?> code,
  Value<double?> fuelPercent,
  Value<double?> speedKmh,
  Value<int> rowid,
});

class $$AlertsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get handledAtMs => $composableBuilder(
    column: $table.handledAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incidentId => $composableBuilder(
    column: $table.incidentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fuelPercent => $composableBuilder(
    column: $table.fuelPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get handledAtMs => $composableBuilder(
    column: $table.handledAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incidentId => $composableBuilder(
    column: $table.incidentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fuelPercent => $composableBuilder(
    column: $table.fuelPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get dedupeKey =>
      $composableBuilder(column: $table.dedupeKey, builder: (column) => column);

  GeneratedColumn<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get read =>
      $composableBuilder(column: $table.read, builder: (column) => column);

  GeneratedColumn<int> get handledAtMs => $composableBuilder(
    column: $table.handledAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<String> get incidentId => $composableBuilder(
    column: $table.incidentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<double> get fuelPercent => $composableBuilder(
    column: $table.fuelPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speedKmh =>
      $composableBuilder(column: $table.speedKmh, builder: (column) => column);
}

class $$AlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertsTable,
          AlertRow,
          $$AlertsTableFilterComposer,
          $$AlertsTableOrderingComposer,
          $$AlertsTableAnnotationComposer,
          $$AlertsTableCreateCompanionBuilder,
          $$AlertsTableUpdateCompanionBuilder,
          (AlertRow, BaseReferences<_$AppDatabase, $AlertsTable, AlertRow>),
          AlertRow,
          PrefetchHooks Function()
        > {
  $$AlertsTableTableManager(_$AppDatabase db, $AlertsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> dedupeKey = const Value.absent(),
                Value<int> occurredAtMs = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<int?> handledAtMs = const Value.absent(),
                Value<String?> tripId = const Value.absent(),
                Value<String?> incidentId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<double?> fuelPercent = const Value.absent(),
                Value<double?> speedKmh = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlertsCompanion(
                id: id,
                type: type,
                dedupeKey: dedupeKey,
                occurredAtMs: occurredAtMs,
                read: read,
                handledAtMs: handledAtMs,
                tripId: tripId,
                incidentId: incidentId,
                code: code,
                fuelPercent: fuelPercent,
                speedKmh: speedKmh,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String dedupeKey,
                required int occurredAtMs,
                Value<bool> read = const Value.absent(),
                Value<int?> handledAtMs = const Value.absent(),
                Value<String?> tripId = const Value.absent(),
                Value<String?> incidentId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<double?> fuelPercent = const Value.absent(),
                Value<double?> speedKmh = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlertsCompanion.insert(
                id: id,
                type: type,
                dedupeKey: dedupeKey,
                occurredAtMs: occurredAtMs,
                read: read,
                handledAtMs: handledAtMs,
                tripId: tripId,
                incidentId: incidentId,
                code: code,
                fuelPercent: fuelPercent,
                speedKmh: speedKmh,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertsTable, AlertRow>(table),
                  BaseReferences<_$AppDatabase, $AlertsTable, AlertRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertsTable,
      AlertRow,
      $$AlertsTableFilterComposer,
      $$AlertsTableOrderingComposer,
      $$AlertsTableAnnotationComposer,
      $$AlertsTableCreateCompanionBuilder,
      $$AlertsTableUpdateCompanionBuilder,
      (AlertRow, BaseReferences<_$AppDatabase, $AlertsTable, AlertRow>),
      AlertRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TripRecordsTableTableManager get tripRecords =>
      $$TripRecordsTableTableManager(_db, _db.tripRecords);
  $$TripPointsTableTableManager get tripPoints =>
      $$TripPointsTableTableManager(_db, _db.tripPoints);
  $$SyncJobsTableTableManager get syncJobs =>
      $$SyncJobsTableTableManager(_db, _db.syncJobs);
  $$IncidentsTableTableManager get incidents =>
      $$IncidentsTableTableManager(_db, _db.incidents);
  $$EvidenceItemsTableTableManager get evidenceItems =>
      $$EvidenceItemsTableTableManager(_db, _db.evidenceItems);
  $$AlertsTableTableManager get alerts =>
      $$AlertsTableTableManager(_db, _db.alerts);
}
