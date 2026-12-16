import 'package:bloc_test/bloc_test.dart';
import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/incident/incident_report/bloc/incident_report_cubit.dart';
import 'package:fleet_companion/features/incident/incident_report/incident_report_page.dart';
import 'package:fleet_companion/features/incident/incident_report/popup/evidence_detail_sheet.dart';
import 'package:fleet_companion/features/incident/incident_report/widgets/attachment_tile.dart';
import 'package:fleet_companion/l10n/gen/app_localizations.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/loading/bloc/loading_cubit.dart';
import 'package:fleet_companion/shared/loading/loading_controller.dart';
import 'package:fleet_companion/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCubit extends MockCubit<IncidentReportState>
    implements IncidentReportCubit;

void main() {
  late _MockCubit cubit;
  final at = DateTime(2026, 12, 11, 9, 38);

  Evidence file(String id, String name, EvidenceState state) => Evidence(
    id: id,
    incidentId: 'i1',
    fileName: name,
    kind: EvidenceKind.video,
    sizeBytes: 1000,
    state: state,
    uploadedBytes: state == EvidenceState.verified ? 1000 : 400,
    createdAt: at,
  );

  setUp(() {
    cubit = _MockCubit();
    when(() => cubit.state).thenReturn(
      IncidentReportState(
        incidentId: 'i1',
        incident: Incident(id: 'i1', type: IncidentType.dtc, occurredAt: at),
        evidence: [
          file('e1', 'first.mp4', EvidenceState.verified),
          file('e2', 'second.mp4', EvidenceState.uploading),
        ],
      ),
    );
  });

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<IncidentReportCubit>.value(value: cubit),
          RepositoryProvider.value(value: LoadingController(LoadingCubit())),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const IncidentReportPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tile(String id) =>
      find.byWidgetPredicate((w) => w is AttachmentTile && w.evidence.id == id);

  testWidgets('điện thoại → không có pane; bấm file mở bottom sheet', (
    tester,
  ) async {
    await pump(tester, const Size(390, 844));
    expect(find.byType(EvidenceDetailSheet), findsNothing);

    await tester.tap(tile('e2'));
    await tester.pumpAndSettle();
    expect(find.byType(EvidenceDetailSheet), findsOneWidget);
  });

  testWidgets('màn rộng → chi tiết file đầu ở pane phải; bấm file đổi pane', (
    tester,
  ) async {
    await pump(tester, const Size(1200, 900));

    EvidenceDetailSheet detail() =>
        tester.widget(find.byType(EvidenceDetailSheet));
    expect(detail().evidenceId, 'e1');
    expect(detail().embedded, isTrue);
    expect(tester.widget<AttachmentTile>(tile('e1')).selected, isTrue);

    await tester.tap(tile('e2'));
    await tester.pumpAndSettle();
    // Vẫn một chi tiết (không mở thêm sheet), giờ là file thứ hai.
    expect(find.byType(EvidenceDetailSheet), findsOneWidget);
    expect(detail().evidenceId, 'e2');
    expect(tester.widget<AttachmentTile>(tile('e2')).selected, isTrue);
    expect(tester.widget<AttachmentTile>(tile('e1')).selected, isFalse);
  });

  testWidgets('chọn từ thư viện có file quá lớn → toast cảnh báo', (
    tester,
  ) async {
    when(
      () => cubit.pickFromLibrary(),
    ).thenAnswer((_) async => const Ok((added: 1, tooLarge: 2, overLimit: 0)));
    await pump(tester, const Size(390, 844));

    await tester.ensureVisible(find.text('Choose from library'));
    await tester.tap(find.text('Choose from library'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    verify(() => cubit.pickFromLibrary()).called(1);
    expect(
      find.text('2 files are larger than 1024 MB and were not added'),
      findsOneWidget,
    );
    // Toast tự ẩn sau 4 s – chờ hết để không còn timer khi kết thúc test.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('nháp → nhắc lưu trên máy; bấm Gửi sự cố gọi submit', (
    tester,
  ) async {
    when(cubit.submit).thenAnswer((_) async => const Ok(unit));
    await pump(tester, const Size(390, 844));
    expect(
      find.text('Files stay on this device until you send the incident'),
      findsOneWidget,
    );

    await tester.tap(find.text('Send incident'));
    await tester.pump();
    verify(cubit.submit).called(1);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('đã gửi → ẩn nút Gửi sự cố, hiện tiến độ', (tester) async {
    when(() => cubit.state).thenReturn(
      cubit.state.copyWith(
        incident: cubit.state.incident!.copyWith(submittedAt: at),
      ),
    );
    await pump(tester, const Size(390, 844));
    expect(find.text('Send incident'), findsNothing);
    expect(find.text('Sent · uploading 1/2'), findsOneWidget);
  });

  testWidgets('đủ 1 video → nút quay video tắt', (tester) async {
    await pump(tester, const Size(390, 844));
    final video = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Record video'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(video.onPressed, isNull);
    expect(find.text('Up to 1 video and 3 photos'), findsOneWidget);
  });
}
