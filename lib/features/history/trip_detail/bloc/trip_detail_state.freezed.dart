// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TripDetailState {

 String? get tripId; TripSummary? get trip;/// Đã đọc DB ít nhất một lần → `trip == null` nghĩa là không có chuyến.
 bool get tripLoaded;/// Lộ trình đã rút gọn; `null` khi đang tải / lỗi.
 TrackProfile? get profile; bool get trackLoading; Failure? get trackFailure;
/// Create a copy of TripDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripDetailStateCopyWith<TripDetailState> get copyWith => _$TripDetailStateCopyWithImpl<TripDetailState>(this as TripDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TripDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripDetailState&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.trip, _this.trip) || other.trip == _this.trip)&&(identical(other.tripLoaded, _this.tripLoaded) || other.tripLoaded == _this.tripLoaded)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.trackLoading, _this.trackLoading) || other.trackLoading == _this.trackLoading)&&(identical(other.trackFailure, _this.trackFailure) || other.trackFailure == _this.trackFailure));
}


@override
int get hashCode {
  final _this = this as TripDetailState;
  return Object.hash(runtimeType,_this.tripId,_this.trip,_this.tripLoaded,_this.profile,_this.trackLoading,_this.trackFailure);
}

@override
String toString() {
  final _this = this as TripDetailState;
  return 'TripDetailState(tripId: ${_this.tripId}, trip: ${_this.trip}, tripLoaded: ${_this.tripLoaded}, profile: ${_this.profile}, trackLoading: ${_this.trackLoading}, trackFailure: ${_this.trackFailure})';
}


}

