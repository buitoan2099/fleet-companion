// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert_badge_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlertBadgeState {

 int get unread;/// Cảnh báo vừa tạo gần nhất – đổi → hiện toast.
 Alert? get latest;
/// Create a copy of AlertBadgeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertBadgeStateCopyWith<AlertBadgeState> get copyWith => _$AlertBadgeStateCopyWithImpl<AlertBadgeState>(this as AlertBadgeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AlertBadgeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertBadgeState&&(identical(other.unread, _this.unread) || other.unread == _this.unread)&&(identical(other.latest, _this.latest) || other.latest == _this.latest));
}


@override
int get hashCode {
  final _this = this as AlertBadgeState;
  return Object.hash(runtimeType,_this.unread,_this.latest);
}

@override
String toString() {
  final _this = this as AlertBadgeState;
  return 'AlertBadgeState(unread: ${_this.unread}, latest: ${_this.latest})';
}


}

/// @nodoc
abstract mixin class $AlertBadgeStateCopyWith<$Res>  {
  factory $AlertBadgeStateCopyWith(AlertBadgeState value, $Res Function(AlertBadgeState) _then) = _$AlertBadgeStateCopyWithImpl;
@useResult
$Res call({
 int unread, Alert? latest
});


$AlertCopyWith<$Res>? get latest;

}
/// @nodoc
class _$AlertBadgeStateCopyWithImpl<$Res>
    implements $AlertBadgeStateCopyWith<$Res> {
  _$AlertBadgeStateCopyWithImpl(this._self, this._then);

  final AlertBadgeState _self;
  final $Res Function(AlertBadgeState) _then;

/// Create a copy of AlertBadgeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unread = null,Object? latest = freezed,}) {
  return _then(AlertBadgeState(
unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as int,latest: freezed == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as Alert?,
  ));
}
/// Create a copy of AlertBadgeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertCopyWith<$Res>? get latest {
    if (_self.latest == null) {
    return null;
  }

  return $AlertCopyWith<$Res>(_self.latest!, (value) {
    return _then(_self.copyWith(latest: value));
  });
}
}


/// Adds pattern-matching-related methods to [AlertBadgeState].
extension AlertBadgeStatePatterns on AlertBadgeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertBadgeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertBadgeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertBadgeState value)  $default,){
final _that = this;
switch (_that) {
case _AlertBadgeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertBadgeState value)?  $default,){
final _that = this;
switch (_that) {
case _AlertBadgeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int unread,  Alert? latest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertBadgeState() when $default != null:
return $default(_that.unread,_that.latest);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int unread,  Alert? latest)  $default,) {final _that = this;
switch (_that) {
case _AlertBadgeState():
return $default(_that.unread,_that.latest);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int unread,  Alert? latest)?  $default,) {final _that = this;
switch (_that) {
case _AlertBadgeState() when $default != null:
return $default(_that.unread,_that.latest);case _:
  return null;

}
}

}

/// @nodoc


class _AlertBadgeState implements AlertBadgeState {
  const _AlertBadgeState({this.unread = 0, this.latest});
  

@override@JsonKey() final  int unread;
/// Cảnh báo vừa tạo gần nhất – đổi → hiện toast.
@override final  Alert? latest;

/// Create a copy of AlertBadgeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertBadgeStateCopyWith<_AlertBadgeState> get copyWith => __$AlertBadgeStateCopyWithImpl<_AlertBadgeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertBadgeState&&(identical(other.unread, unread) || other.unread == unread)&&(identical(other.latest, latest) || other.latest == latest));
}


@override
int get hashCode {
    return Object.hash(runtimeType,unread,latest);
}

@override
String toString() {
    return 'AlertBadgeState(unread: $unread, latest: $latest)';
}


}

/// @nodoc
abstract mixin class _$AlertBadgeStateCopyWith<$Res> implements $AlertBadgeStateCopyWith<$Res> {
  factory _$AlertBadgeStateCopyWith(_AlertBadgeState value, $Res Function(_AlertBadgeState) _then) = __$AlertBadgeStateCopyWithImpl;
@override @useResult
$Res call({
 int unread, Alert? latest
});


@override $AlertCopyWith<$Res>? get latest;

}
/// @nodoc
class __$AlertBadgeStateCopyWithImpl<$Res>
    implements _$AlertBadgeStateCopyWith<$Res> {
  __$AlertBadgeStateCopyWithImpl(this._self, this._then);

  final _AlertBadgeState _self;
  final $Res Function(_AlertBadgeState) _then;

/// Create a copy of AlertBadgeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unread = null,Object? latest = freezed,}) {
  return _then(_AlertBadgeState(
unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as int,latest: freezed == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as Alert?,
  ));
}

/// Create a copy of AlertBadgeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertCopyWith<$Res>? get latest {
    if (_self.latest == null) {
    return null;
  }

  return $AlertCopyWith<$Res>(_self.latest!, (value) {
    return _then(_self.copyWith(latest: value));
  });
}
}

// dart format on
