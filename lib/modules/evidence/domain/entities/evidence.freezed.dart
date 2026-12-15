// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'evidence.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Evidence {

 String get id; String get incidentId; String get fileName; EvidenceKind get kind; int get sizeBytes; EvidenceState get state; int get uploadedBytes; DateTime get createdAt; String? get sha256;/// Đường dẫn **tuyệt đối** đã resolve (để UI hiện ảnh) – repository tính
/// khi đọc, không lưu (Drift chỉ giữ đường dẫn tương đối).
 String? get localPath;/// Video: ảnh thu nhỏ (JPEG) tạo lúc thêm file. File có thể không tồn tại
/// (tạo lỗi, video thêm trước khi có tính năng) → UI hiện icon.
 String? get thumbnailPath;/// Video: thời lượng; `null` khi không đọc được.
 Duration? get duration;/// Sự cố còn là nháp → file chỉ ở trên máy, chưa gửi.
 bool get draft;
/// Create a copy of Evidence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EvidenceCopyWith<Evidence> get copyWith => _$EvidenceCopyWithImpl<Evidence>(this as Evidence, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Evidence;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Evidence&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.incidentId, _this.incidentId) || other.incidentId == _this.incidentId)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.uploadedBytes, _this.uploadedBytes) || other.uploadedBytes == _this.uploadedBytes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.sha256, _this.sha256) || other.sha256 == _this.sha256)&&(identical(other.localPath, _this.localPath) || other.localPath == _this.localPath)&&(identical(other.thumbnailPath, _this.thumbnailPath) || other.thumbnailPath == _this.thumbnailPath)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.draft, _this.draft) || other.draft == _this.draft));
}


@override
int get hashCode {
  final _this = this as Evidence;
  return Object.hash(runtimeType,_this.id,_this.incidentId,_this.fileName,_this.kind,_this.sizeBytes,_this.state,_this.uploadedBytes,_this.createdAt,_this.sha256,_this.localPath,_this.thumbnailPath,_this.duration,_this.draft);
}

@override
String toString() {
  final _this = this as Evidence;
  return 'Evidence(id: ${_this.id}, incidentId: ${_this.incidentId}, fileName: ${_this.fileName}, kind: ${_this.kind}, sizeBytes: ${_this.sizeBytes}, state: ${_this.state}, uploadedBytes: ${_this.uploadedBytes}, createdAt: ${_this.createdAt}, sha256: ${_this.sha256}, localPath: ${_this.localPath}, thumbnailPath: ${_this.thumbnailPath}, duration: ${_this.duration}, draft: ${_this.draft})';
}


}

