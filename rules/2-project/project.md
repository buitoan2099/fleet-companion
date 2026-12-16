# Fleet Companion – hướng dẫn cho AI agent

App Flutter (Android + iOS) cho tài xế đội xe: kết nối xe qua plugin native tự viết `packages/vehicle_link` (Pigeon, Kotlin + Swift), ghi chuyến đi chạy nền, đồng bộ offline, tải bằng chứng sự cố. Ưu tiên **độ sâu, đo được, giải thích được** hơn số lượng tính năng.

Flutter 3.47.6 · Dart 3.13.5 · BLoC/Cubit · get_it + injectable · go_router · freezed · Drift · gen-l10n (vi/en).

## Lệnh (chạy ở thư mục gốc, trừ khi ghi khác)

| Việc | Lệnh |
| --- | --- |
| Lấy thư viện | `flutter pub get` |
| Sinh code (freezed, json, injectable, drift) | `dart run build_runner build -d` |
| Sinh chuỗi l10n | `flutter gen-l10n` |
| Kiểm tra | `flutter analyze` · `dart format <file đã sửa>` |
| Test | `flutter test` (app) · `cd packages/vehicle_link && flutter test` (plugin) |
| Chạy app | `flutter run --flavor dev -t lib/main_dev.dart` |
| Server giả | `cd mock_server && PORT=8081 dart run bin/server.dart` (8080 bị Jenkins chiếm) |
| Sinh code Pigeon | `cd packages/vehicle_link && dart run pigeon --input pigeons/vehicle_link_api.dart` |
| iOS sau khi thêm/xoá file native | `cd ios && pod install` |

Đầy đủ (nếu có bản local): `docs/06_lenh.md`.

## Cấu trúc

```
lib/app/       lắp ráp: bootstrap, DI, router, config flavor (import được mọi thứ, không ai import app/)
lib/features/<f>/                MÀN HÌNH: một màn → <màn>_page.dart, bloc/, widgets/, popup/ ở gốc; nhiều màn → <màn>/ mỗi màn + shared/ (xem architecture.md mục 2a)
lib/modules/<m>/                 NGHIỆP VỤ: domain/, data/, barrel <m>.dart (API công khai)
lib/shared/    hạ tầng có Flutter: bloc (event transformer RxDart), error (failure_mapper, failure_message), extensions, loading (LoadingCubit/Controller/Overlay), navigation, network (Dio, interceptor, TokenProvider), preferences (AppCubit: theme + ngôn ngữ), storage (SharedPreferences, SecureStore), theme, ui
lib/core/      Dart thuần: result/ (Result, Ok, Err, Unit, Failure), validation/ (PhoneValidator), datetime/ (khi cần)
lib/l10n/      ARB + gen
packages/vehicle_link/   plugin native – rule riêng: rules/3-modules/vehicle_link.md
mock_server/   Dart shelf
docs/          tài liệu cá nhân, chỉ có ở máy local – KHÔNG có trên git
```

## Quy tắc kiến trúc (bắt buộc)

Chi tiết: **`rules/2-project/architecture.md`** – đọc trước khi tạo thư mục / module hoặc thêm phụ thuộc giữa module. Kiểm tra tự động: `test/architecture_test.dart`.

1. Năm loại: `app/` (lắp ráp) · `features/` (mọi màn hình) · `modules/` (nghiệp vụ, không UI) · `shared/` (hạ tầng có Flutter) · `core/` (Dart thuần).
2. Feature chỉ import `core/`, `shared/`, barrel `modules/<m>/<m>.dart`. Không import feature khác, `data/`, `app/`.
3. `modules/<m>/domain/` Dart thuần (chỉ `core/`, `meta`, barrel module khác theo đồ thị). `data/` không dùng widget.
4. Lỗi: `data/` bọc lời gọi bằng `guardNative` / `guardApi` (`shared/error/failure_mapper.dart`) → `Result<T>` (`Ok` / `Err`, `core/result/`). Cubit và UI **không** `try/catch` exception từ data; UI hiện lỗi bằng `failure.message(context)`. Không thêm interceptor / exception lỗi riêng (`ApiException`…) – một mô hình lỗi duy nhất là `Failure`. Không có interceptor tự gửi lại chung: request ghi dữ liệu chỉ gửi lại khi có idempotency key (hàng đợi đồng bộ).
5. `Failure` là `sealed`: thêm loại mới phải xử lý ở mọi `switch` (gồm `shared/error/failure_message.dart`). Không đưa câu thông báo người dùng vào `Failure`.
6. State: mặc định **Cubit**; dùng **Bloc** khi cần transformer cho event (debounce, droppable, restartable, sequential). Transformer lấy từ `shared/bloc/event_transformers.dart` (dựng bằng RxDart: `switchMap`, `exhaustMap`, `debounceTime`…) – không thêm `bloc_concurrency`, không tự viết transformer trong feature. Chọn `sealed` viết tay hay freezed theo mục "freezed hay viết tay" bên dưới. Thư mục giữ tên `bloc/` (build.yaml chỉ sinh freezed ở `bloc/`, `models/`, `entities/`).
7. DI: annotation injectable. Cubit theo màn → `@injectable`, cấp ở `app/router`; dùng chung toàn app → `@lazySingleton`. Đổi annotation → tự chạy build_runner (mục "Sinh code").
8. Trạng thái nghiệp vụ dùng chung (vd kết nối xe) → `Stream` trong interface domain của module sở hữu; Cubit từng màn tự nghe.

