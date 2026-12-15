import 'dart:async';
import 'dart:math';

import 'package:fleet_companion/modules/evidence/evidence.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Kết cục của một sự cố trong đợt tải.
enum UploadRowStatus {
  /// Còn file đang tải hoặc lỗi.
  inProgress,

  /// Hết việc, còn ít nhất một file trên máy (đã tải xong).
  uploaded,

  /// Hết việc vì mọi file (hoặc cả sự cố) đã bị xoá – không tải được gì.
  removed,
}

/// Một dòng của danh sách sự cố ở sheet. Viết tay: 3 field, không so sánh.
final class UploadRow {
  const UploadRow(
    this.upload, {
    this.status = UploadRowStatus.inProgress,
    this.deletedCount = 0,
  });

  final IncidentUpload upload;
  final UploadRowStatus status;

  /// Số file người dùng xoá trong lúc đợt đang tải.
  final int deletedCount;

  String get incidentId => upload.incidentId;

  /// Đã hết việc (xong hoặc bị xoá) → chạm vào thì bỏ dòng khỏi danh sách.
  bool get settled => status != UploadRowStatus.inProgress;
}

/// Trạng thái nút tròn nổi. `sealed` viết tay: 3 trường hợp, ít field, không
/// cần `copyWith`.
sealed class UploadIndicatorState {
  const UploadIndicatorState();
}

/// Không có gì đang tải / lỗi, hoặc người dùng đã chọn ẩn nút "xong".
final class UploadIndicatorHidden extends UploadIndicatorState {
  const UploadIndicatorHidden();
}

/// Còn file đang tải hoặc file lỗi.
final class UploadIndicatorActive extends UploadIndicatorState {
  const UploadIndicatorActive(
    this.summary, {
    required this.incidents,
    required this.progress,
  });

  /// Số file đang tải / lỗi cho nút tròn.
  final UploadSummary summary;

  /// % của **cả đợt** (0–1): sự cố đã xong tính đủ → không tụt khi một sự cố
  /// xong trước. Sự cố bị xoá không tính.
  final double progress;

  /// Danh sách cho sheet: **cả đợt** – sự cố đã xong / bị xoá vẫn giữ chỗ
  /// (tới khi người dùng chạm vào), không biến mất rồi hiện lại lúc xong hết.
  /// Sự cố gần nhất trước.
  final List<UploadRow> incidents;
}

/// Vừa hết việc – giữ nút (dấu tích) tới khi người dùng chọn ẩn.
/// [incidents]: các sự cố của đợt (đã tải / bị xoá), gần nhất trước.
final class UploadIndicatorDone extends UploadIndicatorState {
  const UploadIndicatorDone(this.incidents);

  final List<UploadRow> incidents;
}

/// Theo dõi một sự cố từ lúc có file tải trong đợt.
class _Track {
  _Track(this.last) : files = last.fileCount;

  IncidentUpload last;

  /// Số file lần gần nhất thấy – giảm = có file bị xoá (`verified` vẫn được
  /// đếm trong `doneCount` nên tải xong không làm giảm).
  int files;
  int deleted = 0;
  UploadRowStatus status = UploadRowStatus.inProgress;

  UploadRow get row => UploadRow(last, status: status, deletedCount: deleted);
}

/// Nút tròn nổi: tổng file bằng chứng chưa xong / lỗi trên mọi tab.
///
/// "Xong" chỉ khi trước đó **có file tải được**: chỉ còn file lỗi mà người
/// dùng xoá đi, hoặc xoá hết file đang tải → ẩn luôn, không báo "đã tải xong".
///
/// Sự cố rời khỏi tổng (hết file đang tải / lỗi) có hai khả năng: tải xong,
/// hoặc file bị xoá. Tổng không phân biệt được → đọc lại file còn trên máy
/// ([_resolve]).
@injectable
class UploadIndicatorCubit extends Cubit<UploadIndicatorState> {
  UploadIndicatorCubit(this._evidence) : super(const UploadIndicatorHidden()) {
    // asyncMap: xử lý tuần tự, lần sau chờ lần trước đọc xong file.
    _sub = _evidence.watchSummary().asyncMap(_onSummary).listen((_) {});
  }

  final EvidenceRepository _evidence;
  late final StreamSubscription<void> _sub;

