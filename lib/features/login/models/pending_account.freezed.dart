// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingAccount {

 PendingOwner get pending; AuthUser? get user;
/// Create a copy of PendingAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingAccountCopyWith<PendingAccount> get copyWith => _$PendingAccountCopyWithImpl<PendingAccount>(this as PendingAccount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingAccount&&(identical(other.pending, _this.pending) || other.pending == _this.pending)&&(identical(other.user, _this.user) || other.user == _this.user));
}


@override
int get hashCode {
  final _this = this as PendingAccount;
  return Object.hash(runtimeType,_this.pending,_this.user);
}

@override
String toString() {
  final _this = this as PendingAccount;
  return 'PendingAccount(pending: ${_this.pending}, user: ${_this.user})';
}


}

/// @nodoc
abstract mixin class $PendingAccountCopyWith<$Res>  {
  factory $PendingAccountCopyWith(PendingAccount value, $Res Function(PendingAccount) _then) = _$PendingAccountCopyWithImpl;
@useResult
$Res call({
 PendingOwner pending, AuthUser? user
});


$PendingOwnerCopyWith<$Res> get pending;$AuthUserCopyWith<$Res>? get user;

}
/// @nodoc
class _$PendingAccountCopyWithImpl<$Res>
    implements $PendingAccountCopyWith<$Res> {
  _$PendingAccountCopyWithImpl(this._self, this._then);

  final PendingAccount _self;
  final $Res Function(PendingAccount) _then;

/// Create a copy of PendingAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pending = null,Object? user = freezed,}) {
  return _then(PendingAccount(
pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as PendingOwner,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUser?,
  ));
}
/// Create a copy of PendingAccount
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingOwnerCopyWith<$Res> get pending {
  
  return $PendingOwnerCopyWith<$Res>(_self.pending, (value) {
    return _then(_self.copyWith(pending: value));
  });
}/// Create a copy of PendingAccount
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $AuthUserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [PendingAccount].
extension PendingAccountPatterns on PendingAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingAccount value)  $default,){
final _that = this;
switch (_that) {
case _PendingAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingAccount value)?  $default,){
final _that = this;
switch (_that) {
case _PendingAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PendingOwner pending,  AuthUser? user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingAccount() when $default != null:
return $default(_that.pending,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PendingOwner pending,  AuthUser? user)  $default,) {final _that = this;
switch (_that) {
case _PendingAccount():
return $default(_that.pending,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PendingOwner pending,  AuthUser? user)?  $default,) {final _that = this;
switch (_that) {
case _PendingAccount() when $default != null:
return $default(_that.pending,_that.user);case _:
  return null;

}
}

}

/// @nodoc


class _PendingAccount implements PendingAccount {
  const _PendingAccount({required this.pending, this.user});
  

@override final  PendingOwner pending;
@override final  AuthUser? user;

/// Create a copy of PendingAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingAccountCopyWith<_PendingAccount> get copyWith => __$PendingAccountCopyWithImpl<_PendingAccount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingAccount&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pending,user);
}

@override
String toString() {
    return 'PendingAccount(pending: $pending, user: $user)';
}


}

/// @nodoc
abstract mixin class _$PendingAccountCopyWith<$Res> implements $PendingAccountCopyWith<$Res> {
  factory _$PendingAccountCopyWith(_PendingAccount value, $Res Function(_PendingAccount) _then) = __$PendingAccountCopyWithImpl;
@override @useResult
$Res call({
 PendingOwner pending, AuthUser? user
});


@override $PendingOwnerCopyWith<$Res> get pending;@override $AuthUserCopyWith<$Res>? get user;

}
/// @nodoc
class __$PendingAccountCopyWithImpl<$Res>
    implements _$PendingAccountCopyWith<$Res> {
  __$PendingAccountCopyWithImpl(this._self, this._then);

  final _PendingAccount _self;
  final $Res Function(_PendingAccount) _then;

/// Create a copy of PendingAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pending = null,Object? user = freezed,}) {
  return _then(_PendingAccount(
pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as PendingOwner,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUser?,
  ));
}

/// Create a copy of PendingAccount
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingOwnerCopyWith<$Res> get pending {
  
  return $PendingOwnerCopyWith<$Res>(_self.pending, (value) {
    return _then(_self.copyWith(pending: value));
  });
}/// Create a copy of PendingAccount
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $AuthUserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