/// @nodoc
abstract mixin class $TripDetailStateCopyWith<$Res>  {
  factory $TripDetailStateCopyWith(TripDetailState value, $Res Function(TripDetailState) _then) = _$TripDetailStateCopyWithImpl;
@useResult
$Res call({
 String? tripId, TripSummary? trip, bool tripLoaded, TrackProfile? profile, bool trackLoading, Failure? trackFailure
});


$TripSummaryCopyWith<$Res>? get trip;$TrackProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class _$TripDetailStateCopyWithImpl<$Res>
    implements $TripDetailStateCopyWith<$Res> {
  _$TripDetailStateCopyWithImpl(this._self, this._then);

  final TripDetailState _self;
  final $Res Function(TripDetailState) _then;

/// Create a copy of TripDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tripId = freezed,Object? trip = freezed,Object? tripLoaded = null,Object? profile = freezed,Object? trackLoading = null,Object? trackFailure = freezed,}) {
  return _then(TripDetailState(
tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,trip: freezed == trip ? _self.trip : trip // ignore: cast_nullable_to_non_nullable
as TripSummary?,tripLoaded: null == tripLoaded ? _self.tripLoaded : tripLoaded // ignore: cast_nullable_to_non_nullable
as bool,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as TrackProfile?,trackLoading: null == trackLoading ? _self.trackLoading : trackLoading // ignore: cast_nullable_to_non_nullable
as bool,trackFailure: freezed == trackFailure ? _self.trackFailure : trackFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of TripDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripSummaryCopyWith<$Res>? get trip {
    if (_self.trip == null) {
    return null;
  }

  return $TripSummaryCopyWith<$Res>(_self.trip!, (value) {
    return _then(_self.copyWith(trip: value));
  });
}/// Create a copy of TripDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrackProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $TrackProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripDetailState].
extension TripDetailStatePatterns on TripDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripDetailState value)  $default,){
final _that = this;
switch (_that) {
case _TripDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _TripDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? tripId,  TripSummary? trip,  bool tripLoaded,  TrackProfile? profile,  bool trackLoading,  Failure? trackFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripDetailState() when $default != null:
return $default(_that.tripId,_that.trip,_that.tripLoaded,_that.profile,_that.trackLoading,_that.trackFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? tripId,  TripSummary? trip,  bool tripLoaded,  TrackProfile? profile,  bool trackLoading,  Failure? trackFailure)  $default,) {final _that = this;
switch (_that) {
case _TripDetailState():
return $default(_that.tripId,_that.trip,_that.tripLoaded,_that.profile,_that.trackLoading,_that.trackFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? tripId,  TripSummary? trip,  bool tripLoaded,  TrackProfile? profile,  bool trackLoading,  Failure? trackFailure)?  $default,) {final _that = this;
switch (_that) {
case _TripDetailState() when $default != null:
return $default(_that.tripId,_that.trip,_that.tripLoaded,_that.profile,_that.trackLoading,_that.trackFailure);case _:
  return null;

}
}

}

/// @nodoc


class _TripDetailState implements TripDetailState {
  const _TripDetailState({this.tripId, this.trip, this.tripLoaded = false, this.profile, this.trackLoading = true, this.trackFailure});
  

@override final  String? tripId;
@override final  TripSummary? trip;
/// Đã đọc DB ít nhất một lần → `trip == null` nghĩa là không có chuyến.
@override@JsonKey() final  bool tripLoaded;
/// Lộ trình đã rút gọn; `null` khi đang tải / lỗi.
@override final  TrackProfile? profile;
@override@JsonKey() final  bool trackLoading;
@override final  Failure? trackFailure;

/// Create a copy of TripDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripDetailStateCopyWith<_TripDetailState> get copyWith => __$TripDetailStateCopyWithImpl<_TripDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripDetailState&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.trip, trip) || other.trip == trip)&&(identical(other.tripLoaded, tripLoaded) || other.tripLoaded == tripLoaded)&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.trackLoading, trackLoading) || other.trackLoading == trackLoading)&&(identical(other.trackFailure, trackFailure) || other.trackFailure == trackFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tripId,trip,tripLoaded,profile,trackLoading,trackFailure);
}

@override
String toString() {
    return 'TripDetailState(tripId: $tripId, trip: $trip, tripLoaded: $tripLoaded, profile: $profile, trackLoading: $trackLoading, trackFailure: $trackFailure)';
}


}

/// @nodoc
abstract mixin class _$TripDetailStateCopyWith<$Res> implements $TripDetailStateCopyWith<$Res> {
  factory _$TripDetailStateCopyWith(_TripDetailState value, $Res Function(_TripDetailState) _then) = __$TripDetailStateCopyWithImpl;
@override @useResult
$Res call({
 String? tripId, TripSummary? trip, bool tripLoaded, TrackProfile? profile, bool trackLoading, Failure? trackFailure
});


@override $TripSummaryCopyWith<$Res>? get trip;@override $TrackProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class __$TripDetailStateCopyWithImpl<$Res>
    implements _$TripDetailStateCopyWith<$Res> {
  __$TripDetailStateCopyWithImpl(this._self, this._then);

  final _TripDetailState _self;
  final $Res Function(_TripDetailState) _then;

/// Create a copy of TripDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tripId = freezed,Object? trip = freezed,Object? tripLoaded = null,Object? profile = freezed,Object? trackLoading = null,Object? trackFailure = freezed,}) {
  return _then(_TripDetailState(
tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,trip: freezed == trip ? _self.trip : trip // ignore: cast_nullable_to_non_nullable
as TripSummary?,tripLoaded: null == tripLoaded ? _self.tripLoaded : tripLoaded // ignore: cast_nullable_to_non_nullable
as bool,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as TrackProfile?,trackLoading: null == trackLoading ? _self.trackLoading : trackLoading // ignore: cast_nullable_to_non_nullable
as bool,trackFailure: freezed == trackFailure ? _self.trackFailure : trackFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of TripDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripSummaryCopyWith<$Res>? get trip {
    if (_self.trip == null) {
    return null;
  }

  return $TripSummaryCopyWith<$Res>(_self.trip!, (value) {
    return _then(_self.copyWith(trip: value));
  });
}/// Create a copy of TripDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrackProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $TrackProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

// dart format on