/// @nodoc
abstract mixin class $EvidenceCopyWith<$Res>  {
  factory $EvidenceCopyWith(Evidence value, $Res Function(Evidence) _then) = _$EvidenceCopyWithImpl;
@useResult
$Res call({
 String id, String incidentId, String fileName, EvidenceKind kind, int sizeBytes, EvidenceState state, int uploadedBytes, DateTime createdAt, String? sha256, String? localPath, String? thumbnailPath, Duration? duration, bool draft
});




}
/// @nodoc
class _$EvidenceCopyWithImpl<$Res>
    implements $EvidenceCopyWith<$Res> {
  _$EvidenceCopyWithImpl(this._self, this._then);

  final Evidence _self;
  final $Res Function(Evidence) _then;

/// Create a copy of Evidence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? incidentId = null,Object? fileName = null,Object? kind = null,Object? sizeBytes = null,Object? state = null,Object? uploadedBytes = null,Object? createdAt = null,Object? sha256 = freezed,Object? localPath = freezed,Object? thumbnailPath = freezed,Object? duration = freezed,Object? draft = null,}) {
  return _then(Evidence(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,incidentId: null == incidentId ? _self.incidentId : incidentId // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EvidenceKind,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as EvidenceState,uploadedBytes: null == uploadedBytes ? _self.uploadedBytes : uploadedBytes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sha256: freezed == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String?,localPath: freezed == localPath ? _self.localPath : localPath // ignore: cast_nullable_to_non_nullable
as String?,thumbnailPath: freezed == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Evidence].
extension EvidencePatterns on Evidence {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Evidence value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Evidence() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Evidence value)  $default,){
final _that = this;
switch (_that) {
case _Evidence():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Evidence value)?  $default,){
final _that = this;
switch (_that) {
case _Evidence() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String incidentId,  String fileName,  EvidenceKind kind,  int sizeBytes,  EvidenceState state,  int uploadedBytes,  DateTime createdAt,  String? sha256,  String? localPath,  String? thumbnailPath,  Duration? duration,  bool draft)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Evidence() when $default != null:
return $default(_that.id,_that.incidentId,_that.fileName,_that.kind,_that.sizeBytes,_that.state,_that.uploadedBytes,_that.createdAt,_that.sha256,_that.localPath,_that.thumbnailPath,_that.duration,_that.draft);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String incidentId,  String fileName,  EvidenceKind kind,  int sizeBytes,  EvidenceState state,  int uploadedBytes,  DateTime createdAt,  String? sha256,  String? localPath,  String? thumbnailPath,  Duration? duration,  bool draft)  $default,) {final _that = this;
switch (_that) {
case _Evidence():
return $default(_that.id,_that.incidentId,_that.fileName,_that.kind,_that.sizeBytes,_that.state,_that.uploadedBytes,_that.createdAt,_that.sha256,_that.localPath,_that.thumbnailPath,_that.duration,_that.draft);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String incidentId,  String fileName,  EvidenceKind kind,  int sizeBytes,  EvidenceState state,  int uploadedBytes,  DateTime createdAt,  String? sha256,  String? localPath,  String? thumbnailPath,  Duration? duration,  bool draft)?  $default,) {final _that = this;
switch (_that) {
case _Evidence() when $default != null:
return $default(_that.id,_that.incidentId,_that.fileName,_that.kind,_that.sizeBytes,_that.state,_that.uploadedBytes,_that.createdAt,_that.sha256,_that.localPath,_that.thumbnailPath,_that.duration,_that.draft);case _:
  return null;

}
}

}

/// @nodoc


class _Evidence extends Evidence {
  const _Evidence({required this.id, required this.incidentId, required this.fileName, required this.kind, required this.sizeBytes, required this.state, required this.uploadedBytes, required this.createdAt, this.sha256, this.localPath, this.thumbnailPath, this.duration, this.draft = false}): super._();
  

@override final  String id;
@override final  String incidentId;
@override final  String fileName;
@override final  EvidenceKind kind;
@override final  int sizeBytes;
@override final  EvidenceState state;
@override final  int uploadedBytes;
@override final  DateTime createdAt;
@override final  String? sha256;
/// Đường dẫn **tuyệt đối** đã resolve (để UI hiện ảnh) – repository tính
/// khi đọc, không lưu (Drift chỉ giữ đường dẫn tương đối).
@override final  String? localPath;
/// Video: ảnh thu nhỏ (JPEG) tạo lúc thêm file. File có thể không tồn tại
/// (tạo lỗi, video thêm trước khi có tính năng) → UI hiện icon.
@override final  String? thumbnailPath;
/// Video: thời lượng; `null` khi không đọc được.
@override final  Duration? duration;
/// Sự cố còn là nháp → file chỉ ở trên máy, chưa gửi.
@override@JsonKey() final  bool draft;

/// Create a copy of Evidence
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EvidenceCopyWith<_Evidence> get copyWith => __$EvidenceCopyWithImpl<_Evidence>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Evidence&&(identical(other.id, id) || other.id == id)&&(identical(other.incidentId, incidentId) || other.incidentId == incidentId)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.state, state) || other.state == state)&&(identical(other.uploadedBytes, uploadedBytes) || other.uploadedBytes == uploadedBytes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.sha256, sha256) || other.sha256 == sha256)&&(identical(other.localPath, localPath) || other.localPath == localPath)&&(identical(other.thumbnailPath, thumbnailPath) || other.thumbnailPath == thumbnailPath)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.draft, draft) || other.draft == draft));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,incidentId,fileName,kind,sizeBytes,state,uploadedBytes,createdAt,sha256,localPath,thumbnailPath,duration,draft);
}