## freezed hay viết tay

| Dùng **freezed** khi | Dùng **`sealed` viết tay** khi |
| --- | --- |
| State nhiều field, cập nhật từng phần bằng `copyWith` (form, list + lọc + phân trang) | **Event của Bloc** (chỉ gửi vào rồi xử lý, không cần `==` / `copyWith`) |
| Cần `copyWith` đặt field về `null` | State ít trường hợp, ít field, không cần `copyWith` (`Loading` / `Loaded` / `Error`) |
| Có field `List` / `Map` cần so sánh theo nội dung | Class 1–2 field, không so sánh (vd `ConnectionStatus`) |
| Union ≥ 3 trường hợp, mỗi trường hợp nhiều field | |
| DTO đọc/ghi JSON (`@freezed` + `@JsonSerializable`) | |

- Class freezed **phải** nằm trong thư mục `build.yaml` cho phép: `lib/**/bloc/**`, `lib/**/models/**`, `lib/**/entities/**`. Nằm chỗ khác → không sinh file.
- Cú pháp freezed 4: `@freezed sealed class X with _$X { const factory X.a(...) = A; }` (union) hoặc `@freezed abstract class X with _$X { const factory X(...) = _X; }` (1 trường hợp); thêm `part 'x.freezed.dart';` (+ `part 'x.g.dart';` nếu có JSON).
- Không nâng `freezed` / `freezed_annotation` để sửa lỗi sinh code (đang ghim, xem "Không được").

## Sinh code: tự chạy, không cần hỏi

Agent **tự chạy** lệnh sinh code ngay sau khi sửa (không đợi người dùng bảo), rồi mới chạy analyze / test:

| Vừa sửa | Tự chạy |
| --- | --- |
| Thêm / sửa / xoá `@freezed`, `@JsonSerializable`, `@injectable`, `@lazySingleton`, `@singleton`, `@module`, `@preResolve`, bảng Drift, hoặc đổi `part '….freezed.dart'` / `'….g.dart'` | `dart run build_runner build -d` |
| File `lib/l10n/*.arb` | `flutter gen-l10n` |
| `packages/vehicle_link/pigeons/*.dart` | `cd packages/vehicle_link && dart run pigeon --input pigeons/vehicle_link_api.dart` |

- Lỗi build_runner lạ / sinh sai → `dart run build_runner clean` rồi `build -d` lại; vẫn lỗi → dừng, báo log (không nâng phiên bản thư viện).
- Không chạy được lệnh (môi trường không có Flutter/Dart) → nói rõ trong báo cáo "chưa chạy build_runner", liệt kê file cần sinh.
- File sinh ra (`*.freezed.dart`, `*.g.dart`, `injection.config.dart`, `lib/l10n/gen/`) được commit cùng thay đổi.

## Quy ước UI

- Không viết chuỗi cứng: thêm key vào **cả** `lib/l10n/app_en.arb` (template) và `app_vi.arb`, dùng `context.lang.<key>`.
- Màu: `ColorScheme` + `AppColors` (ThemeExtension). Không mã màu cứng trong widget.
- Extension dùng chung: chỉ import `shared/extensions/extensions.dart` (gom `context.lang`, `context.appColors`, `context.windowSize`). Extension mới → file trong `shared/extensions/` + `export` vào `extensions.dart`.
- Khoảng cách: khoảng đều trong Column/Row → tham số `spacing:`; khoảng lẻ → `const SizedBox(height: …)`; lề → `Padding` (không dùng `Container` chỉ để có margin). **Không** viết extension kiểu `.paddingAll()`, `.marginOnly()`, `12.sizeHeight` (không `const` được, giấu cây widget). Giá trị **theo design spec** (`docs/05_design_spec.md`: `AppSpacing` + số đo từng component, vd StatCard cách 10, chấm–chữ 6); spec không ghi / không có bản local → thang 4 / 8 / 12 / 16 / 20 / 24 / 40.
- Toast / thông báo ngắn: **chỉ** `AppToast.show(context, title:, message:, tone:)` (`shared/ui/widgets/app_toast.dart`, icon mặc định theo tone). Không `SnackBar` / `ScaffoldMessenger`, không gọi `flutter_styled_toast` trực tiếp (`test/architecture_test.dart` kiểm).
- Loading chặn cả màn khi gọi API (đăng nhập, gửi form): `await context.withLoading(() => cubit.x())` (tự tắt kể cả lỗi / đã rời màn); `final t = context.showLoading(); … context.hideLoading(t);` (theo vé) chỉ khi không có Future để bọc. Không gọi `hideLoading` bên trong task của `run`. Cubit / service cần thì inject `LoadingController`. Bộ ba ở `shared/loading/`: `LoadingCubit` (trạng thái, theo vé `LoadingTicket`, `reset()` khi đăng xuất) · `LoadingController` (API) · `LoadingOverlay` (hiển thị, gắn một lần ở `MaterialApp.router(builder:)`). Không tự dựng `Stack` + barrier riêng.
- Icon: `AppIcon(AppIcons.x)`; icon mới thêm SVG vào `assets/icons/` + hằng số trong `AppIcons`.
- Responsive theo độ rộng cửa sổ (600 / 840), không theo loại thiết bị; khung điều hướng là `AdaptiveScaffold`.
- Mọi mốc / độ rộng bố cục (600 / 840, chia 2 pane, số cột, xoay ngang, độ rộng nội dung tối đa) khai báo **một chỗ**: `Breakpoints` / `ContentWidth` trong `shared/ui/responsive/window_size.dart`. Màn hình không tự đặt số; cần mốc mới → thêm hằng vào đó.
- Route ghép trong `lib/app/router/app_router.dart`; đường dẫn ở `shared/navigation/route_paths.dart` (`RoutePaths`) để feature điều hướng mà không import `app/`.
- Thiết kế: `docs/05_design_spec.md` nếu có (số đo, trạng thái, hành vi). Biểu đồ luôn có giá trị + đơn vị.

