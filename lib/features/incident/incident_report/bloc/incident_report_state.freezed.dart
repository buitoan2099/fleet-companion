// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'incident_report_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IncidentReportState {

/// `null` = đang tạo sự cố mới.
 String? get incidentId; Incident? get incident; List<Evidence> get evidence;/// Đang mở camera / copy file → khoá 2 nút chụp.
 bool get capturing;/// Lỗi tạo sự cố (không mở được màn).
 Failure? get openFailure;
/// Create a copy of IncidentReportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IncidentReportStateCopyWith<IncidentReportState> get copyWith => _$IncidentReportStateCopyWithImpl<IncidentReportState>(this as IncidentReportState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IncidentReportState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IncidentReportState&&(identical(other.incidentId, _this.incidentId) || other.incidentId == _this.incidentId)&&(identical(other.incident, _this.incident) || other.incident == _this.incident)&&const DeepCollectionEquality().equals(other.evidence, _this.evidence)&&(identical(other.capturing, _this.capturing) || other.capturing == _this.capturing)&&(identical(other.openFailure, _this.openFailure) || other.openFailure == _this.openFailure));
}


@override
int get hashCode {
  final _this = this as IncidentReportState;
  return Object.hash(runtimeType,_this.incidentId,_this.incident,const DeepCollectionEquality().hash(_this.evidence),_this.capturing,_this.openFailure);
}

@override
String toString() {
  final _this = this as IncidentReportState;
  return 'IncidentReportState(incidentId: ${_this.incidentId}, incident: ${_this.incident}, evidence: ${_this.evidence}, capturing: ${_this.capturing}, openFailure: ${_this.openFailure})';
}


}

/// @nodoc
abstract mixin class $IncidentReportStateCopyWith<$Res>  {
  factory $IncidentReportStateCopyWith(IncidentReportState value, $Res Function(IncidentReportState) _then) = _$IncidentReportStateCopyWithImpl;
@useResult
$Res call({
 String? incidentId, Incident? incident, List<Evidence> evidence, bool capturing, Failure? openFailure
});


$IncidentCopyWith<$Res>? get incident;

}
/// @nodoc
class _$IncidentReportStateCopyWithImpl<$Res>
    implements $IncidentReportStateCopyWith<$Res> {
  _$IncidentReportStateCopyWithImpl(this._self, this._then);

  final IncidentReportState _self;
  final $Res Function(IncidentReportState) _then;

/// Create a copy of IncidentReportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? incidentId = freezed,Object? incident = freezed,Object? evidence = null,Object? capturing = null,Object? openFailure = freezed,}) {
  return _then(IncidentReportState(
incidentId: freezed == incidentId ? _self.incidentId : incidentId // ignore: cast_nullable_to_non_nullable
as String?,incident: freezed == incident ? _self.incident : incident // ignore: cast_nullable_to_non_nullable
as Incident?,evidence: null == evidence ? _self.evidence : evidence // ignore: cast_nullable_to_non_nullable
as List<Evidence>,capturing: null == capturing ? _self.capturing : capturing // ignore: cast_nullable_to_non_nullable
as bool,openFailure: freezed == openFailure ? _self.openFailure : openFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of IncidentReportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IncidentCopyWith<$Res>? get incident {
    if (_self.incident == null) {
    return null;
  }

  return $IncidentCopyWith<$Res>(_self.incident!, (value) {
    return _then(_self.copyWith(incident: value));
  });
}
}


/// Adds pattern-matching-related methods to [IncidentReportState].
extension IncidentReportStatePatterns on IncidentReportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IncidentReportState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IncidentReportState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IncidentReportState value)  $default,){
final _that = this;
switch (_that) {
case _IncidentReportState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IncidentReportState value)?  $default,){
final _that = this;
switch (_that) {
case _IncidentReportState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? incidentId,  Incident? incident,  List<Evidence> evidence,  bool capturing,  Failure? openFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IncidentReportState() when $default != null:
return $default(_that.incidentId,_that.incident,_that.evidence,_that.capturing,_that.openFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? incidentId,  Incident? incident,  List<Evidence> evidence,  bool capturing,  Failure? openFailure)  $default,) {final _that = this;
switch (_that) {
case _IncidentReportState():
return $default(_that.incidentId,_that.incident,_that.evidence,_that.capturing,_that.openFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? incidentId,  Incident? incident,  List<Evidence> evidence,  bool capturing,  Failure? openFailure)?  $default,) {final _that = this;
switch (_that) {
case _IncidentReportState() when $default != null:
return $default(_that.incidentId,_that.incident,_that.evidence,_that.capturing,_that.openFailure);case _:
  return null;

}
}

}

/// @nodoc


class _IncidentReportState extends IncidentReportState {
  const _IncidentReportState({this.incidentId, this.incident,  List<Evidence> evidence = const <Evidence>[], this.capturing = false, this.openFailure}): _evidence = evidence,super._();
  

/// `null` = đang tạo sự cố mới.
@override final  String? incidentId;
@override final  Incident? incident;
 final  List<Evidence> _evidence;
@override@JsonKey() List<Evidence> get evidence {
  if (_evidence is EqualUnmodifiableListView) return _evidence;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_evidence);
}

/// Đang mở camera / copy file → khoá 2 nút chụp.
@override@JsonKey() final  bool capturing;
/// Lỗi tạo sự cố (không mở được màn).
@override final  Failure? openFailure;

/// Create a copy of IncidentReportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IncidentReportStateCopyWith<_IncidentReportState> get copyWith => __$IncidentReportStateCopyWithImpl<_IncidentReportState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IncidentReportState&&(identical(other.incidentId, incidentId) || other.incidentId == incidentId)&&(identical(other.incident, incident) || other.incident == incident)&&const DeepCollectionEquality().equals(other.evidence, _evidence)&&(identical(other.capturing, capturing) || other.capturing == capturing)&&(identical(other.openFailure, openFailure) || other.openFailure == openFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,incidentId,incident,const DeepCollectionEquality().hash(_evidence),capturing,openFailure);
}

