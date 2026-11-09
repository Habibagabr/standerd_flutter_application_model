// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'biometric_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BiometricState {

/// On in `config/<env>.json` and the phone has the hardware.
 bool get isSupported;/// The user turned on biometric login (and the app lock).
 bool get isEnabled;/// The lock screen covers the app.
 bool get isLocked;/// A prompt or request is running.
 bool get isBusy; BiometricNotice get notice;/// Counts notices, so the same one twice is shown twice.
 int get noticeCount; String? get message;
/// Create a copy of BiometricState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BiometricStateCopyWith<BiometricState> get copyWith => _$BiometricStateCopyWithImpl<BiometricState>(this as BiometricState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BiometricState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BiometricState&&(identical(other.isSupported, _this.isSupported) || other.isSupported == _this.isSupported)&&(identical(other.isEnabled, _this.isEnabled) || other.isEnabled == _this.isEnabled)&&(identical(other.isLocked, _this.isLocked) || other.isLocked == _this.isLocked)&&(identical(other.isBusy, _this.isBusy) || other.isBusy == _this.isBusy)&&(identical(other.notice, _this.notice) || other.notice == _this.notice)&&(identical(other.noticeCount, _this.noticeCount) || other.noticeCount == _this.noticeCount)&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as BiometricState;
  return Object.hash(runtimeType,_this.isSupported,_this.isEnabled,_this.isLocked,_this.isBusy,_this.notice,_this.noticeCount,_this.message);
}

@override
String toString() {
  final _this = this as BiometricState;
  return 'BiometricState(isSupported: ${_this.isSupported}, isEnabled: ${_this.isEnabled}, isLocked: ${_this.isLocked}, isBusy: ${_this.isBusy}, notice: ${_this.notice}, noticeCount: ${_this.noticeCount}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $BiometricStateCopyWith<$Res>  {
  factory $BiometricStateCopyWith(BiometricState value, $Res Function(BiometricState) _then) = _$BiometricStateCopyWithImpl;
@useResult
$Res call({
 bool isSupported, bool isEnabled, bool isLocked, bool isBusy, BiometricNotice notice, int noticeCount, String? message
});




}
/// @nodoc
class _$BiometricStateCopyWithImpl<$Res>
    implements $BiometricStateCopyWith<$Res> {
  _$BiometricStateCopyWithImpl(this._self, this._then);

  final BiometricState _self;
  final $Res Function(BiometricState) _then;

/// Create a copy of BiometricState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isSupported = null,Object? isEnabled = null,Object? isLocked = null,Object? isBusy = null,Object? notice = null,Object? noticeCount = null,Object? message = freezed,}) {
  return _then(BiometricState(
isSupported: null == isSupported ? _self.isSupported : isSupported // ignore: cast_nullable_to_non_nullable
as bool,isEnabled: null == isEnabled ? _self.isEnabled : isEnabled // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,notice: null == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as BiometricNotice,noticeCount: null == noticeCount ? _self.noticeCount : noticeCount // ignore: cast_nullable_to_non_nullable
as int,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BiometricState].
extension BiometricStatePatterns on BiometricState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BiometricState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BiometricState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BiometricState value)  $default,){
final _that = this;
switch (_that) {
case _BiometricState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BiometricState value)?  $default,){
final _that = this;
switch (_that) {
case _BiometricState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isSupported,  bool isEnabled,  bool isLocked,  bool isBusy,  BiometricNotice notice,  int noticeCount,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BiometricState() when $default != null:
return $default(_that.isSupported,_that.isEnabled,_that.isLocked,_that.isBusy,_that.notice,_that.noticeCount,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isSupported,  bool isEnabled,  bool isLocked,  bool isBusy,  BiometricNotice notice,  int noticeCount,  String? message)  $default,) {final _that = this;
switch (_that) {
case _BiometricState():
return $default(_that.isSupported,_that.isEnabled,_that.isLocked,_that.isBusy,_that.notice,_that.noticeCount,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isSupported,  bool isEnabled,  bool isLocked,  bool isBusy,  BiometricNotice notice,  int noticeCount,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _BiometricState() when $default != null:
return $default(_that.isSupported,_that.isEnabled,_that.isLocked,_that.isBusy,_that.notice,_that.noticeCount,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _BiometricState extends BiometricState {
  const _BiometricState({this.isSupported = false, this.isEnabled = false, this.isLocked = false, this.isBusy = false, this.notice = BiometricNotice.none, this.noticeCount = 0, this.message}): super._();
  

/// On in `config/<env>.json` and the phone has the hardware.
@override@JsonKey() final  bool isSupported;
/// The user turned on biometric login (and the app lock).
@override@JsonKey() final  bool isEnabled;
/// The lock screen covers the app.
@override@JsonKey() final  bool isLocked;
/// A prompt or request is running.
@override@JsonKey() final  bool isBusy;
@override@JsonKey() final  BiometricNotice notice;
/// Counts notices, so the same one twice is shown twice.
@override@JsonKey() final  int noticeCount;
@override final  String? message;

/// Create a copy of BiometricState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BiometricStateCopyWith<_BiometricState> get copyWith => __$BiometricStateCopyWithImpl<_BiometricState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BiometricState&&(identical(other.isSupported, isSupported) || other.isSupported == isSupported)&&(identical(other.isEnabled, isEnabled) || other.isEnabled == isEnabled)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.isBusy, isBusy) || other.isBusy == isBusy)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.noticeCount, noticeCount) || other.noticeCount == noticeCount)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isSupported,isEnabled,isLocked,isBusy,notice,noticeCount,message);
}

@override
String toString() {
    return 'BiometricState(isSupported: $isSupported, isEnabled: $isEnabled, isLocked: $isLocked, isBusy: $isBusy, notice: $notice, noticeCount: $noticeCount, message: $message)';
}


}

/// @nodoc
abstract mixin class _$BiometricStateCopyWith<$Res> implements $BiometricStateCopyWith<$Res> {
  factory _$BiometricStateCopyWith(_BiometricState value, $Res Function(_BiometricState) _then) = __$BiometricStateCopyWithImpl;
@override @useResult
$Res call({
 bool isSupported, bool isEnabled, bool isLocked, bool isBusy, BiometricNotice notice, int noticeCount, String? message
});




}
/// @nodoc
class __$BiometricStateCopyWithImpl<$Res>
    implements _$BiometricStateCopyWith<$Res> {
  __$BiometricStateCopyWithImpl(this._self, this._then);

  final _BiometricState _self;
  final $Res Function(_BiometricState) _then;

/// Create a copy of BiometricState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isSupported = null,Object? isEnabled = null,Object? isLocked = null,Object? isBusy = null,Object? notice = null,Object? noticeCount = null,Object? message = freezed,}) {
  return _then(_BiometricState(
isSupported: null == isSupported ? _self.isSupported : isSupported // ignore: cast_nullable_to_non_nullable
as bool,isEnabled: null == isEnabled ? _self.isEnabled : isEnabled // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,notice: null == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as BiometricNotice,noticeCount: null == noticeCount ? _self.noticeCount : noticeCount // ignore: cast_nullable_to_non_nullable
as int,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
