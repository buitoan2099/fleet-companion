// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connection_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConnectionScreenState {

/// Lựa chọn trên màn (chỉ đổi được khi chưa kết nối).
 VehicleSourceType get source; DrivingScenario get scenario;/// Trạng thái thật – lấy từ repository, không tự đặt.
 VehicleConnection get connection;/// `null`: chưa kiểm (chưa mở tab Bluetooth).
 BluetoothStatus? get bluetooth; bool get scanning; List<BleDevice> get devices; String? get selectedDeviceId;/// Thiết bị kết nối thành công lần trước – hiện ở nhóm "Đã dùng" kể cả
/// khi chưa thấy trong lần quét này.
 LastBleDevice? get lastDevice;
/// Create a copy of ConnectionScreenState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectionScreenStateCopyWith<ConnectionScreenState> get copyWith => _$ConnectionScreenStateCopyWithImpl<ConnectionScreenState>(this as ConnectionScreenState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConnectionScreenState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectionScreenState&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.scenario, _this.scenario) || other.scenario == _this.scenario)&&(identical(other.connection, _this.connection) || other.connection == _this.connection)&&(identical(other.bluetooth, _this.bluetooth) || other.bluetooth == _this.bluetooth)&&(identical(other.scanning, _this.scanning) || other.scanning == _this.scanning)&&const DeepCollectionEquality().equals(other.devices, _this.devices)&&(identical(other.selectedDeviceId, _this.selectedDeviceId) || other.selectedDeviceId == _this.selectedDeviceId)&&(identical(other.lastDevice, _this.lastDevice) || other.lastDevice == _this.lastDevice));
}


@override
int get hashCode {
  final _this = this as ConnectionScreenState;
  return Object.hash(runtimeType,_this.source,_this.scenario,_this.connection,_this.bluetooth,_this.scanning,const DeepCollectionEquality().hash(_this.devices),_this.selectedDeviceId,_this.lastDevice);
}

@override
String toString() {
  final _this = this as ConnectionScreenState;
  return 'ConnectionScreenState(source: ${_this.source}, scenario: ${_this.scenario}, connection: ${_this.connection}, bluetooth: ${_this.bluetooth}, scanning: ${_this.scanning}, devices: ${_this.devices}, selectedDeviceId: ${_this.selectedDeviceId}, lastDevice: ${_this.lastDevice})';
}


}

