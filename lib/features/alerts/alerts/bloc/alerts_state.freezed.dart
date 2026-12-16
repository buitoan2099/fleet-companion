// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alerts_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlertsState {

/// Mới nhất trước.
 List<Alert> get alerts;/// Mới nhất trước, đã bỏ nháp rỗng.
 List<IncidentOverview> get incidents;/// Chưa đọc xong cảnh báo lần đầu → skeleton.
 bool get loading; AlertsTab get tab; Failure? get failure;
/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertsStateCopyWith<AlertsState> get copyWith => _$AlertsStateCopyWithImpl<AlertsState>(this as AlertsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AlertsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertsState&&const DeepCollectionEquality().equals(other.alerts, _this.alerts)&&const DeepCollectionEquality().equals(other.incidents, _this.incidents)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.tab, _this.tab) || other.tab == _this.tab)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as AlertsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.alerts),const DeepCollectionEquality().hash(_this.incidents),_this.loading,_this.tab,_this.failure);
}

@override
String toString() {
  final _this = this as AlertsState;
  return 'AlertsState(alerts: ${_this.alerts}, incidents: ${_this.incidents}, loading: ${_this.loading}, tab: ${_this.tab}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $AlertsStateCopyWith<$Res>  {
  factory $AlertsStateCopyWith(AlertsState value, $Res Function(AlertsState) _then) = _$AlertsStateCopyWithImpl;
@useResult
$Res call({
 List<Alert> alerts, List<IncidentOverview> incidents, bool loading, AlertsTab tab, Failure? failure
});




}
/// @nodoc
class _$AlertsStateCopyWithImpl<$Res>
    implements $AlertsStateCopyWith<$Res> {
  _$AlertsStateCopyWithImpl(this._self, this._then);

  final AlertsState _self;
  final $Res Function(AlertsState) _then;

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alerts = null,Object? incidents = null,Object? loading = null,Object? tab = null,Object? failure = freezed,}) {
  return _then(AlertsState(
alerts: null == alerts ? _self.alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<Alert>,incidents: null == incidents ? _self.incidents : incidents // ignore: cast_nullable_to_non_nullable
as List<IncidentOverview>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AlertsTab,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [AlertsState].
extension AlertsStatePatterns on AlertsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertsState value)  $default,){
final _that = this;
switch (_that) {
case _AlertsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertsState value)?  $default,){
final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Alert> alerts,  List<IncidentOverview> incidents,  bool loading,  AlertsTab tab,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
return $default(_that.alerts,_that.incidents,_that.loading,_that.tab,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Alert> alerts,  List<IncidentOverview> incidents,  bool loading,  AlertsTab tab,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _AlertsState():
return $default(_that.alerts,_that.incidents,_that.loading,_that.tab,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Alert> alerts,  List<IncidentOverview> incidents,  bool loading,  AlertsTab tab,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
return $default(_that.alerts,_that.incidents,_that.loading,_that.tab,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _AlertsState extends AlertsState {
  const _AlertsState({ List<Alert> alerts = const [],  List<IncidentOverview> incidents = const [], this.loading = true, this.tab = AlertsTab.all, this.failure}): _alerts = alerts,_incidents = incidents,super._();
  

/// Mới nhất trước.
 final  List<Alert> _alerts;
/// Mới nhất trước.
@override@JsonKey() List<Alert> get alerts {
  if (_alerts is EqualUnmodifiableListView) return _alerts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alerts);
}

/// Mới nhất trước, đã bỏ nháp rỗng.
 final  List<IncidentOverview> _incidents;
/// Mới nhất trước, đã bỏ nháp rỗng.
@override@JsonKey() List<IncidentOverview> get incidents {
  if (_incidents is EqualUnmodifiableListView) return _incidents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_incidents);
}

/// Chưa đọc xong cảnh báo lần đầu → skeleton.
@override@JsonKey() final  bool loading;
@override@JsonKey() final  AlertsTab tab;
@override final  Failure? failure;

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertsStateCopyWith<_AlertsState> get copyWith => __$AlertsStateCopyWithImpl<_AlertsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertsState&&const DeepCollectionEquality().equals(other.alerts, _alerts)&&const DeepCollectionEquality().equals(other.incidents, _incidents)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_alerts),const DeepCollectionEquality().hash(_incidents),loading,tab,failure);
}

@override
String toString() {
    return 'AlertsState(alerts: $alerts, incidents: $incidents, loading: $loading, tab: $tab, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$AlertsStateCopyWith<$Res> implements $AlertsStateCopyWith<$Res> {
  factory _$AlertsStateCopyWith(_AlertsState value, $Res Function(_AlertsState) _then) = __$AlertsStateCopyWithImpl;
@override @useResult
$Res call({
 List<Alert> alerts, List<IncidentOverview> incidents, bool loading, AlertsTab tab, Failure? failure
});




}
/// @nodoc
class __$AlertsStateCopyWithImpl<$Res>
    implements _$AlertsStateCopyWith<$Res> {
  __$AlertsStateCopyWithImpl(this._self, this._then);

  final _AlertsState _self;
  final $Res Function(_AlertsState) _then;

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alerts = null,Object? incidents = null,Object? loading = null,Object? tab = null,Object? failure = freezed,}) {
  return _then(_AlertsState(
alerts: null == alerts ? _self._alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<Alert>,incidents: null == incidents ? _self._incidents : incidents // ignore: cast_nullable_to_non_nullable
as List<IncidentOverview>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AlertsTab,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
