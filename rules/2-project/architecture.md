# Kiến trúc – quy tắc bắt buộc

Đọc **trước khi** tạo thư mục / module mới, thêm phụ thuộc giữa module, hoặc chuyển code giữa các vùng. Kiểm tra tự động: `test/architecture_test.dart` (chạy cùng `flutter test`).

## 1. Năm loại thành phần – phân loại trước khi tạo

| Loại | Vị trí | Chứa | Được import |
| --- | --- | --- | --- |
| Application Composition | `lib/app/`, `lib/main*.dart` | bootstrap, DI, router (ghép page + cấp Cubit), config flavor | mọi thứ. **Không ai import `app/`** (trừ `main*.dart`) |
| Feature | `lib/features/<f>/` (một màn: `<màn>_page.dart`, `bloc/`, `widgets/`, `popup/`; nhiều màn: thư mục theo màn – mục 2a) | page, widget, Cubit/Bloc, state của màn – chỉ UI nên không có tầng `presentation/` | `core/`, `shared/`, barrel `modules/<m>/<m>.dart`. **Không** feature khác, **không** `data/`, **không** `app/` |
| Business Module | `lib/modules/<m>/` | `domain/` (entity, interface repository, stream trạng thái), `data/` (impl, mapper, datasource), barrel `<m>.dart` | xem mục 3 |
| Shared Infrastructure | `lib/shared/` | error mapper, extensions, loading (loading toàn app), navigation (route path), network (`DioClient`, `AuthInterceptor`, `LoggingInterceptor`, contract `TokenProvider` – module `auth` cài đặt); interface hạ tầng đặt ở `shared/<mảng>/contracts/`, preferences (`AppCubit`: theme + ngôn ngữ), storage (`KeyValueStore`, `SecureStore` – bí mật, key theo tiền tố module), theme, ui; sau: database, notifications | Flutter, thư viện ngoài, `core/`. **Không** `modules/`, `features/`, `app/` |
| Core | `lib/core/` | `result/` (Result, Ok, Err, Unit, Failure), `validation/`, `datetime/` – xem mục 3a | **chỉ** `dart:*`, `meta`, `core/`. Không Flutter, Dio, Drift, plugin, `shared/`, `modules/`, `features/`, `app/` |

`lib/l10n/` là tài nguyên dùng chung (coi như `shared/`). Không tạo thư mục trước khi xác định được nó thuộc loại nào và sở hữu dữ liệu gì.

## 2. Presentation Feature

- **Mọi màn hình** nằm trong `features/` – kể cả màn gắn với một module (đăng nhập, kết nối xe).
- Sở hữu trạng thái **của màn**; không giữ bản sao dữ liệu nghiệp vụ mà module đã quản lý.
- Điều hướng giữa màn bằng hằng số trong `shared/navigation/route_paths.dart` – không import page của feature khác.
- Widget dùng ở ≥ 2 feature → chuyển sang `shared/ui/widgets/`.

## 2a. Thư mục trong một feature

```
lib/features/<f>/
├── <màn>_page.dart       feature MỘT màn: để phẳng ở gốc feature
├── <màn>/                feature NHIỀU màn: mỗi màn một thư mục
│   ├── <màn>_page.dart   đích của một route
│   ├── bloc/             Cubit/Bloc + state của riêng màn
│   ├── widgets/          widget của màn (khối lớn lẫn mảnh nhỏ, không tách views/)
│   └── popup/            bottom sheet / dialog của màn
├── bloc/                 Cubit dùng chung cho nhiều màn của feature (vd TripCubit)
├── popup/ widgets/       (feature một màn) như trên
└── shared/               widget / hàm dùng ở ≥ 2 màn của feature
```

