import 'dart:io';

import 'package:fleet_companion/features/incident/shared/format_video_duration.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/base/app_icon.dart';
import 'package:flutter/material.dart';

/// Ảnh thu nhỏ vuông [size], bo 12. Ảnh: chính file. Video: khung hình tạo
/// lúc thêm file + thời lượng ở góc dưới phải. Không đọc được → ô
/// `surfaceHigh` + icon (video vẫn kèm thời lượng nếu có).
class EvidenceThumbnail extends StatelessWidget {
  const EvidenceThumbnail({required this.evidence, this.size = 52, super.key});

  final Evidence evidence;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final video = evidence.kind == EvidenceKind.video;
    final path = video ? evidence.thumbnailPath : evidence.localPath;
    final placeholder = ColoredBox(
      color: colors.surfaceHigh,
      child: Center(
        child: AppIcon(
          video ? AppIcons.video : AppIcons.camera,
          size: 22,
          color: colors.textMuted,
        ),
      ),
    );
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final duration = evidence.duration;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (path != null)
              Image.file(
                File(path),
                fit: BoxFit.cover,
                // Giải mã đúng cỡ hiển thị – ảnh 12 MP không nằm nguyên trong RAM.
                cacheWidth: (size * dpr).round(),
                errorBuilder: (_, _, _) => placeholder,
              )
            else
              placeholder,
            if (video && duration != null)
              Positioned(
                right: 4,
                bottom: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.background.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    child: Text(
                      formatVideoDuration(duration),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