/// @nodoc
abstract mixin class $ConnectionScreenStateCopyWith<$Res>  {
  factory $ConnectionScreenStateCopyWith(ConnectionScreenState value, $Res Function(ConnectionScreenState) _then) = _$ConnectionScreenStateCopyWithImpl;
@useResult
$Res call({
 VehicleSourceType source, DrivingScenario scenario, VehicleConnection connection, BluetoothStatus? bluetooth, bool scanning, List<BleDevice> devices, String? selectedDeviceId, LastBleDevice? lastDevice
});


$VehicleConnectionCopyWith<$Res> get connection;

}
/// @nodoc
class _$ConnectionScreenStateCopyWithImpl<$Res>
    implements $ConnectionScreenStateCopyWith<$Res> {
  _$ConnectionScreenStateCopyWithImpl(this._self, this._then);

  final ConnectionScreenState _self;
  final $Res Function(ConnectionScreenState) _then;

/// Create a copy of ConnectionScreenState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? scenario = null,Object? connection = null,Object? bluetooth = freezed,Object? scanning = null,Object? devices = null,Object? selectedDeviceId = freezed,Object? lastDevice = freezed,}) {
  return _then(ConnectionScreenState(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as VehicleSourceType,scenario: null == scenario ? _self.scenario : scenario // ignore: cast_nullable_to_non_nullable
as DrivingScenario,connection: null == connection ? _self.connection : connection // ignore: cast_nullable_to_non_nullable
as VehicleConnection,bluetooth: freezed == bluetooth ? _self.bluetooth : bluetooth // ignore: cast_nullable_to_non_nullable
as BluetoothStatus?,scanning: null == scanning ? _self.scanning : scanning // ignore: cast_nullable_to_non_nullable
as bool,devices: null == devices ? _self.devices : devices // ignore: cast_nullable_to_non_nullable
as List<BleDevice>,selectedDeviceId: freezed == selectedDeviceId ? _self.selectedDeviceId : selectedDeviceId // ignore: cast_nullable_to_non_nullable
as String?,lastDevice: freezed == lastDevice ? _self.lastDevice : lastDevice // ignore: cast_nullable_to_non_nullable
as LastBleDevice?,
  ));
}
/// Create a copy of ConnectionScreenState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VehicleConnectionCopyWith<$Res> get connection {
  
  return $VehicleConnectionCopyWith<$Res>(_self.connection, (value) {
    return _then(_self.copyWith(connection: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConnectionScreenState].
extension ConnectionScreenStatePatterns on ConnectionScreenState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConnectionScreenState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConnectionScreenState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConnectionScreenState value)  $default,){
final _that = this;
switch (_that) {
case _ConnectionScreenState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConnectionScreenState value)?  $default,){
final _that = this;
switch (_that) {
case _ConnectionScreenState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( VehicleSourceType source,  DrivingScenario scenario,  VehicleConnection connection,  BluetoothStatus? bluetooth,  bool scanning,  List<BleDevice> devices,  String? selectedDeviceId,  LastBleDevice? lastDevice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConnectionScreenState() when $default != null:
return $default(_that.source,_that.scenario,_that.connection,_that.bluetooth,_that.scanning,_that.devices,_that.selectedDeviceId,_that.lastDevice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( VehicleSourceType source,  DrivingScenario scenario,  VehicleConnection connection,  BluetoothStatus? bluetooth,  bool scanning,  List<BleDevice> devices,  String? selectedDeviceId,  LastBleDevice? lastDevice)  $default,) {final _that = this;
switch (_that) {
case _ConnectionScreenState():
return $default(_that.source,_that.scenario,_that.connection,_that.bluetooth,_that.scanning,_that.devices,_that.selectedDeviceId,_that.lastDevice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( VehicleSourceType source,  DrivingScenario scenario,  VehicleConnection connection,  BluetoothStatus? bluetooth,  bool scanning,  List<BleDevice> devices,  String? selectedDeviceId,  LastBleDevice? lastDevice)?  $default,) {final _that = this;
switch (_that) {
case _ConnectionScreenState() when $default != null:
return $default(_that.source,_that.scenario,_that.connection,_that.bluetooth,_that.scanning,_that.devices,_that.selectedDeviceId,_that.lastDevice);case _:
  return null;

}
}

}

/// @nodoc


class _ConnectionScreenState extends ConnectionScreenState {
  const _ConnectionScreenState({this.source = VehicleSourceType.simulator, this.scenario = DrivingScenario.city, this.connection = const VehicleConnection.disconnected(), this.bluetooth, this.scanning = false,  List<BleDevice> devices = const <BleDevice>[], this.selectedDeviceId, this.lastDevice}): _devices = devices,super._();
  

/// Lựa chọn trên màn (chỉ đổi được khi chưa kết nối).
@override@JsonKey() final  VehicleSourceType source;
@override@JsonKey() final  DrivingScenario scenario;
/// Trạng thái thật – lấy từ repository, không tự đặt.
@override@JsonKey() final  VehicleConnection connection;
/// `null`: chưa kiểm (chưa mở tab Bluetooth).
@override final  BluetoothStatus? bluetooth;
@override@JsonKey() final  bool scanning;
 final  List<BleDevice> _devices;
@override@JsonKey() List<BleDevice> get devices {
  if (_devices is EqualUnmodifiableListView) return _devices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_devices);
}

@override final  String? selectedDeviceId;
/// Thiết bị kết nối thành công lần trước – hiện ở nhóm "Đã dùng" kể cả
/// khi chưa thấy trong lần quét này.
@override final  LastBleDevice? lastDevice;

/// Create a copy of ConnectionScreenState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConnectionScreenStateCopyWith<_ConnectionScreenState> get copyWith => __$ConnectionScreenStateCopyWithImpl<_ConnectionScreenState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConnectionScreenState&&(identical(other.source, source) || other.source == source)&&(identical(other.scenario, scenario) || other.scenario == scenario)&&(identical(other.connection, connection) || other.connection == connection)&&(identical(other.bluetooth, bluetooth) || other.bluetooth == bluetooth)&&(identical(other.scanning, scanning) || other.scanning == scanning)&&const DeepCollectionEquality().equals(other.devices, _devices)&&(identical(other.selectedDeviceId, selectedDeviceId) || other.selectedDeviceId == selectedDeviceId)&&(identical(other.lastDevice, lastDevice) || other.lastDevice == lastDevice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,scenario,connection,bluetooth,scanning,const DeepCollectionEquality().hash(_devices),selectedDeviceId,lastDevice);
}

@override
String toString() {
    return 'ConnectionScreenState(source: $source, scenario: $scenario, connection: $connection, bluetooth: $bluetooth, scanning: $scanning, devices: $devices, selectedDeviceId: $selectedDeviceId, lastDevice: $lastDevice)';
}


}

/// @nodoc
abstract mixin class _$ConnectionScreenStateCopyWith<$Res> implements $ConnectionScreenStateCopyWith<$Res> {
  factory _$ConnectionScreenStateCopyWith(_ConnectionScreenState value, $Res Function(_ConnectionScreenState) _then) = __$ConnectionScreenStateCopyWithImpl;
@override @useResult
$Res call({
 VehicleSourceType source, DrivingScenario scenario, VehicleConnection connection, BluetoothStatus? bluetooth, bool scanning, List<BleDevice> devices, String? selectedDeviceId, LastBleDevice? lastDevice
});


@override $VehicleConnectionCopyWith<$Res> get connection;

}
/// @nodoc
class __$ConnectionScreenStateCopyWithImpl<$Res>
    implements _$ConnectionScreenStateCopyWith<$Res> {
  __$ConnectionScreenStateCopyWithImpl(this._self, this._then);

  final _ConnectionScreenState _self;
  final $Res Function(_ConnectionScreenState) _then;

/// Create a copy of ConnectionScreenState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? scenario = null,Object? connection = null,Object? bluetooth = freezed,Object? scanning = null,Object? devices = null,Object? selectedDeviceId = freezed,Object? lastDevice = freezed,}) {
  return _then(_ConnectionScreenState(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as VehicleSourceType,scenario: null == scenario ? _self.scenario : scenario // ignore: cast_nullable_to_non_nullable
as DrivingScenario,connection: null == connection ? _self.connection : connection // ignore: cast_nullable_to_non_nullable
as VehicleConnection,bluetooth: freezed == bluetooth ? _self.bluetooth : bluetooth // ignore: cast_nullable_to_non_nullable
as BluetoothStatus?,scanning: null == scanning ? _self.scanning : scanning // ignore: cast_nullable_to_non_nullable
as bool,devices: null == devices ? _self._devices : devices // ignore: cast_nullable_to_non_nullable
as List<BleDevice>,selectedDeviceId: freezed == selectedDeviceId ? _self.selectedDeviceId : selectedDeviceId // ignore: cast_nullable_to_non_nullable
as String?,lastDevice: freezed == lastDevice ? _self.lastDevice : lastDevice // ignore: cast_nullable_to_non_nullable
as LastBleDevice?,
  ));
}

/// Create a copy of ConnectionScreenState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VehicleConnectionCopyWith<$Res> get connection {
  
  return $VehicleConnectionCopyWith<$Res>(_self.connection, (value) {
    return _then(_self.copyWith(connection: value));
  });
}
}

// dart format on
