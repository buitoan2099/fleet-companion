import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/modules/vehicle/data/repositories/vehicle_repository_impl.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vehicle_link/vehicle_link.dart' as link;

import '../../helpers/fake_key_value_store.dart';

class _MockClient extends Mock implements link.VehicleLinkClient;

const _info = VehicleInfo(
  vin: 'MHFXW42G8M4000001',
  model: 'Toyota Vios',
  plate: '51H-123.45',
  fuelCapacityL: 42,
);

link.VehicleInfo _linkInfo() => link.VehicleInfo(
  vin: 'MHFXW42G8M4000001',
  model: 'Toyota Vios',
  plate: '51H-123.45',
  fuelCapacityL: 42,
);

void main() {
  late _MockClient client;
  late StreamController<link.ConnectionEvent> native;
  late VehicleRepositoryImpl repo;
  late FakeKeyValueStore store;

  setUpAll(() {
    registerFallbackValue(link.SourceType.simulator);
    registerFallbackValue(link.DrivingScenario.city);
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    client = _MockClient();
    store = FakeKeyValueStore();
    native = StreamController<link.ConnectionEvent>.broadcast();
    when(() => client.connectionChanges).thenAnswer((_) => native.stream);
    when(
      () => client.connect(
        source: any(named: 'source'),
        scenario: any(named: 'scenario'),
        deviceId: any(named: 'deviceId'),
      ),
    ).thenAnswer((_) async {});
    when(() => client.getVehicleInfo()).thenAnswer((_) async => _linkInfo());
    when(() => client.disconnect()).thenAnswer((_) async {});
    repo = VehicleRepositoryImpl(client, store);
    clearInteractions(client); // bỏ lần disconnect() lúc khởi tạo
  });

  tearDown(() async {
    await repo.dispose();
    await native.close();
  });

  test(
    'khởi tạo: ngắt native còn sót (hot restart), trạng thái disconnected',
    () async {
      final fresh = VehicleRepositoryImpl(client, store);

      verify(() => client.disconnect()).called(1);
      expect(fresh.connection, const VehicleConnection.disconnected());
      await fresh.dispose();
    },
  );

  test('watchConnection: phát trạng thái hiện tại ngay, rồi connecting → connected', () async {
    final states = <VehicleConnection>[];
    final sub = repo.watchConnection().listen(states.add);

    await repo.connect(scenario: DrivingScenario.highway);
    await Future<void>.delayed(Duration.zero);

    expect(states, [
      const VehicleConnection.disconnected(),
      const VehicleConnection.connecting(
        source: VehicleSourceType.simulator,
        scenario: DrivingScenario.highway,
      ),
      const VehicleConnection.connected(
        source: VehicleSourceType.simulator,
        scenario: DrivingScenario.highway,
        info: _info,
      ),
    ]);
    await sub.cancel();
  });

  test(
    'connect OK nhưng getVehicleInfo lỗi → ngắt native, disconnected(failure)',
    () async {
      when(() => client.getVehicleInfo())
          .thenAnswer((_) async => throw PlatformException(code: 'IO'));

      final r = await repo.connect();

      expect(r.failureOrNull, isA<NativeFailure>());
      expect(
        repo.connection,
        isA<VehicleDisconnected>().having(
          (c) => c.failure,
          'failure',
          isA<NativeFailure>(),
        ),
      );
      verify(() => client.disconnect()).called(1);
    },
  );

  test('NOT_SUPPORTED (BLE) → disconnected(NotSupportedFailure)', () async {
    when(
      () => client.connect(
        source: any(named: 'source'),
        scenario: any(named: 'scenario'),
        deviceId: any(named: 'deviceId'),
      ),
    ).thenAnswer((_) async => throw PlatformException(code: 'NOT_SUPPORTED'));

    final r = await repo.connect(source: VehicleSourceType.ble);

    expect(r.failureOrNull, isA<NotSupportedFailure>());
    expect(
      repo.connection,
      isA<VehicleDisconnected>().having(
        (c) => c.failure,
        'failure',
        isA<NotSupportedFailure>(),
      ),
    );
  });

  test(
    'disconnect trong lúc đang connecting → không nhảy sang connected',
    () async {
      final gate = Completer<void>();
      when(
        () => client.connect(
          source: any(named: 'source'),
          scenario: any(named: 'scenario'),
          deviceId: any(named: 'deviceId'),
        ),
      ).thenAnswer((_) => gate.future);

      final pending = repo.connect();
      expect(repo.connection, isA<VehicleConnecting>());

      await repo.disconnect();
      gate.complete(); // native kết nối xong "muộn"
      final r = await pending;

      expect(r.failureOrNull, isA<CancelledFailure>());
      expect(repo.connection, const VehicleConnection.disconnected());
      verify(() => client.disconnect())
          .called(2); // disconnect() + dọn kết nối đến muộn
    },
  );

  test('đang connected → gọi connect lần nữa bị bỏ qua', () async {
    await repo.connect();
    await repo.connect();

    verify(
      () => client.connect(
        source: any(named: 'source'),
        scenario: any(named: 'scenario'),
        deviceId: any(named: 'deviceId'),
      ),
    ).called(1);
  });

  test('native báo mất kết nối → disconnected(lost: true)', () async {
    await repo.connect();

    native.add(
      const link.ConnectionEvent(connected: false, reason: 'link_lost'),
    );
    await Future<void>.delayed(Duration.zero);

    expect(repo.connection, const VehicleConnection.disconnected(lost: true));
  });

  test('đọc telemetry NOT_CONNECTED khi đang connected → lost', () async {
    await repo.connect();
    when(
      () => client.readTelemetry(),
    ).thenAnswer((_) async => throw PlatformException(code: 'NOT_CONNECTED'));

    final r = await repo.readTelemetry();

    expect(r.failureOrNull, isA<NotConnectedFailure>());
    expect(repo.connection, const VehicleConnection.disconnected(lost: true));
  });

  test('readTelemetry: map TelemetrySnapshot → Telemetry', () async {
    when(() => client.readTelemetry()).thenAnswer(
      (_) async => link.TelemetrySnapshot(
        speedKmh: 54.5,
        rpm: 2544,
        fuelPercent: 61,
        coolantC: 80,
        dtcCodes: ['P0301'],
        timestampMs: 1796368800000,
      ),
    );

    final t = (await repo.readTelemetry()).valueOrNull!;

    expect(t.speedKmh, 54.5);
    expect(t.dtcCodes, ['P0301']);
    expect(t.readAt, DateTime.fromMillisecondsSinceEpoch(1796368800000));
  });

  group('watchTelemetry', () {
    late StreamController<link.TelemetrySnapshot> snapshots;

    link.TelemetrySnapshot snapshot(double speed) => link.TelemetrySnapshot(
      speedKmh: speed,
      rpm: 2544,
      fuelPercent: 61,
      coolantC: 80,
      dtcCodes: ['P0301'],
      timestampMs: 1796368800000,
    );

    setUp(() {
      snapshots = StreamController<link.TelemetrySnapshot>.broadcast();
      when(() => client.telemetry).thenAnswer((_) => snapshots.stream);
    });

    tearDown(() => snapshots.close());

    test('map từng TelemetrySnapshot → Telemetry, đúng thứ tự', () async {
      // Nghe trước rồi mới phát: broadcast bỏ sự kiện khi chưa có người nghe.
      final got = repo.watchTelemetry().map((t) => t.speedKmh).take(2).toList();
      snapshots
        ..add(snapshot(54.5))
        ..add(snapshot(55));
      expect(await got, [54.5, 55]);
    });

    test('đọc chung một stream của client (không mở kênh mới)', () async {
      final a = repo.watchTelemetry().listen((_) {});
      final b = repo.watchTelemetry().listen((_) {});
      await Future<void>.delayed(Duration.zero);
      expect(snapshots.hasListener, isTrue);
      await a.cancel();
      await b.cancel();
      // Hết người nghe → stream của client được huỷ → native onCancel.
      expect(snapshots.hasListener, isFalse);
    });
  });

  group('setTelemetryPeriod', () {
    test('gọi client đúng chu kỳ → Ok', () async {
      when(() => client.setTelemetryPeriod(500)).thenAnswer((_) async {});
      final r = await repo.setTelemetryPeriod(500);
      expect(r, const Ok(unit));
      verify(() => client.setTelemetryPeriod(500)).called(1);
    });

    test('native lỗi → Err, không ném', () async {
      when(
        () => client.setTelemetryPeriod(any()),
      ).thenAnswer((_) async => throw PlatformException(code: 'NOT_SUPPORTED'));
      final r = await repo.setTelemetryPeriod(500);
      expect(r, isA<Err<Unit>>());
    });
  });

  group('Bluetooth', () {
    test('BLE connect: gửi deviceId, thành công → lưu lastBleDevice', () async {
      expect(repo.lastBleDevice, isNull);

      await repo.connect(source: VehicleSourceType.ble, deviceId: 'AA:BB');

      verify(
        () => client.connect(
          source: link.SourceType.ble,
          deviceId: 'AA:BB',
        ),
      ).called(1);
      // BLE: native đặt model = tên thiết bị.
      expect(repo.lastBleDevice, (id: 'AA:BB', name: 'Toyota Vios'));
    });

    test('simulator không ghi lastBleDevice', () async {
      await repo.connect();
      expect(repo.lastBleDevice, isNull);
    });

    test(
      'mất kết nối rồi native báo "reconnected" → connected như cũ',
      () async {
        await repo.connect(source: VehicleSourceType.ble, deviceId: 'AA:BB');
        final before = repo.connection;

        native.add(
          const link.ConnectionEvent(connected: false, reason: 'lost'),
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          repo.connection,
          const VehicleConnection.disconnected(lost: true),
        );

        native.add(
          const link.ConnectionEvent(connected: true, reason: 'reconnected'),
        );
        await Future<void>.delayed(Duration.zero);
        expect(repo.connection, before);
      },
    );

    test('người dùng đã ngắt → connected=true đến muộn bị bỏ qua', () async {
      await repo.connect(source: VehicleSourceType.ble, deviceId: 'AA:BB');
      await repo.disconnect();

      native.add(
        const link.ConnectionEvent(connected: true, reason: 'reconnected'),
      );
      await Future<void>.delayed(Duration.zero);

      expect(repo.connection, const VehicleConnection.disconnected());
    });

    test('bluetoothStatus: map enum của plugin', () async {
      when(() => client.bluetoothState())
          .thenAnswer((_) async => link.BluetoothState.unauthorized);

      expect(
        await repo.bluetoothStatus(),
        const Ok(BluetoothStatus.unauthorized),
      );
    });

    test('startBleScan: BLUETOOTH_OFF → BluetoothOffFailure', () async {
      when(
        () => client.startBleScan(timeout: any(named: 'timeout')),
      ).thenAnswer((_) async => throw PlatformException(code: 'BLUETOOTH_OFF'));

      final r = await repo.startBleScan();

      expect(r.failureOrNull, isA<BluetoothOffFailure>());
    });

    test('connect: lỗi từng lớp BLE → Failure riêng', () async {
      for (final (code, type) in [
        ('DEVICE_INCOMPATIBLE', DeviceIncompatibleFailure),
        ('VEHICLE_NOT_RESPONDING', VehicleNotRespondingFailure),
      ]) {
        when(
          () => client.connect(
            source: any(named: 'source'),
            scenario: any(named: 'scenario'),
            deviceId: any(named: 'deviceId'),
          ),
        ).thenAnswer((_) async => throw PlatformException(code: code));

        final r = await repo.connect(
          source: VehicleSourceType.ble,
          deviceId: 'AA:BB',
        );

        expect(r.failureOrNull.runtimeType, type);
        expect(repo.lastBleDevice, isNull);
      }
    });

    test('watchBleDevices: map BleDevice của plugin', () async {
      when(() => client.bleDevices).thenAnswer(
        (_) => Stream.value([
          link.BleDevice(id: 'A', name: 'OBDII', rssi: -60, likelyObd: true),
        ]),
      );

      expect(await repo.watchBleDevices().first, const [
        BleDevice(id: 'A', name: 'OBDII', rssi: -60, likelyObd: true),
      ]);
    });
  });
}
