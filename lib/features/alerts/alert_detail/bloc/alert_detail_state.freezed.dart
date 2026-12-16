// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlertDetailState {

/// Đã đọc DB lần đầu (phân biệt "đang tải" với "không tồn tại").
 bool get loaded; Alert? get alert; bool get trackLoading;/// Điểm trong ±2 phút quanh thời điểm cảnh báo.
 List<TrackPoint> get track;/// Điểm gần thời điểm cảnh báo nhất (trong [track]).
 TrackPoint? get at; Failure? get trackFailure;/// Chuyến đã kết thúc, mở được màn Chi tiết chuyến.
 bool get tripAvailable;/// File bằng chứng của sự cố gắn với cảnh báo.
 List<Evidence> get evidence;
/// Create a copy of AlertDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertDetailStateCopyWith<AlertDetailState> get copyWith => _$AlertDetailStateCopyWithImpl<AlertDetailState>(this as AlertDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AlertDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertDetailState&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&(identical(other.alert, _this.alert) || other.alert == _this.alert)&&(identical(other.trackLoading, _this.trackLoading) || other.trackLoading == _this.trackLoading)&&const DeepCollectionEquality().equals(other.track, _this.track)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.trackFailure, _this.trackFailure) || other.trackFailure == _this.trackFailure)&&(identical(other.tripAvailable, _this.tripAvailable) || other.tripAvailable == _this.tripAvailable)&&const DeepCollectionEquality().equals(other.evidence, _this.evidence));
}


@override
int get hashCode {
  final _this = this as AlertDetailState;
  return Object.hash(runtimeType,_this.loaded,_this.alert,_this.trackLoading,const DeepCollectionEquality().hash(_this.track),_this.at,_this.trackFailure,_this.tripAvailable,const DeepCollectionEquality().hash(_this.evidence));
}

@override
String toString() {
  final _this = this as AlertDetailState;
  return 'AlertDetailState(loaded: ${_this.loaded}, alert: ${_this.alert}, trackLoading: ${_this.trackLoading}, track: ${_this.track}, at: ${_this.at}, trackFailure: ${_this.trackFailure}, tripAvailable: ${_this.tripAvailable}, evidence: ${_this.evidence})';
}


}

/// @nodoc
abstract mixin class $AlertDetailStateCopyWith<$Res>  {
  factory $AlertDetailStateCopyWith(AlertDetailState value, $Res Function(AlertDetailState) _then) = _$AlertDetailStateCopyWithImpl;
@useResult
$Res call({
 bool loaded, Alert? alert, bool trackLoading, List<TrackPoint> track, TrackPoint? at, Failure? trackFailure, bool tripAvailable, List<Evidence> evidence
});


$AlertCopyWith<$Res>? get alert;$TrackPointCopyWith<$Res>? get at;

}
/// @nodoc
class _$AlertDetailStateCopyWithImpl<$Res>
    implements $AlertDetailStateCopyWith<$Res> {
  _$AlertDetailStateCopyWithImpl(this._self, this._then);

  final AlertDetailState _self;
  final $Res Function(AlertDetailState) _then;

/// Create a copy of AlertDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loaded = null,Object? alert = freezed,Object? trackLoading = null,Object? track = null,Object? at = freezed,Object? trackFailure = freezed,Object? tripAvailable = null,Object? evidence = null,}) {
  return _then(AlertDetailState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as Alert?,trackLoading: null == trackLoading ? _self.trackLoading : trackLoading // ignore: cast_nullable_to_non_nullable
as bool,track: null == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as List<TrackPoint>,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as TrackPoint?,trackFailure: freezed == trackFailure ? _self.trackFailure : trackFailure // ignore: cast_nullable_to_non_nullable
as Failure?,tripAvailable: null == tripAvailable ? _self.tripAvailable : tripAvailable // ignore: cast_nullable_to_non_nullable
as bool,evidence: null == evidence ? _self.evidence : evidence // ignore: cast_nullable_to_non_nullable
as List<Evidence>,
  ));
}
/// Create a copy of AlertDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertCopyWith<$Res>? get alert {
    if (_self.alert == null) {
    return null;
  }

  return $AlertCopyWith<$Res>(_self.alert!, (value) {
    return _then(_self.copyWith(alert: value));
  });
}/// Create a copy of AlertDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrackPointCopyWith<$Res>? get at {
    if (_self.at == null) {
    return null;
  }

  return $TrackPointCopyWith<$Res>(_self.at!, (value) {
    return _then(_self.copyWith(at: value));
  });
}
}


