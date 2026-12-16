import 'package:fc_native_video_thumbnail/fc_native_video_thumbnail.dart';
import 'package:fc_native_video_thumbnail/fc_native_video_thumbnail_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Ảnh thu nhỏ của video bằng API hệ điều hành (Android
/// `MediaMetadataRetriever`, iOS `AVAssetImageGenerator`) qua
/// `fc_native_video_thumbnail`. Tạo một lần khi thêm file, lưu JPEG.
@lazySingleton
class VideoThumbnailer {
  VideoThumbnailer() : this.withPlugin(FcNativeVideoThumbnail());

  @visibleForTesting
  VideoThumbnailer.withPlugin(this._plugin);

  final FcNativeVideoThumbnail _plugin;

  /// Cạnh dài tối đa (px): đủ nét cho ô 64 dp ở máy 3x, file chỉ vài chục KB.
  static const maxSide = 256;

  /// Lấy khung hình ở giây 1 (khung đầu hay đen / mờ); video ngắn hơn hoặc
  /// không tua được → khung đầu. `false` = không tạo được (video hỏng, định
  /// dạng lạ) – chỉ mất ảnh xem trước, không ảnh hưởng việc tải lên.
  Future<bool> write({required String video, required String jpeg}) async {
    for (final at in [
      FcVideoThumbnailTime(1, FcVideoThumbnailTimeUnit.seconds),
      null,
    ]) {
      try {
        final ok = await _plugin.saveThumbnailToFile(
          srcFile: video,
          destFile: jpeg,
          width: maxSide,
          height: maxSide,
          quality: 80,
          at: at,
        );
        if (ok) return true;
      } on Exception catch (e) {
        debugPrint('VideoThumbnailer: $e');
      }
    }
    return false;
  }
}
