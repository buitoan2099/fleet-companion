import 'package:fleet_companion/features/incident/shared/evidence_thumbnail.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Evidence video({String? thumb, Duration? duration}) => Evidence(
    id: 'e1',
    incidentId: 'i1',
    fileName: 'clip.mp4',
    kind: EvidenceKind.video,
    sizeBytes: 1000,
    state: EvidenceState.verified,
    uploadedBytes: 1000,
    createdAt: DateTime.utc(2026, 12, 11),
    thumbnailPath: thumb,
    duration: duration,
  );

  Future<void> pump(WidgetTester tester, Evidence e) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Center(child: EvidenceThumbnail(evidence: e, size: 64)),
    ),
  );

  testWidgets('video có ảnh thu nhỏ → Image.file + thời lượng góc dưới', (
    tester,
  ) async {
    await pump(
      tester,
      video(
        thumb: '/data/.thumbs/i1/e1.jpg',
        duration: const Duration(minutes: 1, seconds: 5),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as ResizeImage).imageProvider, isA<FileImage>());
    expect(
      ((image.image as ResizeImage).imageProvider as FileImage).file.path,
      '/data/.thumbs/i1/e1.jpg',
    );
    expect(find.text('1:05'), findsOneWidget);
  });

  testWidgets('video không có thời lượng → không có nhãn', (tester) async {
    await pump(tester, video());
    expect(find.byType(Image), findsNothing);
    expect(find.textContaining(':'), findsNothing);
  });
}