/// Adds pattern-matching-related methods to [AlertDetailState].
extension AlertDetailStatePatterns on AlertDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertDetailState value)  $default,){
final _that = this;
switch (_that) {
case _AlertDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _AlertDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loaded,  Alert? alert,  bool trackLoading,  List<TrackPoint> track,  TrackPoint? at,  Failure? trackFailure,  bool tripAvailable,  List<Evidence> evidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertDetailState() when $default != null:
return $default(_that.loaded,_that.alert,_that.trackLoading,_that.track,_that.at,_that.trackFailure,_that.tripAvailable,_that.evidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loaded,  Alert? alert,  bool trackLoading,  List<TrackPoint> track,  TrackPoint? at,  Failure? trackFailure,  bool tripAvailable,  List<Evidence> evidence)  $default,) {final _that = this;
switch (_that) {
case _AlertDetailState():
return $default(_that.loaded,_that.alert,_that.trackLoading,_that.track,_that.at,_that.trackFailure,_that.tripAvailable,_that.evidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loaded,  Alert? alert,  bool trackLoading,  List<TrackPoint> track,  TrackPoint? at,  Failure? trackFailure,  bool tripAvailable,  List<Evidence> evidence)?  $default,) {final _that = this;
switch (_that) {
case _AlertDetailState() when $default != null:
return $default(_that.loaded,_that.alert,_that.trackLoading,_that.track,_that.at,_that.trackFailure,_that.tripAvailable,_that.evidence);case _:
  return null;

}
}

}

/// @nodoc


class _AlertDetailState extends AlertDetailState {
  const _AlertDetailState({this.loaded = false, this.alert, this.trackLoading = true,  List<TrackPoint> track = const [], this.at, this.trackFailure, this.tripAvailable = false,  List<Evidence> evidence = const []}): _track = track,_evidence = evidence,super._();
  

/// Đã đọc DB lần đầu (phân biệt "đang tải" với "không tồn tại").
@override@JsonKey() final  bool loaded;
@override final  Alert? alert;
@override@JsonKey() final  bool trackLoading;
/// Điểm trong ±2 phút quanh thời điểm cảnh báo.
 final  List<TrackPoint> _track;
/// Điểm trong ±2 phút quanh thời điểm cảnh báo.
@override@JsonKey() List<TrackPoint> get track {
  if (_track is EqualUnmodifiableListView) return _track;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_track);
}

/// Điểm gần thời điểm cảnh báo nhất (trong [track]).
@override final  TrackPoint? at;
@override final  Failure? trackFailure;
/// Chuyến đã kết thúc, mở được màn Chi tiết chuyến.
@override@JsonKey() final  bool tripAvailable;
/// File bằng chứng của sự cố gắn với cảnh báo.
 final  List<Evidence> _evidence;
/// File bằng chứng của sự cố gắn với cảnh báo.
@override@JsonKey() List<Evidence> get evidence {
  if (_evidence is EqualUnmodifiableListView) return _evidence;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_evidence);
}


/// Create a copy of AlertDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertDetailStateCopyWith<_AlertDetailState> get copyWith => __$AlertDetailStateCopyWithImpl<_AlertDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertDetailState&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.alert, alert) || other.alert == alert)&&(identical(other.trackLoading, trackLoading) || other.trackLoading == trackLoading)&&const DeepCollectionEquality().equals(other.track, _track)&&(identical(other.at, at) || other.at == at)&&(identical(other.trackFailure, trackFailure) || other.trackFailure == trackFailure)&&(identical(other.tripAvailable, tripAvailable) || other.tripAvailable == tripAvailable)&&const DeepCollectionEquality().equals(other.evidence, _evidence));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loaded,alert,trackLoading,const DeepCollectionEquality().hash(_track),at,trackFailure,tripAvailable,const DeepCollectionEquality().hash(_evidence));
}

@override
String toString() {
    return 'AlertDetailState(loaded: $loaded, alert: $alert, trackLoading: $trackLoading, track: $track, at: $at, trackFailure: $trackFailure, tripAvailable: $tripAvailable, evidence: $evidence)';
}


}

/// @nodoc
abstract mixin class _$AlertDetailStateCopyWith<$Res> implements $AlertDetailStateCopyWith<$Res> {
  factory _$AlertDetailStateCopyWith(_AlertDetailState value, $Res Function(_AlertDetailState) _then) = __$AlertDetailStateCopyWithImpl;
@override @useResult
$Res call({
 bool loaded, Alert? alert, bool trackLoading, List<TrackPoint> track, TrackPoint? at, Failure? trackFailure, bool tripAvailable, List<Evidence> evidence
});


@override $AlertCopyWith<$Res>? get alert;@override $TrackPointCopyWith<$Res>? get at;

}
/// @nodoc
class __$AlertDetailStateCopyWithImpl<$Res>
    implements _$AlertDetailStateCopyWith<$Res> {
  __$AlertDetailStateCopyWithImpl(this._self, this._then);

  final _AlertDetailState _self;
  final $Res Function(_AlertDetailState) _then;

/// Create a copy of AlertDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loaded = null,Object? alert = freezed,Object? trackLoading = null,Object? track = null,Object? at = freezed,Object? trackFailure = freezed,Object? tripAvailable = null,Object? evidence = null,}) {
  return _then(_AlertDetailState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as Alert?,trackLoading: null == trackLoading ? _self.trackLoading : trackLoading // ignore: cast_nullable_to_non_nullable
as bool,track: null == track ? _self._track : track // ignore: cast_nullable_to_non_nullable
as List<TrackPoint>,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as TrackPoint?,trackFailure: freezed == trackFailure ? _self.trackFailure : trackFailure // ignore: cast_nullable_to_non_nullable
as Failure?,tripAvailable: null == tripAvailable ? _self.tripAvailable : tripAvailable // ignore: cast_nullable_to_non_nullable
as bool,evidence: null == evidence ? _self._evidence : evidence // ignore: cast_nullable_to_non_nullable
as List<Evidence>,
  ));
}

/// Create a copy of AlertDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertCopyWith<$Res>? get alert {
    if (_self.alert == null) {
    return null;
  }

  return $AlertCopyWith<$Res>(_self.alert!, (value) {
    return _then(_self.copyWith(alert: value));
  });
}/// Create a copy of AlertDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrackPointCopyWith<$Res>? get at {
    if (_self.at == null) {
    return null;
  }

  return $TrackPointCopyWith<$Res>(_self.at!, (value) {
    return _then(_self.copyWith(at: value));
  });
}
}

// dart format on
