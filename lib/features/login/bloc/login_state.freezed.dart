// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoginState {

 String get phone; String get password;/// Chỉ hiện lỗi SĐT sau khi bấm Đăng nhập (không báo lỗi khi đang gõ).
 bool get showPhoneError; bool get submitting;/// Phiên đang khoá bằng sinh trắc học: hiện lời chào + nút Face ID / vân tay.
 AuthUser? get lockedUser; BiometricKind? get biometricKind;/// Tài khoản khác còn dữ liệu chưa gửi (nhiều mục nhất trước) → hộp thoại
/// hỏi đăng nhập để gửi tiếp hay huỷ. Rỗng = không hỏi.
 List<PendingAccount> get pendingAccounts;/// Đổi mỗi lần điền sẵn SĐT từ hộp thoại → ô SĐT dựng lại với giá trị mới
/// (ô dùng `initialValue`).
 int get phonePrefill;/// Vừa xoá xong dữ liệu chưa gửi → báo một lần.
 bool get discarded;/// Lỗi lần gửi gần nhất → snackbar. Xoá về null khi bắt đầu gửi lần mới,
/// để cùng một lỗi lặp lại vẫn hiện snackbar.
 Failure? get failure;
/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginStateCopyWith<LoginState> get copyWith => _$LoginStateCopyWithImpl<LoginState>(this as LoginState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LoginState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginState&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.showPhoneError, _this.showPhoneError) || other.showPhoneError == _this.showPhoneError)&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.lockedUser, _this.lockedUser) || other.lockedUser == _this.lockedUser)&&(identical(other.biometricKind, _this.biometricKind) || other.biometricKind == _this.biometricKind)&&const DeepCollectionEquality().equals(other.pendingAccounts, _this.pendingAccounts)&&(identical(other.phonePrefill, _this.phonePrefill) || other.phonePrefill == _this.phonePrefill)&&(identical(other.discarded, _this.discarded) || other.discarded == _this.discarded)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as LoginState;
  return Object.hash(runtimeType,_this.phone,_this.password,_this.showPhoneError,_this.submitting,_this.lockedUser,_this.biometricKind,const DeepCollectionEquality().hash(_this.pendingAccounts),_this.phonePrefill,_this.discarded,_this.failure);
}