- Tên file màn: `<màn>_page.dart`. Thư mục state luôn tên `bloc/` (kể cả Cubit): `build.yaml` chỉ sinh freezed trong `bloc/`, `models/`, `entities/`.
- Thành phần không phải màn nhưng có Cubit riêng (badge trên tab, chỉ báo tải lên gắn ở khung app) → thư mục riêng như một màn, vd `alerts/badge/`, `incident/upload_indicator/`.
- Màn **không** import thư mục của màn khác; `bloc/` và `shared/` của feature không import thư mục màn. Cần dùng chung → chuyển vào `<f>/shared/` hoặc `<f>/bloc/`. Dùng ở ≥ 2 feature → `shared/ui/`.
- Feature một màn có thêm màn thứ hai → chuyển cả feature sang dạng thư mục theo màn.
- Test đặt theo cùng đường dẫn (`test/features/<f>/<màn>/`); test phủ nhiều màn để ở `test/features/<f>/`.

## 3. Business Module

- `domain/`: Dart thuần (được `core/`, `meta`; domain module khác **qua barrel**). Không Flutter, không `shared/`.
- `data/`: cài đặt interface của domain. Được `shared/` (vd `guardNative`), `flutter/services.dart`, plugin, Dio, Drift. **Không** `widgets` / `material` / `cupertino`.
- Không module nào import `features/` hay `app/`.
- **API công khai = barrel `modules/<m>/<m>.dart`**, chỉ export `domain/`. Ngoài module chỉ import barrel; `data/` chỉ `app/di` được import.
- Thư mục trong `data/` (chỉ tạo khi có file):
  ```
  data/
  ├── sources/remote/   <x>_remote_source.dart – Dio: endpoint, method, body, header riêng (Idempotency-Key); trả DTO / kiểu đơn giản. Không bắt lỗi, không đổi sang entity
  ├── sources/local/    mọi thứ không qua mạng: bảng Drift (*_tables.dart), SecureStore / prefs, file, API của OS (sinh trắc học, thumbnail)
  ├── adapters/         cài interface của shared/ (vd TokenProvider, CurrentUser)
  ├── models/           DTO JSON
  ├── mappers/          DTO / row ↔ entity
  └── repositories/     *_impl: bọc guardApi / guardDatabase / guardNative → Result, quyết định đọc local hay remote, thứ tự, thử lại
  ```
  Plugin native (`VehicleLinkClient`) là source sẵn, repo impl gọi thẳng.
- Chỉ tạo `usecases/`, `models/`, `sources/` khi có lý do thật (logic thật, nhiều nguồn dữ liệu, DTO JSON). Không tạo thư mục rỗng cho module chưa làm.

Đồ thị phụ thuộc giữa module (một chiều, cấm vòng; khai báo trong `_moduleDeps` của test):

```
auth ← vehicle ← location ← trip ← alert · evidence ← sync
```

## 3a. Core

Chỉ chứa thứ **Dart thuần, không thuộc nghiệp vụ nào, dùng được ở nhiều nơi**. Thư mục được phép (kiểm tra trong `architecture_test.dart`):

| Thư mục | Chứa | Quy tắc |
| --- | --- | --- |
| `result/` | `Result`, `Ok`, `Err`, `Unit`, `Failure` | `Failure` không chứa câu thông báo người dùng |
| `validation/` | Validator định dạng dùng chung (vd `PhoneValidator`) | Regex **private** trong validator, nơi dùng gọi validator, không tự viết regex. Trả `bool` (hoặc `enum` mã lỗi khi cần phân biệt) – **không** trả câu thông báo; UI đổi sang chữ bằng `context.lang`. Không thay cho kiểm tra ở server |
| `datetime/` | So sánh / khoảng thời gian / `DateRange` (tạo khi có nhu cầu) | Hàm cần "bây giờ" nhận `now` / clock từ ngoài, không gọi `DateTime.now()` bên trong (test được). Lưu và trao đổi bằng UTC; không tự đổi UTC ↔ local trong hàm dùng chung. Định dạng hiển thị theo locale thuộc presentation |

