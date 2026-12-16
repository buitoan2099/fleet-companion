import 'dart:async';

import 'package:fleet_companion/core/result/result.dart';
import 'package:fleet_companion/features/incident/incident_report/bloc/incident_report_state.dart';
import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:fleet_companion/shared/media/media_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'package:fleet_companion/features/incident/incident_report/bloc/incident_report_state.dart';

/// Ghi nhận sự cố: thông tin sự cố + danh sách file (tự cập nhật
/// tiến độ tải qua `watch`). Việc tải chạy ở `SyncRepository`, không ở đây –
/// rời màn không dừng tải.
///
/// Nháp → gửi: file thêm vào chỉ nằm trên máy tới khi [submit]. Giới hạn
/// `EvidenceLimits` (1 video, 3 ảnh) kiểm ở đây và ở server (409).
///
/// Cubit: ghi chú lưu khi ô nhập mất focus / rời màn (không lưu theo từng phím
/// → không cần debounce, mỗi lần lưu là một lần gửi server).
@injectable
class IncidentReportCubit extends Cubit<IncidentReportState> {
  IncidentReportCubit(this._evidence, this._picker)
    : super(const IncidentReportState());

  final EvidenceRepository _evidence;
  final MediaPicker _picker;
  StreamSubscription<Incident?>? _incidentSub;
  StreamSubscription<List<Evidence>>? _evidenceSub;

  /// Đã đối chiếu với server trong phiên màn này (chỉ một lần, xem
  /// [_maybeRefresh]).
  bool _refreshed = false;

  /// Chữ ghi chú đang gõ, chưa lưu (`null` = không có gì cần lưu, xem [saveNote]).
  String? draftNote;

  /// Mở sự cố có sẵn.
  void open(String incidentId) {
    emit(state.copyWith(incidentId: incidentId));
    _incidentSub = _evidence.watchIncident(incidentId).listen((i) {
      emit(state.copyWith(incident: i));
      _maybeRefresh();
    });
    _evidenceSub = _evidence.watchEvidence(incidentId).listen((list) {
      emit(state.copyWith(evidence: list));
      _maybeRefresh();
    });
  }

  /// Tải xong hết → hỏi server một lần để màn khớp dữ liệu thật (file server
  /// đã mất thì repository đưa về hàng chờ, danh sách tự cập nhật). Lỗi mạng
  /// bỏ qua: chỉ là đối chiếu, không chặn gì.
  void _maybeRefresh() {
    final id = state.incidentId;
    if (_refreshed || id == null || !state.allUploaded) return;
    _refreshed = true;
    unawaited(_evidence.refreshFromServer(id));
  }

  /// "Gửi sự cố": lưu ghi chú đang gõ rồi đánh dấu đã gửi – bộ đồng bộ tải
  /// sự cố + file lên (mất mạng thì có mạng lại tự gửi).
  Future<Result<Unit>> submit() async {
    final id = state.incidentId;
    if (id == null || !state.canSubmit) return const Ok(unit);
    final saved = await saveNote();
    if (saved case Err(:final failure)) return Err(failure);
    return await _evidence.submit(id);
  }

  /// Tạo sự cố mới (gắn chuyến + vị trí nếu có) rồi mở.
  Future<void> create({
    IncidentType type = IncidentType.other,
    String? tripId,
    double? lat,
    double? lng,
  }) async {
    final created = await _evidence.createIncident(
      type: type,
      tripId: tripId,
      lat: lat,
      lng: lng,
    );
    if (isClosed) return;
    switch (created) {
      case Ok(value: final id):
        open(id);
      case Err(:final failure):
        emit(state.copyWith(openFailure: failure));
    }
  }

  /// Ô ghi chú mất focus / rời màn → lưu (nếu có đổi).
  Future<Result<Unit>> saveNote() async {
    final id = state.incidentId;
    final note = draftNote;
    if (id == null || note == null) return const Ok(unit);
    draftNote = null;
    return await _evidence.updateNote(id, note.trim());
  }

  /// Chụp ảnh / quay video → copy vào app. `Ok(null)` = người dùng huỷ.
  Future<Result<Evidence?>> capture(EvidenceKind kind) async {
    final id = state.incidentId;
    if (id == null || state.capturing || !state.canAdd(kind)) {
      return const Ok(null);
    }
    emit(state.copyWith(capturing: true));
    try {
      final picked = await switch (kind) {
        EvidenceKind.photo => _picker.takePhoto(),
        EvidenceKind.video => _picker.recordVideo(),
      };
      switch (picked) {
        case Err(:final failure):
          return Err(failure);
        case Ok(value: null):
          return const Ok(null);
        case Ok(value: final String path):
          return await _evidence.addFile(
            incidentId: id,
            sourcePath: path,
            kind: kind,
          );
      }
    } finally {
      if (!isClosed) emit(state.copyWith(capturing: false));
    }
  }

  /// File thư viện lớn hơn chừng này bị bỏ ngay lúc chọn. Bằng
  /// `MAX_UPLOAD_MB` của server public: gửi lên sẽ bị 413 mà sync chỉ thử lại.
  static const maxLibraryFileMb = 1024;

  /// Chọn ảnh / video có sẵn → thêm từng file như file vừa chụp. File quá
  /// [maxLibraryFileMb] hoặc vượt giới hạn số file mỗi loại bị bỏ (trả về số
  /// lượng để UI báo). Lỗi thêm một file → dừng, trả lỗi (các file trước đó
  /// đã thêm vẫn giữ).
  Future<Result<({int added, int tooLarge, int overLimit})>>
  pickFromLibrary() async {
    const none = (added: 0, tooLarge: 0, overLimit: 0);
    final id = state.incidentId;
    if (id == null || state.capturing || !state.canAddAny) {
      return const Ok(none);
    }
    // Picker chỉ chặn được tổng số; từng loại kiểm lại bên dưới.
    final left = {for (final k in EvidenceKind.values) k: state.remaining(k)};
    emit(state.copyWith(capturing: true));
    try {
      final picked = await _picker.pickFromLibrary(
        limit: left.values.fold<int>(0, (a, b) => a + b),
      );
      if (picked case Err(:final failure)) return Err(failure);
      final files = picked.valueOrNull!;
      var added = 0;
      var tooLarge = 0;
      var overLimit = 0;
      for (final f in files) {
        final kind = f.isVideo ? EvidenceKind.video : EvidenceKind.photo;
        if (left[kind]! <= 0) {
          overLimit++;
          continue;
        }
        if (f.bytes > maxLibraryFileMb << 20) {
          tooLarge++;
          continue;
        }
        final result = await _evidence.addFile(
          incidentId: id,
          sourcePath: f.path,
          kind: kind,
        );
        if (result case Err(:final failure)) return Err(failure);
        left[kind] = left[kind]! - 1;
        added++;
      }
      return Ok((added: added, tooLarge: tooLarge, overLimit: overLimit));
    } finally {
      if (!isClosed) emit(state.copyWith(capturing: false));
    }
  }

  Future<Result<Unit>> restart(String evidenceId) =>
      _evidence.restart(evidenceId);

  Future<Result<Unit>> delete(String evidenceId) =>
      _evidence.delete(evidenceId);

  @override
  Future<void> close() async {
    await saveNote();
    await _incidentSub?.cancel();
    await _evidenceSub?.cancel();
    return await super.close();
  }
}
