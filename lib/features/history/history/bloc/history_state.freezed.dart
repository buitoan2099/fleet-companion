// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HistoryState {

 List<TripSummary> get trips;/// Chưa đọc xong lần đầu → skeleton.
 bool get loading;/// DB còn chuyến cũ hơn chuyến cuối danh sách.
 bool get hasMore;/// Đang đọc trang tiếp theo → spinner cuối danh sách.
 bool get loadingMore; WeekStats? get week; bool get syncing;/// Lần đọc gần nhất lỗi (DB). Giữ danh sách cũ nếu đã có.
 Failure? get failure;
/// Create a copy of HistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryStateCopyWith<HistoryState> get copyWith => _$HistoryStateCopyWithImpl<HistoryState>(this as HistoryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HistoryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryState&&const DeepCollectionEquality().equals(other.trips, _this.trips)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.week, _this.week) || other.week == _this.week)&&(identical(other.syncing, _this.syncing) || other.syncing == _this.syncing)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as HistoryState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.trips),_this.loading,_this.hasMore,_this.loadingMore,_this.week,_this.syncing,_this.failure);
}

@override
String toString() {
  final _this = this as HistoryState;
  return 'HistoryState(trips: ${_this.trips}, loading: ${_this.loading}, hasMore: ${_this.hasMore}, loadingMore: ${_this.loadingMore}, week: ${_this.week}, syncing: ${_this.syncing}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $HistoryStateCopyWith<$Res>  {
  factory $HistoryStateCopyWith(HistoryState value, $Res Function(HistoryState) _then) = _$HistoryStateCopyWithImpl;
@useResult
$Res call({
 List<TripSummary> trips, bool loading, bool hasMore, bool loadingMore, WeekStats? week, bool syncing, Failure? failure
});


$WeekStatsCopyWith<$Res>? get week;

}
/// @nodoc
class _$HistoryStateCopyWithImpl<$Res>
    implements $HistoryStateCopyWith<$Res> {
  _$HistoryStateCopyWithImpl(this._self, this._then);

  final HistoryState _self;
  final $Res Function(HistoryState) _then;

/// Create a copy of HistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trips = null,Object? loading = null,Object? hasMore = null,Object? loadingMore = null,Object? week = freezed,Object? syncing = null,Object? failure = freezed,}) {
  return _then(HistoryState(
trips: null == trips ? _self.trips : trips // ignore: cast_nullable_to_non_nullable
as List<TripSummary>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,week: freezed == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as WeekStats?,syncing: null == syncing ? _self.syncing : syncing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of HistoryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeekStatsCopyWith<$Res>? get week {
    if (_self.week == null) {
    return null;
  }

  return $WeekStatsCopyWith<$Res>(_self.week!, (value) {
    return _then(_self.copyWith(week: value));
  });
}
}


/// Adds pattern-matching-related methods to [HistoryState].
extension HistoryStatePatterns on HistoryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryState value)  $default,){
final _that = this;
switch (_that) {
case _HistoryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryState value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TripSummary> trips,  bool loading,  bool hasMore,  bool loadingMore,  WeekStats? week,  bool syncing,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryState() when $default != null:
return $default(_that.trips,_that.loading,_that.hasMore,_that.loadingMore,_that.week,_that.syncing,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TripSummary> trips,  bool loading,  bool hasMore,  bool loadingMore,  WeekStats? week,  bool syncing,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _HistoryState():
return $default(_that.trips,_that.loading,_that.hasMore,_that.loadingMore,_that.week,_that.syncing,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TripSummary> trips,  bool loading,  bool hasMore,  bool loadingMore,  WeekStats? week,  bool syncing,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _HistoryState() when $default != null:
return $default(_that.trips,_that.loading,_that.hasMore,_that.loadingMore,_that.week,_that.syncing,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _HistoryState implements HistoryState {
  const _HistoryState({ List<TripSummary> trips = const <TripSummary>[], this.loading = true, this.hasMore = false, this.loadingMore = false, this.week, this.syncing = false, this.failure}): _trips = trips;
  

 final  List<TripSummary> _trips;
@override@JsonKey() List<TripSummary> get trips {
  if (_trips is EqualUnmodifiableListView) return _trips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trips);
}

/// Chưa đọc xong lần đầu → skeleton.
@override@JsonKey() final  bool loading;
/// DB còn chuyến cũ hơn chuyến cuối danh sách.
@override@JsonKey() final  bool hasMore;
/// Đang đọc trang tiếp theo → spinner cuối danh sách.
@override@JsonKey() final  bool loadingMore;
@override final  WeekStats? week;
@override@JsonKey() final  bool syncing;
/// Lần đọc gần nhất lỗi (DB). Giữ danh sách cũ nếu đã có.
@override final  Failure? failure;

/// Create a copy of HistoryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryStateCopyWith<_HistoryState> get copyWith => __$HistoryStateCopyWithImpl<_HistoryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryState&&const DeepCollectionEquality().equals(other.trips, _trips)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.week, week) || other.week == week)&&(identical(other.syncing, syncing) || other.syncing == syncing)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_trips),loading,hasMore,loadingMore,week,syncing,failure);
}

@override
String toString() {
    return 'HistoryState(trips: $trips, loading: $loading, hasMore: $hasMore, loadingMore: $loadingMore, week: $week, syncing: $syncing, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$HistoryStateCopyWith<$Res> implements $HistoryStateCopyWith<$Res> {
  factory _$HistoryStateCopyWith(_HistoryState value, $Res Function(_HistoryState) _then) = __$HistoryStateCopyWithImpl;
@override @useResult
$Res call({
 List<TripSummary> trips, bool loading, bool hasMore, bool loadingMore, WeekStats? week, bool syncing, Failure? failure
});


@override $WeekStatsCopyWith<$Res>? get week;

}
/// @nodoc
class __$HistoryStateCopyWithImpl<$Res>
    implements _$HistoryStateCopyWith<$Res> {
  __$HistoryStateCopyWithImpl(this._self, this._then);

  final _HistoryState _self;
  final $Res Function(_HistoryState) _then;

/// Create a copy of HistoryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trips = null,Object? loading = null,Object? hasMore = null,Object? loadingMore = null,Object? week = freezed,Object? syncing = null,Object? failure = freezed,}) {
  return _then(_HistoryState(
trips: null == trips ? _self._trips : trips // ignore: cast_nullable_to_non_nullable
as List<TripSummary>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,week: freezed == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as WeekStats?,syncing: null == syncing ? _self.syncing : syncing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of HistoryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeekStatsCopyWith<$Res>? get week {
    if (_self.week == null) {
    return null;
  }

  return $WeekStatsCopyWith<$Res>(_self.week!, (value) {
    return _then(_self.copyWith(week: value));
  });
}
}

// dart format on