@override
String toString() {
    return 'Evidence(id: $id, incidentId: $incidentId, fileName: $fileName, kind: $kind, sizeBytes: $sizeBytes, state: $state, uploadedBytes: $uploadedBytes, createdAt: $createdAt, sha256: $sha256, localPath: $localPath, thumbnailPath: $thumbnailPath, duration: $duration, draft: $draft)';
}


}

/// @nodoc
abstract mixin class _$EvidenceCopyWith<$Res> implements $EvidenceCopyWith<$Res> {
  factory _$EvidenceCopyWith(_Evidence value, $Res Function(_Evidence) _then) = __$EvidenceCopyWithImpl;
@override @useResult
$Res call({
 String id, String incidentId, String fileName, EvidenceKind kind, int sizeBytes, EvidenceState state, int uploadedBytes, DateTime createdAt, String? sha256, String? localPath, String? thumbnailPath, Duration? duration, bool draft
});




}
/// @nodoc
class __$EvidenceCopyWithImpl<$Res>
    implements _$EvidenceCopyWith<$Res> {
  __$EvidenceCopyWithImpl(this._self, this._then);

  final _Evidence _self;
  final $Res Function(_Evidence) _then;

/// Create a copy of Evidence
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? incidentId = null,Object? fileName = null,Object? kind = null,Object? sizeBytes = null,Object? state = null,Object? uploadedBytes = null,Object? createdAt = null,Object? sha256 = freezed,Object? localPath = freezed,Object? thumbnailPath = freezed,Object? duration = freezed,Object? draft = null,}) {
  return _then(_Evidence(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,incidentId: null == incidentId ? _self.incidentId : incidentId // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EvidenceKind,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as EvidenceState,uploadedBytes: null == uploadedBytes ? _self.uploadedBytes : uploadedBytes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sha256: freezed == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String?,localPath: freezed == localPath ? _self.localPath : localPath // ignore: cast_nullable_to_non_nullable
as String?,thumbnailPath: freezed == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$IncidentUpload {

 String get incidentId; IncidentType get type; DateTime get occurredAt; int get activeCount; int get errorCount;/// File đã `verified` của sự cố còn đang tải – cùng [activeCount] và
/// [errorCount] cho biết số file hiện có (số giảm = có file bị xoá).
 int get doneCount; int get uploadedBytes; int get totalBytes;
/// Create a copy of IncidentUpload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IncidentUploadCopyWith<IncidentUpload> get copyWith => _$IncidentUploadCopyWithImpl<IncidentUpload>(this as IncidentUpload, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IncidentUpload;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IncidentUpload&&(identical(other.incidentId, _this.incidentId) || other.incidentId == _this.incidentId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.activeCount, _this.activeCount) || other.activeCount == _this.activeCount)&&(identical(other.errorCount, _this.errorCount) || other.errorCount == _this.errorCount)&&(identical(other.doneCount, _this.doneCount) || other.doneCount == _this.doneCount)&&(identical(other.uploadedBytes, _this.uploadedBytes) || other.uploadedBytes == _this.uploadedBytes)&&(identical(other.totalBytes, _this.totalBytes) || other.totalBytes == _this.totalBytes));
}


@override
int get hashCode {
  final _this = this as IncidentUpload;
  return Object.hash(runtimeType,_this.incidentId,_this.type,_this.occurredAt,_this.activeCount,_this.errorCount,_this.doneCount,_this.uploadedBytes,_this.totalBytes);
}

@override
String toString() {
  final _this = this as IncidentUpload;
  return 'IncidentUpload(incidentId: ${_this.incidentId}, type: ${_this.type}, occurredAt: ${_this.occurredAt}, activeCount: ${_this.activeCount}, errorCount: ${_this.errorCount}, doneCount: ${_this.doneCount}, uploadedBytes: ${_this.uploadedBytes}, totalBytes: ${_this.totalBytes})';
}


}

/// @nodoc
abstract mixin class $IncidentUploadCopyWith<$Res>  {
  factory $IncidentUploadCopyWith(IncidentUpload value, $Res Function(IncidentUpload) _then) = _$IncidentUploadCopyWithImpl;
@useResult
$Res call({
 String incidentId, IncidentType type, DateTime occurredAt, int activeCount, int errorCount, int doneCount, int uploadedBytes, int totalBytes
});




}
/// @nodoc
class _$IncidentUploadCopyWithImpl<$Res>
    implements $IncidentUploadCopyWith<$Res> {
  _$IncidentUploadCopyWithImpl(this._self, this._then);

  final IncidentUpload _self;
  final $Res Function(IncidentUpload) _then;

/// Create a copy of IncidentUpload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? incidentId = null,Object? type = null,Object? occurredAt = null,Object? activeCount = null,Object? errorCount = null,Object? doneCount = null,Object? uploadedBytes = null,Object? totalBytes = null,}) {
  return _then(IncidentUpload(
incidentId: null == incidentId ? _self.incidentId : incidentId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as IncidentType,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,activeCount: null == activeCount ? _self.activeCount : activeCount // ignore: cast_nullable_to_non_nullable
as int,errorCount: null == errorCount ? _self.errorCount : errorCount // ignore: cast_nullable_to_non_nullable
as int,doneCount: null == doneCount ? _self.doneCount : doneCount // ignore: cast_nullable_to_non_nullable
as int,uploadedBytes: null == uploadedBytes ? _self.uploadedBytes : uploadedBytes // ignore: cast_nullable_to_non_nullable
as int,totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [IncidentUpload].
extension IncidentUploadPatterns on IncidentUpload {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IncidentUpload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IncidentUpload() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IncidentUpload value)  $default,){
final _that = this;
switch (_that) {
case _IncidentUpload():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IncidentUpload value)?  $default,){
final _that = this;
switch (_that) {
case _IncidentUpload() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String incidentId,  IncidentType type,  DateTime occurredAt,  int activeCount,  int errorCount,  int doneCount,  int uploadedBytes,  int totalBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IncidentUpload() when $default != null:
return $default(_that.incidentId,_that.type,_that.occurredAt,_that.activeCount,_that.errorCount,_that.doneCount,_that.uploadedBytes,_that.totalBytes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String incidentId,  IncidentType type,  DateTime occurredAt,  int activeCount,  int errorCount,  int doneCount,  int uploadedBytes,  int totalBytes)  $default,) {final _that = this;
switch (_that) {
case _IncidentUpload():
return $default(_that.incidentId,_that.type,_that.occurredAt,_that.activeCount,_that.errorCount,_that.doneCount,_that.uploadedBytes,_that.totalBytes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String incidentId,  IncidentType type,  DateTime occurredAt,  int activeCount,  int errorCount,  int doneCount,  int uploadedBytes,  int totalBytes)?  $default,) {final _that = this;
switch (_that) {
case _IncidentUpload() when $default != null:
return $default(_that.incidentId,_that.type,_that.occurredAt,_that.activeCount,_that.errorCount,_that.doneCount,_that.uploadedBytes,_that.totalBytes);case _:
  return null;

}
}

}

/// @nodoc


class _IncidentUpload extends IncidentUpload {
  const _IncidentUpload({required this.incidentId, required this.type, required this.occurredAt, this.activeCount = 0, this.errorCount = 0, this.doneCount = 0, this.uploadedBytes = 0, this.totalBytes = 0}): super._();
  

@override final  String incidentId;
@override final  IncidentType type;
@override final  DateTime occurredAt;
@override@JsonKey() final  int activeCount;
@override@JsonKey() final  int errorCount;
/// File đã `verified` của sự cố còn đang tải – cùng [activeCount] và
/// [errorCount] cho biết số file hiện có (số giảm = có file bị xoá).
@override@JsonKey() final  int doneCount;
@override@JsonKey() final  int uploadedBytes;
@override@JsonKey() final  int totalBytes;

/// Create a copy of IncidentUpload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IncidentUploadCopyWith<_IncidentUpload> get copyWith => __$IncidentUploadCopyWithImpl<_IncidentUpload>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IncidentUpload&&(identical(other.incidentId, incidentId) || other.incidentId == incidentId)&&(identical(other.type, type) || other.type == type)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.activeCount, activeCount) || other.activeCount == activeCount)&&(identical(other.errorCount, errorCount) || other.errorCount == errorCount)&&(identical(other.doneCount, doneCount) || other.doneCount == doneCount)&&(identical(other.uploadedBytes, uploadedBytes) || other.uploadedBytes == uploadedBytes)&&(identical(other.totalBytes, totalBytes) || other.totalBytes == totalBytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,incidentId,type,occurredAt,activeCount,errorCount,doneCount,uploadedBytes,totalBytes);
}

@override
String toString() {
    return 'IncidentUpload(incidentId: $incidentId, type: $type, occurredAt: $occurredAt, activeCount: $activeCount, errorCount: $errorCount, doneCount: $doneCount, uploadedBytes: $uploadedBytes, totalBytes: $totalBytes)';
}


}

/// @nodoc
abstract mixin class _$IncidentUploadCopyWith<$Res> implements $IncidentUploadCopyWith<$Res> {
  factory _$IncidentUploadCopyWith(_IncidentUpload value, $Res Function(_IncidentUpload) _then) = __$IncidentUploadCopyWithImpl;
@override @useResult
$Res call({
 String incidentId, IncidentType type, DateTime occurredAt, int activeCount, int errorCount, int doneCount, int uploadedBytes, int totalBytes
});




}
/// @nodoc
class __$IncidentUploadCopyWithImpl<$Res>
    implements _$IncidentUploadCopyWith<$Res> {
  __$IncidentUploadCopyWithImpl(this._self, this._then);

  final _IncidentUpload _self;
  final $Res Function(_IncidentUpload) _then;

/// Create a copy of IncidentUpload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? incidentId = null,Object? type = null,Object? occurredAt = null,Object? activeCount = null,Object? errorCount = null,Object? doneCount = null,Object? uploadedBytes = null,Object? totalBytes = null,}) {
  return _then(_IncidentUpload(
incidentId: null == incidentId ? _self.incidentId : incidentId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as IncidentType,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,activeCount: null == activeCount ? _self.activeCount : activeCount // ignore: cast_nullable_to_non_nullable
as int,errorCount: null == errorCount ? _self.errorCount : errorCount // ignore: cast_nullable_to_non_nullable
as int,doneCount: null == doneCount ? _self.doneCount : doneCount // ignore: cast_nullable_to_non_nullable
as int,uploadedBytes: null == uploadedBytes ? _self.uploadedBytes : uploadedBytes // ignore: cast_nullable_to_non_nullable
as int,totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$UploadSummary {

/// `hashing` / `hashed` / `uploading`.
 int get activeCount;/// `mismatch` / `missingFile`.
 int get errorCount; int get uploadedBytes; int get totalBytes;/// Sự cố có file đang tải (hoặc lỗi) gần nhất – nút nổi mở màn Ghi nhận sự cố của nó.
 String? get latestIncidentId;/// Từng sự cố còn file chưa xong / lỗi, sự cố có file thêm gần nhất trước.
 List<IncidentUpload> get incidents;
/// Create a copy of UploadSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadSummaryCopyWith<UploadSummary> get copyWith => _$UploadSummaryCopyWithImpl<UploadSummary>(this as UploadSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UploadSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadSummary&&(identical(other.activeCount, _this.activeCount) || other.activeCount == _this.activeCount)&&(identical(other.errorCount, _this.errorCount) || other.errorCount == _this.errorCount)&&(identical(other.uploadedBytes, _this.uploadedBytes) || other.uploadedBytes == _this.uploadedBytes)&&(identical(other.totalBytes, _this.totalBytes) || other.totalBytes == _this.totalBytes)&&(identical(other.latestIncidentId, _this.latestIncidentId) || other.latestIncidentId == _this.latestIncidentId)&&const DeepCollectionEquality().equals(other.incidents, _this.incidents));
}


@override
int get hashCode {
  final _this = this as UploadSummary;
  return Object.hash(runtimeType,_this.activeCount,_this.errorCount,_this.uploadedBytes,_this.totalBytes,_this.latestIncidentId,const DeepCollectionEquality().hash(_this.incidents));
}

@override
String toString() {
  final _this = this as UploadSummary;
  return 'UploadSummary(activeCount: ${_this.activeCount}, errorCount: ${_this.errorCount}, uploadedBytes: ${_this.uploadedBytes}, totalBytes: ${_this.totalBytes}, latestIncidentId: ${_this.latestIncidentId}, incidents: ${_this.incidents})';
}


}

/// @nodoc
abstract mixin class $UploadSummaryCopyWith<$Res>  {
  factory $UploadSummaryCopyWith(UploadSummary value, $Res Function(UploadSummary) _then) = _$UploadSummaryCopyWithImpl;
@useResult
$Res call({
 int activeCount, int errorCount, int uploadedBytes, int totalBytes, String? latestIncidentId, List<IncidentUpload> incidents
});




}
/// @nodoc
class _$UploadSummaryCopyWithImpl<$Res>
    implements $UploadSummaryCopyWith<$Res> {
  _$UploadSummaryCopyWithImpl(this._self, this._then);

  final UploadSummary _self;
  final $Res Function(UploadSummary) _then;

/// Create a copy of UploadSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activeCount = null,Object? errorCount = null,Object? uploadedBytes = null,Object? totalBytes = null,Object? latestIncidentId = freezed,Object? incidents = null,}) {
  return _then(UploadSummary(
activeCount: null == activeCount ? _self.activeCount : activeCount // ignore: cast_nullable_to_non_nullable
as int,errorCount: null == errorCount ? _self.errorCount : errorCount // ignore: cast_nullable_to_non_nullable
as int,uploadedBytes: null == uploadedBytes ? _self.uploadedBytes : uploadedBytes // ignore: cast_nullable_to_non_nullable
as int,totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,latestIncidentId: freezed == latestIncidentId ? _self.latestIncidentId : latestIncidentId // ignore: cast_nullable_to_non_nullable
as String?,incidents: null == incidents ? _self.incidents : incidents // ignore: cast_nullable_to_non_nullable
as List<IncidentUpload>,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadSummary].
extension UploadSummaryPatterns on UploadSummary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadSummary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadSummary value)  $default,){
final _that = this;
switch (_that) {
case _UploadSummary():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadSummary value)?  $default,){
final _that = this;
switch (_that) {
case _UploadSummary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int activeCount,  int errorCount,  int uploadedBytes,  int totalBytes,  String? latestIncidentId,  List<IncidentUpload> incidents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadSummary() when $default != null:
return $default(_that.activeCount,_that.errorCount,_that.uploadedBytes,_that.totalBytes,_that.latestIncidentId,_that.incidents);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int activeCount,  int errorCount,  int uploadedBytes,  int totalBytes,  String? latestIncidentId,  List<IncidentUpload> incidents)  $default,) {final _that = this;
switch (_that) {
case _UploadSummary():
return $default(_that.activeCount,_that.errorCount,_that.uploadedBytes,_that.totalBytes,_that.latestIncidentId,_that.incidents);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int activeCount,  int errorCount,  int uploadedBytes,  int totalBytes,  String? latestIncidentId,  List<IncidentUpload> incidents)?  $default,) {final _that = this;
switch (_that) {
case _UploadSummary() when $default != null:
return $default(_that.activeCount,_that.errorCount,_that.uploadedBytes,_that.totalBytes,_that.latestIncidentId,_that.incidents);case _:
  return null;

}
}

}

/// @nodoc


class _UploadSummary extends UploadSummary {
  const _UploadSummary({this.activeCount = 0, this.errorCount = 0, this.uploadedBytes = 0, this.totalBytes = 0, this.latestIncidentId,  List<IncidentUpload> incidents = const <IncidentUpload>[]}): _incidents = incidents,super._();
  

/// `hashing` / `hashed` / `uploading`.
@override@JsonKey() final  int activeCount;
/// `mismatch` / `missingFile`.
@override@JsonKey() final  int errorCount;
@override@JsonKey() final  int uploadedBytes;
@override@JsonKey() final  int totalBytes;
/// Sự cố có file đang tải (hoặc lỗi) gần nhất – nút nổi mở màn Ghi nhận sự cố của nó.
@override final  String? latestIncidentId;
/// Từng sự cố còn file chưa xong / lỗi, sự cố có file thêm gần nhất trước.
 final  List<IncidentUpload> _incidents;
/// Từng sự cố còn file chưa xong / lỗi, sự cố có file thêm gần nhất trước.
@override@JsonKey() List<IncidentUpload> get incidents {
  if (_incidents is EqualUnmodifiableListView) return _incidents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_incidents);
}


/// Create a copy of UploadSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadSummaryCopyWith<_UploadSummary> get copyWith => __$UploadSummaryCopyWithImpl<_UploadSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadSummary&&(identical(other.activeCount, activeCount) || other.activeCount == activeCount)&&(identical(other.errorCount, errorCount) || other.errorCount == errorCount)&&(identical(other.uploadedBytes, uploadedBytes) || other.uploadedBytes == uploadedBytes)&&(identical(other.totalBytes, totalBytes) || other.totalBytes == totalBytes)&&(identical(other.latestIncidentId, latestIncidentId) || other.latestIncidentId == latestIncidentId)&&const DeepCollectionEquality().equals(other.incidents, _incidents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,activeCount,errorCount,uploadedBytes,totalBytes,latestIncidentId,const DeepCollectionEquality().hash(_incidents));
}

@override
String toString() {
    return 'UploadSummary(activeCount: $activeCount, errorCount: $errorCount, uploadedBytes: $uploadedBytes, totalBytes: $totalBytes, latestIncidentId: $latestIncidentId, incidents: $incidents)';
}


}

/// @nodoc
abstract mixin class _$UploadSummaryCopyWith<$Res> implements $UploadSummaryCopyWith<$Res> {
  factory _$UploadSummaryCopyWith(_UploadSummary value, $Res Function(_UploadSummary) _then) = __$UploadSummaryCopyWithImpl;
@override @useResult
$Res call({
 int activeCount, int errorCount, int uploadedBytes, int totalBytes, String? latestIncidentId, List<IncidentUpload> incidents
});




}
/// @nodoc
class __$UploadSummaryCopyWithImpl<$Res>
    implements _$UploadSummaryCopyWith<$Res> {
  __$UploadSummaryCopyWithImpl(this._self, this._then);

  final _UploadSummary _self;
  final $Res Function(_UploadSummary) _then;

/// Create a copy of UploadSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activeCount = null,Object? errorCount = null,Object? uploadedBytes = null,Object? totalBytes = null,Object? latestIncidentId = freezed,Object? incidents = null,}) {
  return _then(_UploadSummary(
activeCount: null == activeCount ? _self.activeCount : activeCount // ignore: cast_nullable_to_non_nullable
as int,errorCount: null == errorCount ? _self.errorCount : errorCount // ignore: cast_nullable_to_non_nullable
as int,uploadedBytes: null == uploadedBytes ? _self.uploadedBytes : uploadedBytes // ignore: cast_nullable_to_non_nullable
as int,totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,latestIncidentId: freezed == latestIncidentId ? _self.latestIncidentId : latestIncidentId // ignore: cast_nullable_to_non_nullable
as String?,incidents: null == incidents ? _self._incidents : incidents // ignore: cast_nullable_to_non_nullable
as List<IncidentUpload>,
  ));
}


}

// dart format on