- Định dạng thông dụng, có khả năng nhiều nơi dùng (số điện thoại, email…) → tách vào `core/validation/` ngay. Quy tắc riêng một nghiệp vụ (biển số xe, chính sách mật khẩu) → `modules/<m>/domain/`.
- Không có `core/extensions/`, `core/utils/`: extension đặt ở `shared/extensions/` (hoặc trong module nếu gắn nghiệp vụ); hàm tiện ích đặt cạnh nơi dùng, ưu tiên `package:collection`.
- Không đặt trong core: widget, `BuildContext`, l10n, Dio, Drift, secure storage, SharedPreferences, platform channel, entity / repository của module, interface hạ tầng (→ `shared/<mảng>/contracts/`).
- Chỉ tạo file / thư mục khi có nơi dùng thật. Thêm thư mục mới vào core → sửa bảng trên + `allowedDirs` trong test.

## 4. Sở hữu dữ liệu

- Mỗi entity có **đúng một** module sở hữu; chỉ module đó ghi dữ liệu. Không tạo repository thứ hai cho cùng entity.
- Model của API / Pigeon / bảng DB **không** vào domain; mapper ở `data/mappers/`.
- Lỗi native / mạng / DB được đổi sang `Failure` ở `data/` (`guardNative` / `guardApi`) – không để `PlatformException`, `DioException` lên domain hay presentation.
- **Database (Drift):** mỗi module định nghĩa bảng của mình ở `modules/<m>/data/sources/local/*_tables.dart`; `shared/database/app_database.dart` gom bảng là **ngoại lệ duy nhất** được import định nghĩa bảng của module (thêm vào `_allowed` trong test). Truy vấn Drift đặt ở `data/sources/local/<x>_local_source.dart`: class thường `@lazySingleton` nhận **một** `AppDatabase` qua DI (không dùng `@DriftAccessor`: `AppDatabase` phải import DAO → vòng). Source trả dòng Drift, không bắt lỗi; repository impl bọc `guardDatabase`, đổi sang entity, giữ quy tắc nghiệp vụ. Nhiều câu SQL phải cùng thành công → một hàm của source tự mở transaction, hoặc repo gọi `local.transaction(...)` khi quyết định giữa chừng là nghiệp vụ. Chỉ đọc/ghi bảng của module mình (test kiểm). Đang chuyển dần: `alert`, `trip` (lịch sử) đã tách; `TripSyncRepositoryImpl`, `EvidenceRepositoryImpl`, `EvidenceSyncRepositoryImpl`, `SyncRepositoryImpl` còn dùng thẳng `AppDatabase` (danh sách `_repositoriesStillOnDrift` trong `architecture_test` – repo khác import `drift` / `AppDatabase` là test đỏ; tách xong file nào thì xoá khỏi danh sách) – khi sửa chỗ nào thì chuyển truy vấn chỗ đó, giữ nguyên ranh giới transaction và câu SQL có điều kiện.
- **Đồng bộ:** module sở hữu dữ liệu tự biết gửi gì (trạng thái "cần gửi" nằm trong dòng dữ liệu của nó, đổi cùng câu lệnh với dữ liệu); module `sync` chỉ quyết khi nào gửi và thử lại.

## 5. Trạng thái

- Trạng thái nghiệp vụ (vd xe đang kết nối) do **repository impl** của module giữ, đưa ra ngoài bằng `Stream` khai báo trong interface domain.
- Cubit/Bloc của từng màn tự nghe stream đó. Không import Cubit của feature khác, không tạo Cubit toàn cục chứa trạng thái không liên quan.
- Trạng thái tạm (ô nhập, tab đang chọn) ở widget.

## 6. Khi thay đổi kiến trúc

Tạo module mới, đổi module sở hữu dữ liệu, thêm cạnh phụ thuộc giữa module, thêm ngoại lệ → **dừng, đề xuất ngắn rồi hỏi người dùng**, nêu:

1. Thuộc loại nào (mục 1), sở hữu dữ liệu gì.
2. Module có sẵn nào đã làm việc này.
3. Interface công khai + cạnh phụ thuộc mới; có tạo vòng không.

Sau khi được đồng ý: cập nhật `_moduleDeps` / `_allowed` trong `test/architecture_test.dart`, file này, rồi chạy sinh code + analyze + test.

Không refactor kiến trúc lẫn trong một bugfix / feature.