@override
String toString() {
  final _this = this as LoginState;
  return 'LoginState(phone: ${_this.phone}, password: ${_this.password}, showPhoneError: ${_this.showPhoneError}, submitting: ${_this.submitting}, lockedUser: ${_this.lockedUser}, biometricKind: ${_this.biometricKind}, pendingAccounts: ${_this.pendingAccounts}, phonePrefill: ${_this.phonePrefill}, discarded: ${_this.discarded}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $LoginStateCopyWith<$Res>  {
  factory $LoginStateCopyWith(LoginState value, $Res Function(LoginState) _then) = _$LoginStateCopyWithImpl;
@useResult
$Res call({
 String phone, String password, bool showPhoneError, bool submitting, AuthUser? lockedUser, BiometricKind? biometricKind, List<PendingAccount> pendingAccounts, int phonePrefill, bool discarded, Failure? failure
});


$AuthUserCopyWith<$Res>? get lockedUser;

}
/// @nodoc
class _$LoginStateCopyWithImpl<$Res>
    implements $LoginStateCopyWith<$Res> {
  _$LoginStateCopyWithImpl(this._self, this._then);

  final LoginState _self;
  final $Res Function(LoginState) _then;

/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = null,Object? password = null,Object? showPhoneError = null,Object? submitting = null,Object? lockedUser = freezed,Object? biometricKind = freezed,Object? pendingAccounts = null,Object? phonePrefill = null,Object? discarded = null,Object? failure = freezed,}) {
  return _then(LoginState(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,showPhoneError: null == showPhoneError ? _self.showPhoneError : showPhoneError // ignore: cast_nullable_to_non_nullable
as bool,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,lockedUser: freezed == lockedUser ? _self.lockedUser : lockedUser // ignore: cast_nullable_to_non_nullable
as AuthUser?,biometricKind: freezed == biometricKind ? _self.biometricKind : biometricKind // ignore: cast_nullable_to_non_nullable
as BiometricKind?,pendingAccounts: null == pendingAccounts ? _self.pendingAccounts : pendingAccounts // ignore: cast_nullable_to_non_nullable
as List<PendingAccount>,phonePrefill: null == phonePrefill ? _self.phonePrefill : phonePrefill // ignore: cast_nullable_to_non_nullable
as int,discarded: null == discarded ? _self.discarded : discarded // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res>? get lockedUser {
    if (_self.lockedUser == null) {
    return null;
  }

  return $AuthUserCopyWith<$Res>(_self.lockedUser!, (value) {
    return _then(_self.copyWith(lockedUser: value));
  });
}
}


/// Adds pattern-matching-related methods to [LoginState].
extension LoginStatePatterns on LoginState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginState value)  $default,){
final _that = this;
switch (_that) {
case _LoginState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginState value)?  $default,){
final _that = this;
switch (_that) {
case _LoginState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String phone,  String password,  bool showPhoneError,  bool submitting,  AuthUser? lockedUser,  BiometricKind? biometricKind,  List<PendingAccount> pendingAccounts,  int phonePrefill,  bool discarded,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginState() when $default != null:
return $default(_that.phone,_that.password,_that.showPhoneError,_that.submitting,_that.lockedUser,_that.biometricKind,_that.pendingAccounts,_that.phonePrefill,_that.discarded,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String phone,  String password,  bool showPhoneError,  bool submitting,  AuthUser? lockedUser,  BiometricKind? biometricKind,  List<PendingAccount> pendingAccounts,  int phonePrefill,  bool discarded,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _LoginState():
return $default(_that.phone,_that.password,_that.showPhoneError,_that.submitting,_that.lockedUser,_that.biometricKind,_that.pendingAccounts,_that.phonePrefill,_that.discarded,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String phone,  String password,  bool showPhoneError,  bool submitting,  AuthUser? lockedUser,  BiometricKind? biometricKind,  List<PendingAccount> pendingAccounts,  int phonePrefill,  bool discarded,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _LoginState() when $default != null:
return $default(_that.phone,_that.password,_that.showPhoneError,_that.submitting,_that.lockedUser,_that.biometricKind,_that.pendingAccounts,_that.phonePrefill,_that.discarded,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _LoginState extends LoginState {
  const _LoginState({this.phone = '', this.password = '', this.showPhoneError = false, this.submitting = false, this.lockedUser, this.biometricKind,  List<PendingAccount> pendingAccounts = const <PendingAccount>[], this.phonePrefill = 0, this.discarded = false, this.failure}): _pendingAccounts = pendingAccounts,super._();
  

@override@JsonKey() final  String phone;
@override@JsonKey() final  String password;
/// Chỉ hiện lỗi SĐT sau khi bấm Đăng nhập (không báo lỗi khi đang gõ).
@override@JsonKey() final  bool showPhoneError;
@override@JsonKey() final  bool submitting;
/// Phiên đang khoá bằng sinh trắc học: hiện lời chào + nút Face ID / vân tay.
@override final  AuthUser? lockedUser;
@override final  BiometricKind? biometricKind;
/// Tài khoản khác còn dữ liệu chưa gửi (nhiều mục nhất trước) → hộp thoại
/// hỏi đăng nhập để gửi tiếp hay huỷ. Rỗng = không hỏi.
 final  List<PendingAccount> _pendingAccounts;
/// Tài khoản khác còn dữ liệu chưa gửi (nhiều mục nhất trước) → hộp thoại
/// hỏi đăng nhập để gửi tiếp hay huỷ. Rỗng = không hỏi.
@override@JsonKey() List<PendingAccount> get pendingAccounts {
  if (_pendingAccounts is EqualUnmodifiableListView) return _pendingAccounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingAccounts);
}

/// Đổi mỗi lần điền sẵn SĐT từ hộp thoại → ô SĐT dựng lại với giá trị mới
/// (ô dùng `initialValue`).
@override@JsonKey() final  int phonePrefill;
/// Vừa xoá xong dữ liệu chưa gửi → báo một lần.
@override@JsonKey() final  bool discarded;
/// Lỗi lần gửi gần nhất → snackbar. Xoá về null khi bắt đầu gửi lần mới,
/// để cùng một lỗi lặp lại vẫn hiện snackbar.
@override final  Failure? failure;

/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginStateCopyWith<_LoginState> get copyWith => __$LoginStateCopyWithImpl<_LoginState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginState&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.password, password) || other.password == password)&&(identical(other.showPhoneError, showPhoneError) || other.showPhoneError == showPhoneError)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.lockedUser, lockedUser) || other.lockedUser == lockedUser)&&(identical(other.biometricKind, biometricKind) || other.biometricKind == biometricKind)&&const DeepCollectionEquality().equals(other.pendingAccounts, _pendingAccounts)&&(identical(other.phonePrefill, phonePrefill) || other.phonePrefill == phonePrefill)&&(identical(other.discarded, discarded) || other.discarded == discarded)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phone,password,showPhoneError,submitting,lockedUser,biometricKind,const DeepCollectionEquality().hash(_pendingAccounts),phonePrefill,discarded,failure);
}

