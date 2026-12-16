import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/alerts/alert_detail/bloc/alert_detail_cubit.dart';
import 'package:fleet_companion/features/alerts/alerts/bloc/alerts_cubit.dart';
import 'package:fleet_companion/features/alerts/badge/bloc/alert_badge_cubit.dart';
import 'package:fleet_companion/modules/alert/alert.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/modules/trip/trip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAlerts extends Mock implements AlertRepository;

class _MockMonitor extends Mock implements AlertMonitor;

class _MockHistory extends Mock implements TripHistoryRepository;

class _MockEvidence extends Mock implements EvidenceRepository;

void main() {
  final t0 = DateTime.utc(2026, 12, 11, 9);
  final dtc = Alert(
    id: 'a1',
    type: AlertType.dtc,
    occurredAt: t0,
    tripId: 't1',
    code: 'P0301',
  );
  final fuel = Alert(
    id: 'a2',
    type: AlertType.lowFuel,
    occurredAt: t0,
    read: true,
    fuelPercent: 14,
  );

  TrackPoint point(int seq, int secondsFromT0) => TrackPoint(
    seq: seq,
    lat: 10 + seq / 1000,
    lng: 106,
    recordedAt: t0.add(Duration(seconds: secondsFromT0)),
  );

  late _MockAlerts alerts;
  setUp(() => alerts = _MockAlerts());

  group('AlertsCubit', () {
    late _MockEvidence evidence;
    Incident incident(String id, DateTime at, {bool submitted = true}) =>
        Incident(
          id: id,
          type: IncidentType.other,
          occurredAt: at,
          submittedAt: submitted ? at : null,
        );
    setUp(() {
      evidence = _MockEvidence();
      when(evidence.watchIncidents)
          .thenAnswer((_) => const Stream<List<IncidentOverview>>.empty());
    });

    blocTest<AlertsCubit, AlertsState>(
      'nghe danh sách; bật "chưa đọc"',
      setUp: () =>
          when(() => alerts.watchAlerts())
              .thenAnswer((_) => Stream.value([dtc, fuel])),
      build: () => AlertsCubit(alerts, evidence),
      act: (c) async {
        await pumpEventQueue();
        c.setTab(AlertsTab.unread);
      },
      expect: () => [
        AlertsState(alerts: [dtc, fuel], loading: false),
        AlertsState(alerts: [dtc, fuel], loading: false, tab: AlertsTab.unread),
      ],
    );

    blocTest<AlertsCubit, AlertsState>(
      'nghe sự cố, bỏ nháp rỗng',
      setUp: () {
        when(() => alerts.watchAlerts())
            .thenAnswer((_) => const Stream<List<Alert>>.empty());
        when(evidence.watchIncidents).thenAnswer(
          (_) => Stream.value([
            IncidentOverview(incident: incident('empty', t0, submitted: false)),
            IncidentOverview(incident: incident('sent', t0), fileCount: 1),
          ]),
        );
      },
      build: () => AlertsCubit(alerts, evidence),
      act: (_) => pumpEventQueue(),
      expect: () => [
        isA<AlertsState>().having(
          (s) => s.incidents.map((i) => i.incident.id),
          'incidents',
          ['sent'],
        ),
      ],
    );

    test('visible: Tất cả trộn theo thời gian, bỏ sự cố đã gắn cảnh báo', () {
      final later = t0.add(const Duration(hours: 1));
      final earlier = t0.subtract(const Duration(hours: 1));
      final state = AlertsState(
        alerts: [
          dtc.copyWith(incidentId: 'linked'),
          fuel,
        ],
        incidents: [
          IncidentOverview(incident: incident('new', later)),
          IncidentOverview(incident: incident('linked', t0)),
          IncidentOverview(incident: incident('old', earlier)),
        ],
        loading: false,
      );
      String idOf(AlertsEntry e) => switch (e) {
        AlertEntry(:final alert) => alert.id,
        IncidentEntry(:final item) => item.incident.id,
      };
      expect(state.visible.map(idOf), ['new', 'a1', 'a2', 'old']);
      expect(state.copyWith(tab: AlertsTab.unread).visible.map(idOf), ['a1']);
      expect(state.copyWith(tab: AlertsTab.incidents).visible.map(idOf), [
        'new',
        'linked',
        'old',
      ]);
      expect(state.hasUnread, isTrue);
      expect(AlertsState(alerts: [fuel]).hasUnread, isFalse);
    });

    blocTest<AlertsCubit, AlertsState>(
      'stream lỗi → failure, hết loading',
      setUp: () =>
          when(() => alerts.watchAlerts())
              .thenAnswer((_) => Stream.error(const StorageFailure('db'))),
      build: () => AlertsCubit(alerts, evidence),
      act: (_) => pumpEventQueue(),
      expect: () => [
        const AlertsState(loading: false, failure: StorageFailure('db')),
      ],
    );
  });

  group('AlertBadgeCubit', () {
    blocTest<AlertBadgeCubit, AlertBadgeState>(
      'số chưa đọc + cảnh báo mới',
      setUp: () {
        when(alerts.watchUnreadCount).thenAnswer((_) => Stream.value(3));
      },
      build: () {
        final monitor = _MockMonitor();
        when(monitor.watchRaised).thenAnswer((_) => Stream.value(dtc));
        return AlertBadgeCubit(alerts, monitor);
      },
      act: (_) => pumpEventQueue(),
      expect: () => [
        const AlertBadgeState(unread: 3),
        AlertBadgeState(unread: 3, latest: dtc),
      ],
    );
  });

  group('AlertDetailCubit', () {
    late _MockHistory history;
    late _MockEvidence evidence;
    late StreamController<Alert?> alert;

    setUp(() {
      history = _MockHistory();
      evidence = _MockEvidence();
      alert = StreamController.broadcast();
      when(() => alerts.watchAlert('a1')).thenAnswer((_) => alert.stream);
      when(() => alerts.markRead('a1')).thenAnswer((_) async => const Ok(unit));
      when(() => history.getTrip('t1')).thenAnswer((_) async => const Ok(null));
    });

    tearDown(() => alert.close());

    test('pointsAround giữ ±2 phút; nearest chọn điểm gần nhất', () {
      final points = [
        point(1, -150),
        point(2, -120),
        point(3, 10),
        point(4, 125),
      ];
      final around = AlertDetailCubit.pointsAround(points, t0);
      expect(around.map((p) => p.seq), [2, 3]);
      expect(AlertDetailCubit.nearest(around, t0)?.seq, 3);
      expect(AlertDetailCubit.nearest(const [], t0), isNull);
    });

    test('open: đánh dấu đã đọc, đọc lộ trình quanh thời điểm', () async {
      when(() => history.loadPoints('t1')).thenAnswer(
        (_) async => Ok([point(1, -300), point(2, -60), point(3, 5)]),
      );
      when(() => history.getTrip('t1'))
          .thenAnswer((_) async => Ok(TripSummary(id: 't1', startedAt: t0)));
      final cubit = AlertDetailCubit(alerts, history, evidence);
      addTearDown(cubit.close);

      await cubit.open('a1');
      alert.add(dtc);
      await pumpEventQueue();

      verify(() => alerts.markRead('a1')).called(1);
      expect(cubit.state.loaded, isTrue);
      expect(cubit.state.trackLoading, isFalse);
      expect(cubit.state.track.map((p) => p.seq), [2, 3]);
      expect(cubit.state.at?.seq, 3);
      expect(cubit.state.tripAvailable, isTrue);

      // Stream phát lại (vd vừa đánh dấu đã đọc) → không đọc lại lộ trình.
      alert.add(dtc.copyWith(read: true));
      await pumpEventQueue();
      verify(() => history.loadPoints('t1')).called(1);
    });

    test('không có cảnh báo → loaded, alert null', () async {
      final cubit = AlertDetailCubit(alerts, history, evidence);
      addTearDown(cubit.close);
      await cubit.open('a1');
      alert.add(null);
      await pumpEventQueue();
      expect(cubit.state.loaded, isTrue);
      expect(cubit.state.alert, isNull);
    });

    test(
      'incident: chưa có → tạo sự cố ở điểm gần nhất rồi gắn vào cảnh báo',
      () async {
        when(() => history.loadPoints('t1'))
            .thenAnswer((_) async => Ok([point(7, 3)]));
        when(
          () => evidence.createIncident(
            type: IncidentType.dtc,
            tripId: 't1',
            lat: 10.007,
            lng: 106,
          ),
        ).thenAnswer((_) async => const Ok('inc1'));
        when(() => alerts.linkIncident('a1', 'inc1'))
            .thenAnswer((_) async => const Ok(unit));
        when(() => evidence.watchEvidence('inc1'))
            .thenAnswer((_) => const Stream.empty());
        final cubit = AlertDetailCubit(alerts, history, evidence);
        addTearDown(cubit.close);
        await cubit.open('a1');
        alert.add(dtc);
        await pumpEventQueue();

        expect(await cubit.incident(), const Ok('inc1'));
        verify(() => alerts.linkIncident('a1', 'inc1')).called(1);

        // Đã gắn → dùng lại, không tạo thêm.
        alert.add(dtc.copyWith(incidentId: 'inc1'));
        await pumpEventQueue();
        expect(await cubit.incident(), const Ok('inc1'));
        verify(
          () => evidence.createIncident(
            type: IncidentType.dtc,
            tripId: 't1',
            lat: 10.007,
            lng: 106,
          ),
        ).called(1);
      },
    );
  });

  group('AlertDetailState bằng chứng', () {
    Evidence file(EvidenceState state, {bool draft = false}) => Evidence(
      id: '$state$draft',
      incidentId: 'inc1',
      fileName: 'a.jpg',
      kind: EvidenceKind.photo,
      sizeBytes: 1,
      state: state,
      uploadedBytes: 0,
      createdAt: DateTime.utc(2026, 12, 11),
      draft: draft,
    );

    test('nháp: không tính là đang tải', () {
      final s = AlertDetailState(
        evidence: [file(EvidenceState.hashed, draft: true)],
      );
      expect(s.uploadingCount, 0);
      expect(s.draft, isTrue);
    });

    test('đã gửi: file chờ / đang tải được đếm, verified thì không', () {
      final s = AlertDetailState(
        evidence: [
          file(EvidenceState.hashed),
          file(EvidenceState.uploading),
          file(EvidenceState.verified),
        ],
      );
      expect(s.uploadingCount, 2);
      expect(s.draft, isFalse);
    });
  });
}
