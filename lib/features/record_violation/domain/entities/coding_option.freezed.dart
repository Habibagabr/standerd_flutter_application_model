// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coding_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CodingOption {

 String get code; String get label; String? get parentCode;
/// Create a copy of CodingOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodingOptionCopyWith<CodingOption> get copyWith => _$CodingOptionCopyWithImpl<CodingOption>(this as CodingOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CodingOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodingOption&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.parentCode, _this.parentCode) || other.parentCode == _this.parentCode));
}


@override
int get hashCode {
  final _this = this as CodingOption;
  return Object.hash(runtimeType,_this.code,_this.label,_this.parentCode);
}

@override
String toString() {
  final _this = this as CodingOption;
  return 'CodingOption(code: ${_this.code}, label: ${_this.label}, parentCode: ${_this.parentCode})';
}


}

/// @nodoc
abstract mixin class $CodingOptionCopyWith<$Res>  {
  factory $CodingOptionCopyWith(CodingOption value, $Res Function(CodingOption) _then) = _$CodingOptionCopyWithImpl;
@useResult
$Res call({
 String code, String label, String? parentCode
});




}
/// @nodoc
class _$CodingOptionCopyWithImpl<$Res>
    implements $CodingOptionCopyWith<$Res> {
  _$CodingOptionCopyWithImpl(this._self, this._then);

  final CodingOption _self;
  final $Res Function(CodingOption) _then;

/// Create a copy of CodingOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? label = null,Object? parentCode = freezed,}) {
  return _then(CodingOption(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,parentCode: freezed == parentCode ? _self.parentCode : parentCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CodingOption].
extension CodingOptionPatterns on CodingOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodingOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodingOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodingOption value)  $default,){
final _that = this;
switch (_that) {
case _CodingOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodingOption value)?  $default,){
final _that = this;
switch (_that) {
case _CodingOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String label,  String? parentCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodingOption() when $default != null:
return $default(_that.code,_that.label,_that.parentCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String label,  String? parentCode)  $default,) {final _that = this;
switch (_that) {
case _CodingOption():
return $default(_that.code,_that.label,_that.parentCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String label,  String? parentCode)?  $default,) {final _that = this;
switch (_that) {
case _CodingOption() when $default != null:
return $default(_that.code,_that.label,_that.parentCode);case _:
  return null;

}
}

}

/// @nodoc


class _CodingOption implements CodingOption {
  const _CodingOption({required this.code, required this.label, this.parentCode});
  

@override final  String code;
@override final  String label;
@override final  String? parentCode;

/// Create a copy of CodingOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodingOptionCopyWith<_CodingOption> get copyWith => __$CodingOptionCopyWithImpl<_CodingOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodingOption&&(identical(other.code, code) || other.code == code)&&(identical(other.label, label) || other.label == label)&&(identical(other.parentCode, parentCode) || other.parentCode == parentCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,label,parentCode);
}

@override
String toString() {
    return 'CodingOption(code: $code, label: $label, parentCode: $parentCode)';
}


}

/// @nodoc
abstract mixin class _$CodingOptionCopyWith<$Res> implements $CodingOptionCopyWith<$Res> {
  factory _$CodingOptionCopyWith(_CodingOption value, $Res Function(_CodingOption) _then) = __$CodingOptionCopyWithImpl;
@override @useResult
$Res call({
 String code, String label, String? parentCode
});




}
/// @nodoc
class __$CodingOptionCopyWithImpl<$Res>
    implements _$CodingOptionCopyWith<$Res> {
  __$CodingOptionCopyWithImpl(this._self, this._then);

  final _CodingOption _self;
  final $Res Function(_CodingOption) _then;

/// Create a copy of CodingOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? label = null,Object? parentCode = freezed,}) {
  return _then(_CodingOption(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,parentCode: freezed == parentCode ? _self.parentCode : parentCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
