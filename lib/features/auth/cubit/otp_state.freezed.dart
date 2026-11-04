// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'otp_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OtpState {

 OtpSession get session; OtpStatus get status;/// Translated; shown under the code boxes.
 String? get error;/// Until another code can be asked for; 0 = now.
 int get secondsLeft;/// Each new code clears the boxes.
 int get codesSent;/// After a verified password-reset code: allows the new password.
 String? get resetToken;
/// Create a copy of OtpState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpStateCopyWith<OtpState> get copyWith => _$OtpStateCopyWithImpl<OtpState>(this as OtpState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OtpState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpState&&(identical(other.session, _this.session) || other.session == _this.session)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.secondsLeft, _this.secondsLeft) || other.secondsLeft == _this.secondsLeft)&&(identical(other.codesSent, _this.codesSent) || other.codesSent == _this.codesSent)&&(identical(other.resetToken, _this.resetToken) || other.resetToken == _this.resetToken));
}


@override
int get hashCode {
  final _this = this as OtpState;
  return Object.hash(runtimeType,_this.session,_this.status,_this.error,_this.secondsLeft,_this.codesSent,_this.resetToken);
}

@override
String toString() {
  final _this = this as OtpState;
  return 'OtpState(session: ${_this.session}, status: ${_this.status}, error: ${_this.error}, secondsLeft: ${_this.secondsLeft}, codesSent: ${_this.codesSent}, resetToken: ${_this.resetToken})';
}


}

/// @nodoc
abstract mixin class $OtpStateCopyWith<$Res>  {
  factory $OtpStateCopyWith(OtpState value, $Res Function(OtpState) _then) = _$OtpStateCopyWithImpl;
@useResult
$Res call({
 OtpSession session, OtpStatus status, String? error, int secondsLeft, int codesSent, String? resetToken
});




}
/// @nodoc
class _$OtpStateCopyWithImpl<$Res>
    implements $OtpStateCopyWith<$Res> {
  _$OtpStateCopyWithImpl(this._self, this._then);

  final OtpState _self;
  final $Res Function(OtpState) _then;

/// Create a copy of OtpState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? session = null,Object? status = null,Object? error = freezed,Object? secondsLeft = null,Object? codesSent = null,Object? resetToken = freezed,}) {
  return _then(OtpState(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as OtpSession,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OtpStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,secondsLeft: null == secondsLeft ? _self.secondsLeft : secondsLeft // ignore: cast_nullable_to_non_nullable
as int,codesSent: null == codesSent ? _self.codesSent : codesSent // ignore: cast_nullable_to_non_nullable
as int,resetToken: freezed == resetToken ? _self.resetToken : resetToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OtpState].
extension OtpStatePatterns on OtpState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OtpState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OtpState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OtpState value)  $default,){
final _that = this;
switch (_that) {
case _OtpState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OtpState value)?  $default,){
final _that = this;
switch (_that) {
case _OtpState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OtpSession session,  OtpStatus status,  String? error,  int secondsLeft,  int codesSent,  String? resetToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OtpState() when $default != null:
return $default(_that.session,_that.status,_that.error,_that.secondsLeft,_that.codesSent,_that.resetToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OtpSession session,  OtpStatus status,  String? error,  int secondsLeft,  int codesSent,  String? resetToken)  $default,) {final _that = this;
switch (_that) {
case _OtpState():
return $default(_that.session,_that.status,_that.error,_that.secondsLeft,_that.codesSent,_that.resetToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OtpSession session,  OtpStatus status,  String? error,  int secondsLeft,  int codesSent,  String? resetToken)?  $default,) {final _that = this;
switch (_that) {
case _OtpState() when $default != null:
return $default(_that.session,_that.status,_that.error,_that.secondsLeft,_that.codesSent,_that.resetToken);case _:
  return null;

}
}

}

/// @nodoc


class _OtpState extends OtpState {
  const _OtpState({required this.session, this.status = OtpStatus.idle, this.error, this.secondsLeft = 0, this.codesSent = 0, this.resetToken}): super._();
  

@override final  OtpSession session;
@override@JsonKey() final  OtpStatus status;
/// Translated; shown under the code boxes.
@override final  String? error;
/// Until another code can be asked for; 0 = now.
@override@JsonKey() final  int secondsLeft;
/// Each new code clears the boxes.
@override@JsonKey() final  int codesSent;
/// After a verified password-reset code: allows the new password.
@override final  String? resetToken;

/// Create a copy of OtpState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OtpStateCopyWith<_OtpState> get copyWith => __$OtpStateCopyWithImpl<_OtpState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OtpState&&(identical(other.session, session) || other.session == session)&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.secondsLeft, secondsLeft) || other.secondsLeft == secondsLeft)&&(identical(other.codesSent, codesSent) || other.codesSent == codesSent)&&(identical(other.resetToken, resetToken) || other.resetToken == resetToken));
}


@override
int get hashCode {
    return Object.hash(runtimeType,session,status,error,secondsLeft,codesSent,resetToken);
}

@override
String toString() {
    return 'OtpState(session: $session, status: $status, error: $error, secondsLeft: $secondsLeft, codesSent: $codesSent, resetToken: $resetToken)';
}


}

/// @nodoc
abstract mixin class _$OtpStateCopyWith<$Res> implements $OtpStateCopyWith<$Res> {
  factory _$OtpStateCopyWith(_OtpState value, $Res Function(_OtpState) _then) = __$OtpStateCopyWithImpl;
@override @useResult
$Res call({
 OtpSession session, OtpStatus status, String? error, int secondsLeft, int codesSent, String? resetToken
});




}
/// @nodoc
class __$OtpStateCopyWithImpl<$Res>
    implements _$OtpStateCopyWith<$Res> {
  __$OtpStateCopyWithImpl(this._self, this._then);

  final _OtpState _self;
  final $Res Function(_OtpState) _then;

/// Create a copy of OtpState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? session = null,Object? status = null,Object? error = freezed,Object? secondsLeft = null,Object? codesSent = null,Object? resetToken = freezed,}) {
  return _then(_OtpState(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as OtpSession,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OtpStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,secondsLeft: null == secondsLeft ? _self.secondsLeft : secondsLeft // ignore: cast_nullable_to_non_nullable
as int,codesSent: null == codesSent ? _self.codesSent : codesSent // ignore: cast_nullable_to_non_nullable
as int,resetToken: freezed == resetToken ? _self.resetToken : resetToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
