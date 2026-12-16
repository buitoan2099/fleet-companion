import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/alert/data/mappers/alert_row_mappers.dart';
import 'package:fleet_companion/modules/alert/data/sources/local/alert_local_source.dart';
import 'package:fleet_companion/modules/alert/domain/entities/alert.dart';
import 'package:fleet_companion/modules/alert/domain/repositories/alert_repository.dart';
import 'package:fleet_companion/shared/error/failure_mapper.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

@LazySingleton(as: AlertRepository)
class AlertRepositoryImpl implements AlertRepository {
  AlertRepositoryImpl(AlertLocalSource local) : this.withOptions(local);

  @visibleForTesting
  AlertRepositoryImpl.withOptions(
    this._local, {
    DateTime Function()? now,
    String Function()? newId,
  }) : _now = now ?? DateTime.now,
       _newId = newId ?? const Uuid().v4;

  final AlertLocalSource _local;
  final DateTime Function() _now;
  final String Function() _newId;

  @override
  Stream<List<Alert>> watchAlerts({int limit = 200}) => _local
      .watchLatest(limit)
      .map((rows) => [for (final r in rows) ?r.toEntity()])
      .transform(_storageErrors());

  @override
  Stream<int> watchUnreadCount() =>
      _local.watchUnreadCount().transform(_storageErrors());

  @override
  Stream<Alert?> watchAlert(String id) => _local
      .watchById(id)
      .map((row) => row?.toEntity())
      .transform(_storageErrors());

  /// Kiểm trùng và ghi trong một transaction → hai lần gọi sát nhau (vd hai
  /// lần đọc telemetry) không cùng thấy "chưa có" rồi cùng ghi.
  @override
  Future<Result<Alert?>> raise(
    AlertDraft draft, {
    required Duration repeatAfter,
  }) => guardDatabase(
    () => _local.transaction(() async {
      final at = draft.occurredAt.millisecondsSinceEpoch;
      final since = at - repeatAfter.inMilliseconds;
      if (await _local.findRecent(draft.key, since) != null) return null;
      return (await _local.insert(draft.toCompanion(_newId()))).toEntity();
    }),
  );

  @override
  Future<Result<Unit>> markRead(String id) => guardDatabase(() async {
    await _local.markRead(id);
    return unit;
  });

  @override
  Future<Result<Unit>> markAllRead() => guardDatabase(() async {
    await _local.markAllRead();
    return unit;
  });

  @override
  Future<Result<Unit>> markHandled(String id) => guardDatabase(() async {
    await _local.markHandled(id, _now().millisecondsSinceEpoch);
    return unit;
  });

  @override
  Future<Result<Unit>> linkIncident(String id, String incidentId) =>
      guardDatabase(() async {
        await _local.setIncident(id, incidentId);
        return unit;
      });
}

/// Lỗi đọc DB trong stream → [StorageFailure] (cùng mô hình lỗi với
/// `guardDatabase`); Cubit không phải biết exception của Drift.
StreamTransformer<T, T> _storageErrors<T>() => StreamTransformer.fromHandlers(
  handleError: (error, stack, sink) =>
      sink.addError(error is Failure ? error : StorageFailure('$error'), stack),
);