  /// Sự cố của đợt này (từ lúc nút hiện), thứ tự gặp lần đầu (đọc ngược →
  /// sự cố mới nhất trước).
  final _tracks = <String, _Track>{};

  Future<void> _onSummary(UploadSummary summary) async {
    final current = {for (final i in summary.incidents) i.incidentId: i};
    for (final i in summary.incidents.reversed) {
      final track = _tracks[i.incidentId];
      if (track == null) {
        // Chỉ có file lỗi, chưa tải gì trong đợt → không theo dõi.
        if (i.activeCount > 0) _tracks[i.incidentId] = _Track(i);
        continue;
      }
      if (i.fileCount < track.files) track.deleted += track.files - i.fileCount;
      track
        ..files = i.fileCount
        ..last = i
        ..status = UploadRowStatus.inProgress;
    }
    for (final track in _tracks.values) {
      if (track.status == UploadRowStatus.inProgress &&
          !current.containsKey(track.last.incidentId)) {
        await _resolve(track);
      }
    }
    if (isClosed) return;

    if (summary.isVisible) {
      final rows = [
        for (final t in _tracks.values.toList().reversed)
          if (current[t.last.incidentId] case final live?)
            UploadRow(live, deletedCount: t.deleted)
          else
            t.row,
        for (final i in summary.incidents)
          if (!_tracks.containsKey(i.incidentId)) UploadRow(i),
      ];
      final counted = rows.where((r) => r.status != UploadRowStatus.removed);
      final total = counted.fold(0, (s, r) => s + r.upload.totalBytes);
      final uploaded = counted.fold(0, (s, r) => s + r.upload.uploadedBytes);
      emit(
        UploadIndicatorActive(
          summary,
          incidents: rows,
          progress: total == 0 ? summary.progress : uploaded / total,
        ),
      );
      return;
    }
    if (state is UploadIndicatorDone) return; // chờ người dùng chọn ẩn
    if (_tracks.values.any((t) => t.status == UploadRowStatus.uploaded)) {
      emit(UploadIndicatorDone(_rows()));
    } else {
      // Không có gì tải được (chỉ lỗi / xoá hết) → không báo "xong".
      _tracks.clear();
      if (state is UploadIndicatorActive) emit(const UploadIndicatorHidden());
    }
  }

  /// Sự cố vừa rời khỏi tổng: còn file trên máy → tải xong (file thiếu so
  /// với lần cuối là bị xoá); không còn file / sự cố đã bị xoá → `removed`.
  Future<void> _resolve(_Track track) async {
    final id = track.last.incidentId;
    final remaining = (await _evidence.watchEvidence(id).first).length;
    track.deleted += max(0, track.files - remaining);
    track.files = remaining;
    if (remaining == 0) {
      track.status = UploadRowStatus.removed;
    } else {
      track
        ..status = UploadRowStatus.uploaded
        ..last = track.last.copyWith(
          activeCount: 0,
          errorCount: 0,
          uploadedBytes: track.last.totalBytes,
        );
    }
  }

  List<UploadRow> _rows() => [
    for (final t in _tracks.values.toList().reversed) t.row,
  ];

  /// Người dùng chạm dòng đã xong / bị xoá ở sheet → bỏ dòng đó. Hết dòng ở
  /// trạng thái "xong" → ẩn nút. Dòng còn đang tải không bỏ được.
  void dismiss(String incidentId) {
    final track = _tracks[incidentId];
    if (track == null || track.status == UploadRowStatus.inProgress) return;
    _tracks.remove(incidentId);
    switch (state) {
      case UploadIndicatorDone():
        emit(
          _tracks.isEmpty
              ? const UploadIndicatorHidden()
              : UploadIndicatorDone(_rows()),
        );
      case UploadIndicatorActive(
        :final summary,
        :final incidents,
        :final progress,
      ):
        emit(
          UploadIndicatorActive(
            summary,
            incidents: [
              for (final r in incidents)
                if (r.incidentId != incidentId) r,
            ],
            progress: progress,
          ),
        );
      case UploadIndicatorHidden():
        break;
    }
  }

  /// Người dùng bấm "Ẩn" ở danh sách "xong" → ẩn, bắt đầu đợt mới.
  void hide() {
    if (state is! UploadIndicatorDone) return;
    _tracks.clear();
    emit(const UploadIndicatorHidden());
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return await super.close();
  }
}