@override
String toString() {
    return 'LoginState(phone: $phone, password: $password, showPhoneError: $showPhoneError, submitting: $submitting, lockedUser: $lockedUser, biometricKind: $biometricKind, pendingAccounts: $pendingAccounts, phonePrefill: $phonePrefill, discarded: $discarded, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$LoginStateCopyWith<$Res> implements $LoginStateCopyWith<$Res> {
  factory _$LoginStateCopyWith(_LoginState value, $Res Function(_LoginState) _then) = __$LoginStateCopyWithImpl;
@override @useResult
$Res call({
 String phone, String password, bool showPhoneError, bool submitting, AuthUser? lockedUser, BiometricKind? biometricKind, List<PendingAccount> pendingAccounts, int phonePrefill, bool discarded, Failure? failure
});


@override $AuthUserCopyWith<$Res>? get lockedUser;

}
/// @nodoc
class __$LoginStateCopyWithImpl<$Res>
    implements _$LoginStateCopyWith<$Res> {
  __$LoginStateCopyWithImpl(this._self, this._then);

  final _LoginState _self;
  final $Res Function(_LoginState) _then;

/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = null,Object? password = null,Object? showPhoneError = null,Object? submitting = null,Object? lockedUser = freezed,Object? biometricKind = freezed,Object? pendingAccounts = null,Object? phonePrefill = null,Object? discarded = null,Object? failure = freezed,}) {
  return _then(_LoginState(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,showPhoneError: null == showPhoneError ? _self.showPhoneError : showPhoneError // ignore: cast_nullable_to_non_nullable
as bool,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,lockedUser: freezed == lockedUser ? _self.lockedUser : lockedUser // ignore: cast_nullable_to_non_nullable
as AuthUser?,biometricKind: freezed == biometricKind ? _self.biometricKind : biometricKind // ignore: cast_nullable_to_non_nullable
as BiometricKind?,pendingAccounts: null == pendingAccounts ? _self._pendingAccounts : pendingAccounts // ignore: cast_nullable_to_non_nullable
as List<PendingAccount>,phonePrefill: null == phonePrefill ? _self.phonePrefill : phonePrefill // ignore: cast_nullable_to_non_nullable
as int,discarded: null == discarded ? _self.discarded : discarded // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res>? get lockedUser {
    if (_self.lockedUser == null) {
    return null;
  }

  return $AuthUserCopyWith<$Res>(_self.lockedUser!, (value) {
    return _then(_self.copyWith(lockedUser: value));
  });
}
}

// dart format on
