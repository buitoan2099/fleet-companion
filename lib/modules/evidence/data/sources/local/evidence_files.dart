import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// Gốc chứa file bằng chứng. Thư mục *support* (không phải Documents): iOS
/// không hiện trong app Tệp, vẫn được sao lưu như dữ liệu app; Android là thư
/// mục riêng của app.
Future<Directory> evidenceRoot() async =>
    Directory('${(await getApplicationSupportDirectory()).path}/evidence');

/// Đường dẫn **tương đối** lưu vào Drift: `<incidentId>/<evidenceId><ext>`.
/// iOS đổi đường dẫn tuyệt đối của container app sau mỗi lần cập nhật /
/// cài lại → lưu tuyệt đối thì mọi file thành `missingFile`.
String relativePathOf(String incidentId, String evidenceId, String ext) =>
    '$incidentId/$evidenceId$ext';

/// Ảnh thu nhỏ của video: `.thumbs/<incidentId>/<evidenceId>.jpg` trong cùng
/// gốc. Suy ra từ id → không cần cột trong DB.
String thumbnailPathOf(String incidentId, String evidenceId) =>
    '.thumbs/$incidentId/$evidenceId.jpg';

File resolve(Directory root, String relativePath) =>
    File('${root.path}/$relativePath');

/// Copy vào thư mục app qua file `.tmp` rồi `rename` (cùng thư mục → nguyên tử):
/// app chết giữa lúc copy chỉ để lại `.tmp`, không bao giờ có file đúng tên mà
/// thiếu nội dung. `File.copy` chạy ở native, không đọc file vào RAM Dart.
Future<File> copyIntoApp({
  required Directory root,
  required String sourcePath,
  required String relativePath,
}) async {
  final target = resolve(root, relativePath);
  await target.parent.create(recursive: true);
  final tmp = await File(sourcePath).copy('${target.path}.tmp');
  return await tmp.rename(target.path);
}

/// Như [copyIntoApp] nhưng `rename` khi được (file tạm của image_picker / camera
/// cùng ổ với thư mục app → tức thì, không chép lại cả video). Khác ổ hoặc
/// rename lỗi → copy rồi xoá nguồn; xoá lỗi không ảnh hưởng gì.
Future<File> moveIntoApp({
  required Directory root,
  required String sourcePath,
  required String relativePath,
}) async {
  final target = resolve(root, relativePath);
  await target.parent.create(recursive: true);
  try {
    return await File(sourcePath).rename(target.path);
  } on FileSystemException {
    final file = await copyIntoApp(
      root: root,
      sourcePath: sourcePath,
      relativePath: relativePath,
    );
    unawaited(File(sourcePath).delete().then((_) {}, onError: (_) {}));
    return file;
  }
}

/// Xoá file trong [root] không còn hàng Drift ([keep] = đường dẫn tương đối
/// còn hàng) và mọi `.tmp`. **Chỉ gọi lúc khởi động, trước khi UI thêm được
/// file** – gọi giữa chừng có thể xoá file vừa copy mà chưa kịp ghi Drift.
Future<int> removeOrphanFiles(Directory root, Set<String> keep) async {
  // existsSync: lint avoid_slow_async_io – stat chỉ vài µs, bản async tốn thêm
  // một vòng qua thread pool của dart:io.
  if (!root.existsSync()) return 0;
  var removed = 0;
  await for (final entity in root.list(recursive: true)) {
    if (entity is! File) continue;
    final relative = entity.path.substring(root.path.length + 1);
    if (relative.endsWith('.tmp') || !keep.contains(relative)) {
      await entity.delete();
      removed++;
    }
  }
  return removed;
}

/// SHA-256 theo stream trong isolate riêng: RAM cố định (mỗi lần đọc ~64 KB),
/// UI không giật kể cả file 1 GB.
Future<String> sha256OfFile(String path) => Isolate.run(() async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString();
});

/// MIME theo đuôi file; đuôi lạ → theo loại.
String mimeOf(String ext, {required bool video}) => switch (ext) {
  '.jpg' || '.jpeg' => 'image/jpeg',
  '.png' => 'image/png',
  '.heic' => 'image/heic',
  '.mp4' => 'video/mp4',
  '.mov' => 'video/quicktime',
  _ => video ? 'video/mp4' : 'image/jpeg',
};
