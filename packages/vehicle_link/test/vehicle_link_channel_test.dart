import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_link/src/vehicle_link_api.g.dart';

/// Test ở mức channel: giả lập đúng bytes native trả về, kiểm tra code
/// Pigeon sinh ra mã hoá / giải mã đúng. Không cần thiết bị.
///
/// Định dạng tin nhắn trả về của Pigeon:
/// - thành công có giá trị: `[kết quả]`
/// - thành công void:       `[]`
/// - lỗi:                   `[code, message, details]`
/// - không có native nào:   `null` → PlatformException('channel-error')
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const codec = VehicleLinkHostApi.pigeonChannelCodec;
  const prefix = 'dev.flutter.pigeon.vehicle_link.VehicleLinkHostApi';
  const methods = [
    'connect',
    'disconnect',
    'isConnected',
    'getVehicleInfo',
    'readTelemetry',
  ];

  /// Đăng ký "native giả" cho một hàm.
  void mockNative(
    String method,
    Future<List<Object?>?> Function(List<Object?>? args) handler,
  ) {
    messenger.setMockMessageHandler('$prefix.$method', (message) async {
      final args = codec.decodeMessage(message) as List<Object?>?;
      final reply = await handler(args);
      return reply == null ? null : codec.encodeMessage(reply);
    });
  }

  tearDown(() {
    for (final m in methods) {
      messenger.setMockMessageHandler('$prefix.$m', null);
    }
  });

  test('connect: tham số enum được mã hoá và gửi đúng thứ tự', () async {
    List<Object?>? received;
    mockNative('connect', (args) async {
      received = args;
      return <Object?>[]; // void thành công
    });

    await VehicleLinkHostApi().connect(
      SourceType.ble,
      DrivingScenario.highway,
      'AA:BB',
    );

    expect(received, [SourceType.ble, DrivingScenario.highway, 'AA:BB']);
  });

  test('getVehicleInfo: giải mã đúng object native trả về', () async {
    mockNative(
      'getVehicleInfo',
      (_) async => <Object?>[
        VehicleInfo(
          vin: 'MHFXW42G8M4000001',
          model: 'Toyota Vios',
          plate: '51H-123.45',
          fuelCapacityL: 42,
        ),
      ],
    );

    final info = await VehicleLinkHostApi().getVehicleInfo();

    expect(info.model, 'Toyota Vios');
    expect(info.fuelCapacityL, 42);
  });

  test(
    'readTelemetry: int (Long/Int64) và List<String> giải mã đúng',
    () async {
      mockNative(
        'readTelemetry',
        (_) async => <Object?>[
          TelemetrySnapshot(
            speedKmh: 30.5,
            rpm: 1776,
            fuelPercent: 62,
            coolantC: 70,
            dtcCodes: ['P0301'],
            timestampMs: 1700000000000, // > 2^31: phải là int 64-bit
          ),
        ],
      );

      final t = await VehicleLinkHostApi().readTelemetry();

      expect(t.rpm, 1776);
      expect(t.timestampMs, 1700000000000);
      expect(t.dtcCodes, ['P0301']);
    },
  );

  test('native trả lỗi → PlatformException đúng code / message', () async {
    mockNative(
      'getVehicleInfo',
      (_) async => <Object?>['NOT_CONNECTED', 'Chưa kết nối xe', null],
    );

    await expectLater(
      VehicleLinkHostApi().getVehicleInfo(),
      throwsA(
        isA<PlatformException>()
            .having((e) => e.code, 'code', 'NOT_CONNECTED')
            .having((e) => e.message, 'message', 'Chưa kết nối xe'),
      ),
    );
  });

  test(
    'chưa có native (quên setUp / chưa build lại) → channel-error',
    () async {
      // Không đăng ký handler nào: giống lỗi MissingPlugin khi chạy thật.
      await expectLater(
        VehicleLinkHostApi().isConnected(),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'channel-error',
          ),
        ),
      );
    },
  );

  test('native trả null cho giá trị bắt buộc → null-error', () async {
    mockNative('getVehicleInfo', (_) async => <Object?>[null]);

    await expectLater(
      VehicleLinkHostApi().getVehicleInfo(),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'null-error'),
      ),
    );
  });
}
