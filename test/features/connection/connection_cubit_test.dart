import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/connection/bloc/connection_cubit.dart';
import 'package:fleet_companion/modules/vehicle/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements VehicleRepository;

void main() {
  late _MockRepo repo;
  late StreamController<VehicleConnection> connection;
  late StreamController<List<BleDevice>> devices;

  setUpAll(() {
    registerFallbackValue(VehicleSourceType.simulator);
    registerFallbackValue(DrivingScenario.city);
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    repo = _MockRepo();
    connection = StreamController<VehicleConnection>.broadcast();
    devices = StreamController<List<BleDevice>>.broadcast();
    when(() => repo.lastBleDevice).thenReturn(null);
    when(() => repo.watchBleDevices()).thenAnswer((_) => devices.stream);
    when(() => repo.bluetoothStatus())
        .thenAnswer((_) async => const Ok(BluetoothStatus.on));
    when(() => repo.startBleScan(timeout: any(named: 'timeout')))
        .thenAnswer((_) async => const Ok(unit));
    when(() => repo.stopBleScan()).thenAnswer((_) async => const Ok(unit));
    when(() => repo.requestBluetoothPermission())
        .thenAnswer((_) async => const Ok(true));
    when(() => repo.connection)
        .thenReturn(const VehicleConnection.disconnected());
    when(() => repo.watchConnection()).thenAnswer((_) => connection.stream);
    when(
      () => repo.connect(
        source: any(named: 'source'),
        scenario: any(named: 'scenario'),
        deviceId: any(named: 'deviceId'),
      ),
    ).thenAnswer((_) async => const Ok(unit));
    when(() => repo.disconnect()).thenAnswer((_) async => const Ok(unit));
  });

  tearDown(() async {
    await connection.close();
    await devices.close();
  });

  test('state đầu lấy từ repository.connection', () {
    when(() => repo.connection).thenReturn(
      const VehicleConnection.connected(
        source: VehicleSourceType.simulator,
        scenario: DrivingScenario.highway,
        info: VehicleInfo(vin: 'V', model: 'M', plate: 'P', fuelCapacityL: 40),
      ),
    );

    final state = ConnectionCubit(repo).state;

    expect(state.scenario, DrivingScenario.highway);
    expect(state.connection, isA<VehicleConnected>());
  });

  blocTest<ConnectionCubit, ConnectionScreenState>(
    'chọn kịch bản + nguồn khi chưa kết nối (Bluetooth tắt → không quét)',
    setUp: () =>
        when(() => repo.bluetoothStatus())
            .thenAnswer((_) async => const Ok(BluetoothStatus.off)),
    build: () => ConnectionCubit(repo),
    act: (c) async {
      c
        ..selectScenario(DrivingScenario.incident)
        ..selectSource(VehicleSourceType.ble);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => const [
      ConnectionScreenState(scenario: DrivingScenario.incident),
      ConnectionScreenState(
        source: VehicleSourceType.ble,
        scenario: DrivingScenario.incident,
      ),
      ConnectionScreenState(
        source: VehicleSourceType.ble,
        scenario: DrivingScenario.incident,
        bluetooth: BluetoothStatus.off,
      ),
    ],
    verify: (_) =>
        verifyNever(() => repo.startBleScan(timeout: any(named: 'timeout'))),
  );

  blocTest<ConnectionCubit, ConnectionScreenState>(
    'connect gửi đúng kịch bản đang chọn',
    build: () => ConnectionCubit(repo),
    act: (c) async {
      c.selectScenario(DrivingScenario.highway);
      await c.connect();
    },
    verify: (_) =>
        verify(() => repo.connect(scenario: DrivingScenario.highway)).called(1),
  );

  blocTest<ConnectionCubit, ConnectionScreenState>(
    'đi theo stream; đang connecting thì không đổi được lựa chọn',
    build: () => ConnectionCubit(repo),
    act: (c) async {
      connection.add(
        const VehicleConnection.connecting(
          source: VehicleSourceType.simulator,
          scenario: DrivingScenario.highway,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      c.selectScenario(DrivingScenario.incident); // bị bỏ qua
    },
    expect: () => const [
      ConnectionScreenState(
        scenario: DrivingScenario.highway,
        connection: VehicleConnection.connecting(
          source: VehicleSourceType.simulator,
          scenario: DrivingScenario.highway,
        ),
      ),
    ],
  );

  group('Bluetooth', () {
    const obd = BleDevice(id: 'A', name: 'OBDII', rssi: -60, likelyObd: true);

    test('state đầu chọn sẵn thiết bị đã dùng', () {
      when(() => repo.lastBleDevice).thenReturn((id: 'A', name: 'OBDII'));

      final state = ConnectionCubit(repo).state;

      expect(state.lastDevice, (id: 'A', name: 'OBDII'));
      expect(state.selectedDeviceId, 'A');
    });

    blocTest<ConnectionCubit, ConnectionScreenState>(
      'mở tab Bluetooth (đang bật) → tự quét, nhận danh sách',
      build: () => ConnectionCubit(repo),
      act: (c) async {
        c.selectSource(VehicleSourceType.ble);
        await Future<void>.delayed(Duration.zero);
        devices.add(const [obd]);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => const [
        ConnectionScreenState(source: VehicleSourceType.ble),
        ConnectionScreenState(
          source: VehicleSourceType.ble,
          bluetooth: BluetoothStatus.on,
        ),
        ConnectionScreenState(
          source: VehicleSourceType.ble,
          bluetooth: BluetoothStatus.on,
          scanning: true,
        ),
        ConnectionScreenState(
          source: VehicleSourceType.ble,
          bluetooth: BluetoothStatus.on,
          scanning: true,
          devices: [obd],
        ),
      ],
      // Cubit đóng khi đang quét → dừng quét native.
      verify: (_) => verify(() => repo.stopBleScan()).called(1),
    );

    blocTest<ConnectionCubit, ConnectionScreenState>(
      'đang quét → "Quét lại" bị bỏ qua (Android giới hạn số lần quét)',
      build: () => ConnectionCubit(repo),
      act: (c) async {
        c.selectSource(VehicleSourceType.ble);
        await Future<void>.delayed(Duration.zero);
        await c.scan();
      },
      verify: (_) =>
          verify(() => repo.startBleScan(timeout: any(named: 'timeout')))
              .called(1),
    );

    blocTest<ConnectionCubit, ConnectionScreenState>(
      'quét báo BLUETOOTH_OFF → chuyển sang trạng thái tắt',
      setUp: () =>
          when(() => repo.startBleScan(timeout: any(named: 'timeout')))
              .thenAnswer((_) async => const Err(BluetoothOffFailure())),
      build: () => ConnectionCubit(repo),
      seed: () => const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.on,
      ),
      act: (c) => c.scan(),
      expect: () => const [
        ConnectionScreenState(
          source: VehicleSourceType.ble,
          bluetooth: BluetoothStatus.on,
          scanning: true,
        ),
        ConnectionScreenState(
          source: VehicleSourceType.ble,
          bluetooth: BluetoothStatus.off,
        ),
      ],
    );

    blocTest<ConnectionCubit, ConnectionScreenState>(
      'chưa có quyền → Cho phép → được cấp → kiểm lại + quét',
      setUp: () {
        var granted = false;
        when(() => repo.bluetoothStatus()).thenAnswer(
          (_) async =>
              Ok(granted ? BluetoothStatus.on : BluetoothStatus.unauthorized),
        );
        when(() => repo.requestBluetoothPermission()).thenAnswer((_) async {
          granted = true;
          return const Ok(true);
        });
      },
      build: () => ConnectionCubit(repo),
      act: (c) async {
        c.selectSource(VehicleSourceType.ble);
        await Future<void>.delayed(Duration.zero);
        await c.allowBluetooth();
      },
      skip: 2, // source ble · bluetooth unauthorized
      expect: () => const [
        ConnectionScreenState(
          source: VehicleSourceType.ble,
          bluetooth: BluetoothStatus.on,
        ),
        ConnectionScreenState(
          source: VehicleSourceType.ble,
          bluetooth: BluetoothStatus.on,
          scanning: true,
        ),
      ],
    );

    blocTest<ConnectionCubit, ConnectionScreenState>(
      'BLE chưa chọn thiết bị → connect không làm gì',
      build: () => ConnectionCubit(repo),
      seed: () => const ConnectionScreenState(source: VehicleSourceType.ble),
      act: (c) => c.connect(),
      verify: (_) => verifyNever(
        () => repo.connect(
          source: any(named: 'source'),
          scenario: any(named: 'scenario'),
          deviceId: any(named: 'deviceId'),
        ),
      ),
    );

    blocTest<ConnectionCubit, ConnectionScreenState>(
      'chọn thiết bị → connect dừng quét rồi gửi deviceId',
      build: () => ConnectionCubit(repo),
      seed: () => const ConnectionScreenState(
        source: VehicleSourceType.ble,
        bluetooth: BluetoothStatus.on,
        scanning: true,
        devices: [obd],
      ),
      act: (c) async {
        c.selectDevice('A');
        await c.connect();
      },
      verify: (_) {
        verify(() => repo.stopBleScan()).called(1);
        verify(
          () => repo.connect(
            source: VehicleSourceType.ble,
            deviceId: 'A',
          ),
        ).called(1);
      },
    );
  });
}