@override
String toString() {
    return 'IncidentReportState(incidentId: $incidentId, incident: $incident, evidence: $evidence, capturing: $capturing, openFailure: $openFailure)';
}


}

/// @nodoc
abstract mixin class _$IncidentReportStateCopyWith<$Res> implements $IncidentReportStateCopyWith<$Res> {
  factory _$IncidentReportStateCopyWith(_IncidentReportState value, $Res Function(_IncidentReportState) _then) = __$IncidentReportStateCopyWithImpl;
@override @useResult
$Res call({
 String? incidentId, Incident? incident, List<Evidence> evidence, bool capturing, Failure? openFailure
});


@override $IncidentCopyWith<$Res>? get incident;

}
/// @nodoc
class __$IncidentReportStateCopyWithImpl<$Res>
    implements _$IncidentReportStateCopyWith<$Res> {
  __$IncidentReportStateCopyWithImpl(this._self, this._then);

  final _IncidentReportState _self;
  final $Res Function(_IncidentReportState) _then;

/// Create a copy of IncidentReportState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? incidentId = freezed,Object? incident = freezed,Object? evidence = null,Object? capturing = null,Object? openFailure = freezed,}) {
  return _then(_IncidentReportState(
incidentId: freezed == incidentId ? _self.incidentId : incidentId // ignore: cast_nullable_to_non_nullable
as String?,incident: freezed == incident ? _self.incident : incident // ignore: cast_nullable_to_non_nullable
as Incident?,evidence: null == evidence ? _self._evidence : evidence // ignore: cast_nullable_to_non_nullable
as List<Evidence>,capturing: null == capturing ? _self.capturing : capturing // ignore: cast_nullable_to_non_nullable
as bool,openFailure: freezed == openFailure ? _self.openFailure : openFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of IncidentReportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IncidentCopyWith<$Res>? get incident {
    if (_self.incident == null) {
    return null;
  }

  return $IncidentCopyWith<$Res>(_self.incident!, (value) {
    return _then(_self.copyWith(incident: value));
  });
}
}

// dart format on
