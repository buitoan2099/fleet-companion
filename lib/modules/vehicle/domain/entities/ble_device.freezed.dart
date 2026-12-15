// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ble_device.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BleDevice {

/// Android: địa chỉ MAC. iOS: UUID hệ thống cấp (khác nhau giữa các máy).
 String get id;/// Cường độ tín hiệu (dBm), càng gần 0 càng mạnh.
 int get rssi;/// Tên quảng bá; nhiều thiết bị không gửi tên.
 String? get name;/// Native đoán là bộ đọc OBD (tên / service UUID quen) – chỉ để xếp nhóm.
 bool get likelyObd;
/// Create a copy of BleDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BleDeviceCopyWith<BleDevice> get copyWith => _$BleDeviceCopyWithImpl<BleDevice>(this as BleDevice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BleDevice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BleDevice&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rssi, _this.rssi) || other.rssi == _this.rssi)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.likelyObd, _this.likelyObd) || other.likelyObd == _this.likelyObd));
}


@override
int get hashCode {
  final _this = this as BleDevice;
  return Object.hash(runtimeType,_this.id,_this.rssi,_this.name,_this.likelyObd);
}

@override
String toString() {
  final _this = this as BleDevice;
  return 'BleDevice(id: ${_this.id}, rssi: ${_this.rssi}, name: ${_this.name}, likelyObd: ${_this.likelyObd})';
}


}

/// @nodoc
abstract mixin class $BleDeviceCopyWith<$Res>  {
  factory $BleDeviceCopyWith(BleDevice value, $Res Function(BleDevice) _then) = _$BleDeviceCopyWithImpl;
@useResult
$Res call({
 String id, int rssi, String? name, bool likelyObd
});




}
/// @nodoc
class _$BleDeviceCopyWithImpl<$Res>
    implements $BleDeviceCopyWith<$Res> {
  _$BleDeviceCopyWithImpl(this._self, this._then);

  final BleDevice _self;
  final $Res Function(BleDevice) _then;

/// Create a copy of BleDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rssi = null,Object? name = freezed,Object? likelyObd = null,}) {
  return _then(BleDevice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rssi: null == rssi ? _self.rssi : rssi // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,likelyObd: null == likelyObd ? _self.likelyObd : likelyObd // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BleDevice].
extension BleDevicePatterns on BleDevice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BleDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BleDevice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BleDevice value)  $default,){
final _that = this;
switch (_that) {
case _BleDevice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BleDevice value)?  $default,){
final _that = this;
switch (_that) {
case _BleDevice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int rssi,  String? name,  bool likelyObd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BleDevice() when $default != null:
return $default(_that.id,_that.rssi,_that.name,_that.likelyObd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int rssi,  String? name,  bool likelyObd)  $default,) {final _that = this;
switch (_that) {
case _BleDevice():
return $default(_that.id,_that.rssi,_that.name,_that.likelyObd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int rssi,  String? name,  bool likelyObd)?  $default,) {final _that = this;
switch (_that) {
case _BleDevice() when $default != null:
return $default(_that.id,_that.rssi,_that.name,_that.likelyObd);case _:
  return null;

}
}

}

/// @nodoc


class _BleDevice implements BleDevice {
  const _BleDevice({required this.id, required this.rssi, this.name, this.likelyObd = false});
  

/// Android: địa chỉ MAC. iOS: UUID hệ thống cấp (khác nhau giữa các máy).
@override final  String id;
/// Cường độ tín hiệu (dBm), càng gần 0 càng mạnh.
@override final  int rssi;
/// Tên quảng bá; nhiều thiết bị không gửi tên.
@override final  String? name;
/// Native đoán là bộ đọc OBD (tên / service UUID quen) – chỉ để xếp nhóm.
@override@JsonKey() final  bool likelyObd;

/// Create a copy of BleDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BleDeviceCopyWith<_BleDevice> get copyWith => __$BleDeviceCopyWithImpl<_BleDevice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BleDevice&&(identical(other.id, id) || other.id == id)&&(identical(other.rssi, rssi) || other.rssi == rssi)&&(identical(other.name, name) || other.name == name)&&(identical(other.likelyObd, likelyObd) || other.likelyObd == likelyObd));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,rssi,name,likelyObd);
}

@override
String toString() {
    return 'BleDevice(id: $id, rssi: $rssi, name: $name, likelyObd: $likelyObd)';
}


}

/// @nodoc
abstract mixin class _$BleDeviceCopyWith<$Res> implements $BleDeviceCopyWith<$Res> {
  factory _$BleDeviceCopyWith(_BleDevice value, $Res Function(_BleDevice) _then) = __$BleDeviceCopyWithImpl;
@override @useResult
$Res call({
 String id, int rssi, String? name, bool likelyObd
});




}
/// @nodoc
class __$BleDeviceCopyWithImpl<$Res>
    implements _$BleDeviceCopyWith<$Res> {
  __$BleDeviceCopyWithImpl(this._self, this._then);

  final _BleDevice _self;
  final $Res Function(_BleDevice) _then;

/// Create a copy of BleDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rssi = null,Object? name = freezed,Object? likelyObd = null,}) {
  return _then(_BleDevice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rssi: null == rssi ? _self.rssi : rssi // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,likelyObd: null == likelyObd ? _self.likelyObd : likelyObd // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
