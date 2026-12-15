# Plugin `vehicle_link` – rule riêng

Áp dụng khi sửa file trong `packages/vehicle_link/`, bổ sung (và ưu tiên hơn) `rules/2-project/project.md`.

Plugin nối Flutter ↔ native bằng **Pigeon 30.0.4**: Dart gọi xuống (`VehicleLinkHostApi`), native gọi lên (`VehicleLinkFlutterApi`). Nguồn dữ liệu xe nằm sau interface `VehicleSource` (`SimulatorSource`, sau này `BleObdSource`).

## Vị trí

```
pigeons/vehicle_link_api.dart                       ← NGUỒN DUY NHẤT của API
lib/src/vehicle_link_client.dart                    ← lớp Dart app dùng (gom HostApi + FlutterApi)
lib/src/vehicle_link_error_code.dart                ← mã lỗi (VehicleLinkErrorCode)
android/src/main/kotlin/com/demo/vehicle_link/      ← VehicleLinkPlugin.kt, ErrorCode.kt, source/, trip/
ios/vehicle_link/Sources/vehicle_link/              ← VehicleLinkPlugin.swift, ErrorCode.swift, Source/, Trip/, LiveActivity/
test/                                               ← test client (mocktail) + test channel
example/                                            ← app chạy riêng plugin
```

## Lệnh (trong `packages/vehicle_link/`)

| Việc | Lệnh |
| --- | --- |
| Sinh lại code | `dart run pigeon --input pigeons/vehicle_link_api.dart` |
| Test Dart | `flutter test` |
| Chạy riêng plugin | `cd example && flutter run` |
| Test Kotlin | `cd example/android && ./gradlew :vehicle_link:testDebugUnitTest` |
| Sau khi thêm/xoá/đổi tên file `.swift` | `pod install` trong `ios/` của app gốc **và** `example/ios/` |

## Quy tắc Pigeon

- File input **chỉ một**, chỉ import `package:pigeon/pigeon.dart` (Pigeon không cho import file khác).
- Không sửa `*.g.dart` / `*.g.kt` / `*.g.swift`. Đổi API → sinh lại → cập nhật **cả 4 nơi**: Kotlin, Swift, `VehicleLinkClient`, test; rồi cập nhật `docs/07_plugin_pigeon.md` nếu có bản local.
- Trước khi viết code native, **mở file `.g` vừa sinh** xem chữ ký thật – không đoán theo phiên bản Pigeon cũ.

Chữ ký Pigeon 30 sinh ra:

| | Kotlin | Swift |
| --- | --- | --- |
| HostApi `@async` | `suspend fun x(): T` | `func x() async throws -> T` |
| HostApi không `@async` | `fun x(): T` (phải trả ngay, đang ở main thread) | `func x() throws -> T` |
| Báo lỗi về Dart | `throw FlutterError(code, message, details)` | `throw PigeonError(code: , message: , details: )` |
| Gọi FlutterApi | `suspend` → gọi trong `scope.launch { }` | `@MainActor … async throws` → `Task { @MainActor in try await … }` |

## Mã lỗi

Danh sách + ý nghĩa: `VehicleLinkErrorCode` (`lib/src/vehicle_link_error_code.dart`) – nguồn chuẩn, bảng tra ở `README.md` của plugin. Native khai báo lại ở `ErrorCode.kt` / `ErrorCode.swift` (Pigeon không sinh hằng chuỗi).

- Ném lỗi **luôn qua hằng**: `FlutterError(ErrorCode.GPS_OFF, …)` / `PigeonError(code: ErrorCode.gpsOff, …)`, không gõ chuỗi.
- Hàm có thể ném mã nào → ghi `Lỗi: …` trong comment của hàm ở file Pigeon và `VehicleLinkClient`.
- Thêm mã: khai báo ở **cả 3 file** (`test/error_code_test.dart` đỏ nếu lệch hoặc native gõ chuỗi) → dòng trong bảng README → app: cần câu / xử lý riêng thì thêm `Failure` + nhánh `failureFromPlatform` (`lib/shared/error/failure_mapper.dart`) + câu trong `failure_message.dart` + key ARB (vi, en); không cần thì để rơi vào `NativeFailure`.
- Thêm file `.swift` mới (như `ErrorCode.swift`) → `pod install`.

## Luồng, vòng đời, coroutine

- Kotlin: `CoroutineScope(SupervisorJob() + Dispatchers.Main)`; việc nặng `withContext(Dispatchers.Default)`. `onDetachedFromEngine`: `setUp(…, null)` + `scope.coroutineContext.cancelChildren()` + ngắt nguồn.
- **Không dùng `runCatching` hoặc `catch (e: Exception)` trong coroutine mà không ném lại `CancellationException`** – nuốt mất việc huỷ:
  ```kotlin
  try { … } catch (e: CancellationException) { throw e } catch (e: Exception) { Log.w(TAG, "…", e) }
  ```
- Swift: `register(with:)` là `static` → tự tạo instance, rồi **phải** `registrar.publish(instance)` – engine chỉ gọi `detachFromEngine(for:)` cho plugin đã publish (thiếu → hàm detach không bao giờ chạy, không báo lỗi). `detachFromEngine(for:)` gỡ `setUp(…, api: nil)` + ngắt nguồn. Việc chạy lâu (Timer, Task) tự giữ tham chiếu và huỷ khi detach. Swift không có scope huỷ hàng loạt.
- Đo khoảng thời gian bằng đồng hồ đơn điệu: Kotlin `SystemClock.elapsedRealtime()`, Swift `ProcessInfo.processInfo.systemUptime`. Giờ hệ thống (`currentTimeMillis`, `Date()`) chỉ dùng cho `timestampMs`.
- Gửi event lên Dart (FlutterApi, EventChannel) luôn trên main thread.

## Test

- `VehicleLinkClient` nhận `hostApi` qua constructor → test bằng `_MockHostApi` (mocktail).
- Mock lỗi của hàm `Future`: `thenAnswer((_) async => throw PlatformException(...))`, **không** `thenThrow`.
- Test mức channel: `TestDefaultBinaryMessengerBinding…setMockMessageHandler('dev.flutter.pigeon.vehicle_link.VehicleLinkHostApi.<hàm>', …)`; trả `[]` (void), `[giá trị]`, hoặc `[code, message, details]` (lỗi).

## Nền tảng

iOS tối thiểu 15.0 (podspec) – app ví dụ phải đặt `platform :ios, '15.0'`. Android: `compileSdk 37`, coroutines `kotlinx-coroutines-android`.
