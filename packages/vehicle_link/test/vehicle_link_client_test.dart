import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vehicle_link/src/vehicle_link_api.g.dart';
import 'package:vehicle_link/src/vehicle_link_client.dart';

/// HostApi giả: thay cho native thật (Kotlin/Swift) khi chạy `flutter test`.
/// Đưa vào qua constructor `VehicleLinkClient(hostApi: ...)`.
class _MockHostApi extends Mock implements VehicleLinkHostApi {}

VehicleInfo _fakeInfo() => VehicleInfo(
  vin: 'MHFXW42G8M4000001',
  model: 'Toyota Vios',
  plate: '51H-123.45',
  fuelCapacityL: 42,
);

TelemetrySnapshot _fakeTelemetry() => TelemetrySnapshot(
  speedKmh: 55.5,
  rpm: 2576,
  fuelPercent: 61,
  coolantC: 90,
  dtcCodes: ['P0301'],
  timestampMs: 1700000000000,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockHostApi host;
  late VehicleLinkClient client;

  setUpAll(() {
    // mocktail cần giá trị mặc định cho kiểu enum khi dùng any()
    registerFallbackValue(SourceType.simulator);
    registerFallbackValue(DrivingScenario.city);
  });

  setUp(() {
    host = _MockHostApi();
    client = VehicleLinkClient(hostApi: host);
  });

  tearDown(() => client.dispose());

  // ---------------------------------------------------------------------------
  group('Dart → native (HostApi)', () {
    test('connect() mặc định: simulator + city', () async {
      when(() => host.connect(any(), any(), any())).thenAnswer((_) async {});

      await client.connect();

      verify(
        () => host.connect(SourceType.simulator, DrivingScenario.city, null),
      ).called(1);
    });

    test('connect() chuyển đúng tham số xuống native', () async {
      when(() => host.connect(any(), any(), any())).thenAnswer((_) async {});

      await client.connect(
        source: SourceType.ble,
        scenario: DrivingScenario.incident,
        deviceId: 'AA:BB:CC:DD:EE:FF',
      );

      verify(
        () => host.connect(
          SourceType.ble,
          DrivingScenario.incident,
          'AA:BB:CC:DD:EE:FF',
        ),
      ).called(1);
      verifyNoMoreInteractions(host);
    });

    test('disconnect() gọi xuống native', () async {
      when(() => host.disconnect()).thenAnswer((_) async {});

      await client.disconnect();

      verify(() => host.disconnect()).called(1);
    });

    test('isConnected() trả đúng giá trị native', () async {
      when(() => host.isConnected()).thenAnswer((_) async => true);

      expect(await client.isConnected(), isTrue);
    });

    test('getVehicleInfo() trả đúng dữ liệu native', () async {
      when(() => host.getVehicleInfo()).thenAnswer((_) async => _fakeInfo());

      final info = await client.getVehicleInfo();

      expect(info.vin, 'MHFXW42G8M4000001');
      expect(info.vin.length, 17);
      expect(info.fuelCapacityL, 42);
    });

    test('readTelemetry() trả đúng dữ liệu native', () async {
      when(() => host.readTelemetry())
          .thenAnswer((_) async => _fakeTelemetry());

      final t = await client.readTelemetry();

      expect(t.speedKmh, 55.5);
      expect(t.rpm, 2576);
      expect(t.dtcCodes, ['P0301']);
    });
  });

  // ---------------------------------------------------------------------------
  group('Lỗi từ native', () {
    test('NOT_CONNECTED được ném nguyên vẹn lên tầng trên', () async {
      // thenAnswer + async throw: lỗi nằm TRONG Future, giống hàm Pigeon thật.
      // thenThrow ném đồng bộ ngay khi gọi → test vỡ trước khi expectLater kịp bắt.
      when(() => host.readTelemetry()).thenAnswer(
        (_) async => throw PlatformException(
          code: 'NOT_CONNECTED',
          message: 'Chưa kết nối xe',
        ),
      );

      await expectLater(
        client.readTelemetry(),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'NOT_CONNECTED',
          ),
        ),
      );
    });

    test('NOT_SUPPORTED khi connect BLE', () async {
      when(() => host.connect(any(), any(), any())).thenAnswer(
        (_) async => throw PlatformException(
          code: 'NOT_SUPPORTED',
          message: 'BLE chưa hỗ trợ',
        ),
      );

      await expectLater(
        client.connect(source: SourceType.ble),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'NOT_SUPPORTED',
          ),
        ),
      );
    });
  });

  // ---------------------------------------------------------------------------
  group('native → Dart (FlutterApi)', () {
    test('onConnectionChanged → stream phát sự kiện đúng thứ tự', () async {
      final events = <ConnectionEvent>[];
      final sub = client.connectionChanges.listen(events.add);

      client
        ..onConnectionChanged(true, null)
        ..onConnectionChanged(false, 'user');
      await pumpEventQueue();

      expect(events.map((e) => e.connected), [true, false]);
      expect(events.first.reason, isNull);
      expect(events.last.reason, 'user');
      await sub.cancel();
    });

    test('broadcast: nhiều nơi cùng nghe đều nhận được', () async {
      final a = <bool>[];
      final b = <bool>[];
      final subA = client.connectionChanges.listen((e) => a.add(e.connected));
      final subB = client.connectionChanges.listen((e) => b.add(e.connected));

      client.onConnectionChanged(true, null);
      await pumpEventQueue();

      expect(a, [true]);
      expect(b, [true]);
      await subA.cancel();
      await subB.cancel();
    });

    test('tin nhắn thật từ native (qua channel) đến được client', () async {
      // Constructor đã gọi VehicleLinkFlutterApi.setUp(this) → giả lập native gửi tin nhắn.
      final events = <ConnectionEvent>[];
      final sub = client.connectionChanges.listen(events.add);

      await _sendFromNative(true, null);
      await pumpEventQueue();

      expect(events, hasLength(1));
      expect(events.single.connected, isTrue);
      await sub.cancel();
    });

    test('sau dispose() không còn nhận tin nhắn từ native', () async {
      client.dispose(); // setUp(null) → gỡ handler
      // Không còn handler: tin nhắn bị engine giữ lại, native không nhận được reply.

      final reply = await _sendFromNative(true, null);

      expect(
        reply,
        isNull,
        reason: 'Không còn handler nào → native nhận reply null',
      );
    });
  });
  // ---------------------------------------------------------------------------
  group('native -> Dart (EventChannel telemetry)', () {
    test('telemetry gọi openTelemetry đúng một lần dù đọc nhiều lần', () {
      var opened = 0;
      final client = VehicleLinkClient(
        hostApi: host,
        openTelemetry: () {
          opened++;
          return const Stream.empty();
        },
      );
      client.telemetry;
      client.telemetry;
      expect(opened, 1);
    });

    test('phát lại đúng snapshot từ nguồn', () async {
      final source = StreamController<TelemetrySnapshot>.broadcast();
      final client = VehicleLinkClient(
        hostApi: host,
        openTelemetry: () => source.stream,
      );
      final snap = TelemetrySnapshot(
        speedKmh: 42,
        rpm: 2100,
        fuelPercent: 61,
        coolantC: 90,
        dtcCodes: const [],
        timestampMs: 1,
      );
      final got = client.telemetry.first;
      source.add(snap);
      expect(await got, snap);
    });
  });

  // ---------------------------------------------------------------------------
  group('Vị trí + chuyến đi', () {
    TripStatus status() => TripStatus(
      tripId: 't1',
      startedAtMs: 1,
      lastSeq: 3,
      state: TripState.recording,
      pausedMs: 0,
    );
    TrackPoint point(int seq) =>
        TrackPoint(seq: seq, lat: 10, lng: 106, timestampMs: seq * 1000);
    final config = TripConfig(
      intervalMs: 1000,
      distanceFilterM: 10,
      notificationTitle: 'Recording',
      notificationText: 'Trip in progress',
      stopLabel: 'Stop',
      interruptedTitle: 'Trip interrupted',
      interruptedText: 'Recording stopped',
    );

    test(
      'requestLocationPermission chuyển cờ background xuống native',
      () async {
        final granted = LocationPermissionStatus(
          access: LocationAccess.always,
          precise: true,
          serviceEnable: true,
        );
        when(() => host.requestLocationPermission(any()))
            .thenAnswer((_) async => granted);

        expect(
          await client.requestLocationPermission(background: true),
          granted,
        );
        verify(() => host.requestLocationPermission(true)).called(1);
      },
    );

    test(
      'quyền thông báo: check / request chuyển thẳng xuống native',
      () async {
        when(() => host.checkNotificationPermission())
            .thenAnswer((_) async => NotificationAccess.denied);
        when(() => host.requestNotificationPermission())
            .thenAnswer((_) async => NotificationAccess.granted);

        expect(
          await client.checkNotificationPermission(),
          NotificationAccess.denied,
        );
        expect(
          await client.requestNotificationPermission(),
          NotificationAccess.granted,
        );
      },
    );

    test('startTrip / stopTrip / currentTrip gọi đúng HostApi', () async {
      when(() => host.startTrip(config)).thenAnswer((_) async => 't1');
      when(() => host.stopTrip()).thenAnswer((_) async {});
      when(() => host.currentTrip()).thenAnswer((_) async => status());

      expect(await client.startTrip(config), 't1');
      expect(await client.currentTrip(), status());
      await client.stopTrip();
      verify(() => host.stopTrip()).called(1);
    });

    test('readTrackPoints mặc định afterSeq 0, limit 1000', () async {
      when(() => host.readTrackPoints(any(), any(), any()))
          .thenAnswer((_) async => [point(1)]);

      expect(await client.readTrackPoints('t1'), [point(1)]);
      verify(() => host.readTrackPoints('t1', 0, 1000)).called(1);
    });

    test('listTripJournals / deleteTripJournal gọi đúng HostApi', () async {
      when(() => host.listTripJournals()).thenAnswer((_) async => ['t1', 't2']);
      when(() => host.deleteTripJournal(any())).thenAnswer((_) async {});

      expect(await client.listTripJournals(), ['t1', 't2']);
      await client.deleteTripJournal('t1');
      verify(() => host.deleteTripJournal('t1')).called(1);
    });

    test('resumeTrip gửi config, lỗi native giữ code', () async {
      when(() => host.resumeTrip(config)).thenAnswer((_) async {});
      await client.resumeTrip(config);
      verify(() => host.resumeTrip(config)).called(1);

      when(() => host.resumeTrip(config))
          .thenAnswer((_) async => throw PlatformException(code: 'NO_TRIP'));
      await expectLater(
        client.resumeTrip(config),
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'NO_TRIP'),
        ),
      );
    });

    test('consumeOpenTripRequest trả đúng giá trị native', () async {
      when(() => host.consumeOpenTripRequest()).thenAnswer((_) async => true);

      expect(await client.consumeOpenTripRequest(), isTrue);
      verify(() => host.consumeOpenTripRequest()).called(1);
    });

    test('deleteTripJournal chuyến chưa kết thúc → TRIP_ACTIVE', () async {
      when(
        () => host.deleteTripJournal(any()),
      ).thenAnswer((_) async => throw PlatformException(code: 'TRIP_ACTIVE'));

      await expectLater(
        client.deleteTripJournal('t1'),
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'TRIP_ACTIVE'),
        ),
      );
    });

    test('startTrip lỗi native → PlatformException giữ code', () async {
      when(() => host.startTrip(config))
          .thenAnswer((_) async => throw PlatformException(code: 'GPS_OFF'));

      await expectLater(
        client.startTrip(config),
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'GPS_OFF'),
        ),
      );
    });

    test('onTripStatusChanged → tripStatusChanges phát (kể cả null)', () async {
      final got = client.tripStatusChanges.take(2).toList();
      client
        ..onTripStatusChanged(status())
        ..onTripStatusChanged(null);
      expect(await got, [status(), null]);
    });

    test('trackPoints mở EventChannel đúng một lần và phát lại điểm', () async {
      var opened = 0;
      final source = StreamController<TrackPoint>.broadcast();
      final c = VehicleLinkClient(
        hostApi: host,
        openTrackPoints: () {
          opened++;
          return source.stream;
        },
      );
      final got = c.trackPoints.first;
      c.trackPoints;
      source.add(point(1));
      expect(await got, point(1));
      expect(opened, 1);
      c.dispose();
      await source.close();
    });
  });

  group('Bluetooth', () {
    BleDevice device(String id, {bool obd = true}) =>
        BleDevice(id: id, name: 'OBDII', rssi: -60, likelyObd: obd);

    test('bluetoothState / requestBluetoothPermission chuyển thẳng', () async {
      when(() => host.bluetoothState())
          .thenAnswer((_) async => BluetoothState.off);
      when(() => host.requestBluetoothPermission())
          .thenAnswer((_) async => true);

      expect(await client.bluetoothState(), BluetoothState.off);
      expect(await client.requestBluetoothPermission(), isTrue);
    });

    test('startBleScan đổi Duration sang ms (mặc định 15 s)', () async {
      when(() => host.startBleScan(any())).thenAnswer((_) async {});
      when(() => host.stopBleScan()).thenAnswer((_) async {});

      await client.startBleScan();
      await client.startBleScan(timeout: const Duration(seconds: 5));
      await client.stopBleScan();

      verify(() => host.startBleScan(15000)).called(1);
      verify(() => host.startBleScan(5000)).called(1);
      verify(() => host.stopBleScan()).called(1);
    });

    test('startBleScan: BLUETOOTH_OFF được ném nguyên vẹn', () async {
      when(
        () => host.startBleScan(any()),
      ).thenAnswer((_) async => throw PlatformException(code: 'BLUETOOTH_OFF'));

      await expectLater(
        client.startBleScan(),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'BLUETOOTH_OFF',
          ),
        ),
      );
    });

    test('bleDevices mở EventChannel đúng một lần', () async {
      var opened = 0;
      final source = StreamController<List<BleDevice>>.broadcast();
      final c = VehicleLinkClient(
        hostApi: host,
        openBleDevices: () {
          opened++;
          return source.stream;
        },
      );
      final got = c.bleDevices.first;
      c.bleDevices;
      source.add([device('a'), device('b', obd: false)]);
      expect((await got).map((d) => d.id), ['a', 'b']);
      expect(opened, 1);
      c.dispose();
      await source.close();
    });
  });
}

/// Giả lập Kotlin/Swift gọi `flutterApi.onConnectionChanged(...)`:
/// mã hoá tham số bằng codec của Pigeon rồi đẩy vào kênh như native thật.
Future<ByteData?> _sendFromNative(bool connected, String? reason) async {
  const channel =
      'dev.flutter.pigeon.vehicle_link.VehicleLinkFlutterApi.onConnectionChanged';
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  ByteData? reply;
  await messenger.handlePlatformMessage(
    channel,
    VehicleLinkFlutterApi.pigeonChannelCodec.encodeMessage(<Object?>[
      connected,
      reason,
    ]),
    (data) => reply = data,
  );
  return reply;
}
