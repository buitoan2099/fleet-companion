// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_owner.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingOwner {

 String get ownerId;/// Chuyến còn thông tin / điểm chưa lên server.
 int get trips;/// Sự cố đã gửi mà server chưa có đủ (thông tin hoặc file).
 int get incidents;
/// Create a copy of PendingOwner
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingOwnerCopyWith<PendingOwner> get copyWith => _$PendingOwnerCopyWithImpl<PendingOwner>(this as PendingOwner, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingOwner;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingOwner&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.trips, _this.trips) || other.trips == _this.trips)&&(identical(other.incidents, _this.incidents) || other.incidents == _this.incidents));
}


@override
int get hashCode {
  final _this = this as PendingOwner;
  return Object.hash(runtimeType,_this.ownerId,_this.trips,_this.incidents);
}

@override
String toString() {
  final _this = this as PendingOwner;
  return 'PendingOwner(ownerId: ${_this.ownerId}, trips: ${_this.trips}, incidents: ${_this.incidents})';
}


}

/// @nodoc
abstract mixin class $PendingOwnerCopyWith<$Res>  {
  factory $PendingOwnerCopyWith(PendingOwner value, $Res Function(PendingOwner) _then) = _$PendingOwnerCopyWithImpl;
@useResult
$Res call({
 String ownerId, int trips, int incidents
});




}
/// @nodoc
class _$PendingOwnerCopyWithImpl<$Res>
    implements $PendingOwnerCopyWith<$Res> {
  _$PendingOwnerCopyWithImpl(this._self, this._then);

  final PendingOwner _self;
  final $Res Function(PendingOwner) _then;

/// Create a copy of PendingOwner
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerId = null,Object? trips = null,Object? incidents = null,}) {
  return _then(PendingOwner(
ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,trips: null == trips ? _self.trips : trips // ignore: cast_nullable_to_non_nullable
as int,incidents: null == incidents ? _self.incidents : incidents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingOwner].
extension PendingOwnerPatterns on PendingOwner {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingOwner value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingOwner() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingOwner value)  $default,){
final _that = this;
switch (_that) {
case _PendingOwner():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingOwner value)?  $default,){
final _that = this;
switch (_that) {
case _PendingOwner() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ownerId,  int trips,  int incidents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingOwner() when $default != null:
return $default(_that.ownerId,_that.trips,_that.incidents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ownerId,  int trips,  int incidents)  $default,) {final _that = this;
switch (_that) {
case _PendingOwner():
return $default(_that.ownerId,_that.trips,_that.incidents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ownerId,  int trips,  int incidents)?  $default,) {final _that = this;
switch (_that) {
case _PendingOwner() when $default != null:
return $default(_that.ownerId,_that.trips,_that.incidents);case _:
  return null;

}
}

}

/// @nodoc


class _PendingOwner extends PendingOwner {
  const _PendingOwner({required this.ownerId, this.trips = 0, this.incidents = 0}): super._();
  

@override final  String ownerId;
/// Chuyến còn thông tin / điểm chưa lên server.
@override@JsonKey() final  int trips;
/// Sự cố đã gửi mà server chưa có đủ (thông tin hoặc file).
@override@JsonKey() final  int incidents;

/// Create a copy of PendingOwner
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingOwnerCopyWith<_PendingOwner> get copyWith => __$PendingOwnerCopyWithImpl<_PendingOwner>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingOwner&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.trips, trips) || other.trips == trips)&&(identical(other.incidents, incidents) || other.incidents == incidents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ownerId,trips,incidents);
}

@override
String toString() {
    return 'PendingOwner(ownerId: $ownerId, trips: $trips, incidents: $incidents)';
}


}

/// @nodoc
abstract mixin class _$PendingOwnerCopyWith<$Res> implements $PendingOwnerCopyWith<$Res> {
  factory _$PendingOwnerCopyWith(_PendingOwner value, $Res Function(_PendingOwner) _then) = __$PendingOwnerCopyWithImpl;
@override @useResult
$Res call({
 String ownerId, int trips, int incidents
});




}
/// @nodoc
class __$PendingOwnerCopyWithImpl<$Res>
    implements _$PendingOwnerCopyWith<$Res> {
  __$PendingOwnerCopyWithImpl(this._self, this._then);

  final _PendingOwner _self;
  final $Res Function(_PendingOwner) _then;

/// Create a copy of PendingOwner
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerId = null,Object? trips = null,Object? incidents = null,}) {
  return _then(_PendingOwner(
ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,trips: null == trips ? _self.trips : trips // ignore: cast_nullable_to_non_nullable
as int,incidents: null == incidents ? _self.incidents : incidents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
