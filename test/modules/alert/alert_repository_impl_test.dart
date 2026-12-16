import 'package:drift/native.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/alert/data/repositories/alert_repository_impl.dart';
import 'package:fleet_companion/modules/alert/data/sources/local/alert_local_source.dart';
import 'package:fleet_companion/shared/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AlertRepositoryImpl repo;
  final t0 = DateTime.utc(2026, 12, 11, 9);
  var now = t0;
  var ids = 0;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = t0;
    ids = 0;
    repo = AlertRepositoryImpl.withOptions(
      AlertLocalSource(db),
      now: () => now,
      newId: () => 'a${++ids}',
    );
  });

  tearDown(() => db.close());

  AlertDraft dtc(DateTime at, [String code = 'P0301']) => AlertDraft(
    type: AlertType.dtc,
    key: 'dtc:$code',
    occurredAt: at,
    tripId: 't1',
    code: code,
    speedKmh: 40,
  );

  const window = Duration(minutes: 30);

  Future<Alert?> raise(AlertDraft d) async =>
      (await repo.raise(d, repeatAfter: window) as Ok<Alert?>).value;

  test('raise lưu và trả cảnh báo; watchAlerts mới nhất trước', () async {
    final a = await raise(dtc(t0));
    expect(
      a,
      Alert(
        id: 'a1',
        type: AlertType.dtc,
        occurredAt: t0,
        tripId: 't1',
        code: 'P0301',
        speedKmh: 40,
      ),
    );
    await raise(dtc(t0.add(const Duration(minutes: 1)), 'P0171'));

    final list = await repo.watchAlerts().first;
    expect(list.map((a) => a.id), ['a2', 'a1']);
  });

  test('cùng khoá trong 30 phút → bỏ (null); sau 30 phút → tạo mới', () async {
    await raise(dtc(t0));
    expect(await raise(dtc(t0.add(const Duration(minutes: 29)))), isNull);
    // Khoá khác không bị chặn.
    expect(
      await raise(dtc(t0.add(const Duration(minutes: 1)), 'P0171')),
      isNotNull,
    );
    expect(await raise(dtc(t0.add(const Duration(minutes: 31)))), isNotNull);
    expect(await repo.watchAlerts().first, hasLength(3));
  });

  test('số chưa đọc: markRead, markAllRead', () async {
    await raise(dtc(t0));
    await raise(dtc(t0, 'P0171'));
    await raise(dtc(t0, 'P0420'));
    expect(await repo.watchUnreadCount().first, 3);

    await repo.markRead('a1');
    expect(await repo.watchUnreadCount().first, 2);

    await repo.markAllRead();
    expect(await repo.watchUnreadCount().first, 0);
  });

  test('markHandled: đánh dấu đã đọc, giữ giờ xử lý lần đầu', () async {
    await raise(dtc(t0));
    now = t0.add(const Duration(minutes: 14));
    await repo.markHandled('a1');
    now = t0.add(const Duration(hours: 1));
    await repo.markHandled('a1');

    final a = (await repo.watchAlert('a1').first)!;
    expect(a.read, isTrue);
    expect(a.handledAt, t0.add(const Duration(minutes: 14)));
  });

  test('linkIncident gắn id sự cố; id không có → watchAlert null', () async {
    await raise(dtc(t0));
    await repo.linkIncident('a1', 'inc1');

    expect((await repo.watchAlert('a1').first)!.incidentId, 'inc1');
    expect(await repo.watchAlert('nope').first, isNull);
  });

  test('dòng có loại lạ (DB từ bản mới hơn) bị bỏ qua', () async {
    await db
        .into(db.alerts)
        .insert(
          AlertsCompanion.insert(
            id: 'x',
            type: 'speeding',
            dedupeKey: 'speeding',
            occurredAtMs: t0.millisecondsSinceEpoch,
          ),
        );
    await raise(dtc(t0));
    expect((await repo.watchAlerts().first).map((a) => a.id), ['a1']);
  });
}