## Quy ước code

- Gọi constructor bằng tên class, không viết `X.new(...)` (IDE mất "Go to declaration").
- Tên file `snake_case`; mỗi widget public một file.
- Comment tiếng Việt được, ngắn, giải thích *vì sao*. Identifier, commit message tiếng Anh (Conventional Commits: `feat:`, `fix:`, `chore:`…).

## Không được

- Sửa tay file sinh: `*.g.dart`, `*.freezed.dart`, `injection.config.dart`, `lib/l10n/gen/`, `*.g.kt`, `*.g.swift`.
- Nâng `freezed` / `analyzer` (đang ghim freezed 4.0.1 vì `bloc_test` cần test_api 0.7.12).
- Hạ AGP hoặc đổi `compileSdk = 37`.
- Commit bí mật: service account Firebase, keystore, `.env`, credentials.
- Xoá file, `git push --force`, `git reset --hard`, sửa lịch sử git khi chưa hỏi.

## Xong khi

1. `flutter analyze` không còn lỗi/cảnh báo mới (và trong `packages/vehicle_link` nếu có sửa).
2. Test liên quan xanh; logic mới có test (domain, Cubit bằng `bloc_test`, repository).
3. Đổi annotation → đã **tự chạy** build_runner và không còn lỗi; đổi ARB → đủ cả vi và en, đã chạy `flutter gen-l10n`.
4. Có thư mục `docs/` (local) → cập nhật doc liên quan: plugin → `docs/07_plugin_pigeon.md`; giao diện → `docs/05_design_spec.md`. Không có → bỏ qua.
5. Báo lại: đã sửa file nào, đã chạy lệnh nào và kết quả, lệnh nào chưa chạy được (vd cần máy thật).

Dùng skill `/verify` để chạy bước 1–3, `/gen` để sinh code.

## Lỗi hay gặp

| Triệu chứng | Nguyên nhân → cách đúng |
| --- | --- |
| Test lỗi `PlatformException` bay ra trước `expectLater` | Mock hàm `Future` bằng `thenThrow` → dùng `thenAnswer((_) async => throw ...)` |
| `getIt.init` không tồn tại | Thiếu import `injection.config.dart`, thiếu `@module`, hoặc gọi `init()` không `await` |
| freezed không sinh file | `build.yaml` chỉ quét `lib/**/bloc/**`, `models/**`, `entities/**` – đặt class đúng thư mục |
| Không "Go to declaration" được | Viết `X.new(...)` → gọi bằng tên class |
| Domain kéo theo Flutter/Dio | Import nhầm file chứa `guardApi`/mapper → domain chỉ dùng kiểu `Result`/`Failure` |
| `MissingPluginException` / `channel-error` | Native chưa build lại (hot reload không đủ → chạy lại app) hoặc iOS quên `pod install` |
| Android build lỗi compileSdk | Cần `compileSdk = 37` + `android.suppressUnsupportedCompileSdk=37` |

Gặp lỗi mới mà nguyên nhân không hiển nhiên → đề xuất thêm 1 dòng vào bảng này.

Toàn bộ rule nằm trong `rules/` (xem `rules/README.md`). `AGENTS.md`, `CLAUDE.md` ở các thư mục chỉ là điểm vào trỏ về đây – sửa nội dung trong `rules/`.

## Tài liệu (local, không có trên git)

`docs/` là ghi chú cá nhân, bị `.gitignore` loại. Có thì đọc để hiểu thêm; **không** coi là nguồn bắt buộc – mọi quy tắc phải nằm trong `rules/`.