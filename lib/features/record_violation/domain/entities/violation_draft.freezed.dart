// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'violation_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ViolationDraft {

 String get id; ViolationCategory get category; Map<ViolationField, Object?> get values; RecordingStep get currentStep; DateTime get updatedAt;
/// Create a copy of ViolationDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ViolationDraftCopyWith<ViolationDraft> get copyWith => _$ViolationDraftCopyWithImpl<ViolationDraft>(this as ViolationDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ViolationDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ViolationDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.values, _this.values)&&(identical(other.currentStep, _this.currentStep) || other.currentStep == _this.currentStep)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as ViolationDraft;
  return Object.hash(runtimeType,_this.id,_this.category,const DeepCollectionEquality().hash(_this.values),_this.currentStep,_this.updatedAt);
}

@override
String toString() {
  final _this = this as ViolationDraft;
  return 'ViolationDraft(id: ${_this.id}, category: ${_this.category}, values: ${_this.values}, currentStep: ${_this.currentStep}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ViolationDraftCopyWith<$Res>  {
  factory $ViolationDraftCopyWith(ViolationDraft value, $Res Function(ViolationDraft) _then) = _$ViolationDraftCopyWithImpl;
@useResult
$Res call({
 String id, ViolationCategory category, Map<ViolationField, Object?> values, RecordingStep currentStep, DateTime updatedAt
});




}
/// @nodoc
class _$ViolationDraftCopyWithImpl<$Res>
    implements $ViolationDraftCopyWith<$Res> {
  _$ViolationDraftCopyWithImpl(this._self, this._then);

  final ViolationDraft _self;
  final $Res Function(ViolationDraft) _then;

/// Create a copy of ViolationDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? values = null,Object? currentStep = null,Object? updatedAt = null,}) {
  return _then(ViolationDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ViolationCategory,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as Map<ViolationField, Object?>,currentStep: null == currentStep ? _self.currentStep : currentStep // ignore: cast_nullable_to_non_nullable
as RecordingStep,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ViolationDraft].
extension ViolationDraftPatterns on ViolationDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ViolationDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ViolationDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ViolationDraft value)  $default,){
final _that = this;
switch (_that) {
case _ViolationDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ViolationDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ViolationDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ViolationCategory category,  Map<ViolationField, Object?> values,  RecordingStep currentStep,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ViolationDraft() when $default != null:
return $default(_that.id,_that.category,_that.values,_that.currentStep,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ViolationCategory category,  Map<ViolationField, Object?> values,  RecordingStep currentStep,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _ViolationDraft():
return $default(_that.id,_that.category,_that.values,_that.currentStep,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ViolationCategory category,  Map<ViolationField, Object?> values,  RecordingStep currentStep,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ViolationDraft() when $default != null:
return $default(_that.id,_that.category,_that.values,_that.currentStep,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _ViolationDraft extends ViolationDraft {
  const _ViolationDraft({required this.id, required this.category,  Map<ViolationField, Object?> values = const {}, this.currentStep = RecordingStep.type, required this.updatedAt}): _values = values,super._();
  

@override final  String id;
@override final  ViolationCategory category;
 final  Map<ViolationField, Object?> _values;
@override@JsonKey() Map<ViolationField, Object?> get values {
  if (_values is EqualUnmodifiableMapView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_values);
}

@override@JsonKey() final  RecordingStep currentStep;
@override final  DateTime updatedAt;

/// Create a copy of ViolationDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ViolationDraftCopyWith<_ViolationDraft> get copyWith => __$ViolationDraftCopyWithImpl<_ViolationDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ViolationDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.values, _values)&&(identical(other.currentStep, currentStep) || other.currentStep == currentStep)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,category,const DeepCollectionEquality().hash(_values),currentStep,updatedAt);
}

@override
String toString() {
    return 'ViolationDraft(id: $id, category: $category, values: $values, currentStep: $currentStep, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ViolationDraftCopyWith<$Res> implements $ViolationDraftCopyWith<$Res> {
  factory _$ViolationDraftCopyWith(_ViolationDraft value, $Res Function(_ViolationDraft) _then) = __$ViolationDraftCopyWithImpl;
@override @useResult
$Res call({
 String id, ViolationCategory category, Map<ViolationField, Object?> values, RecordingStep currentStep, DateTime updatedAt
});




}
/// @nodoc
class __$ViolationDraftCopyWithImpl<$Res>
    implements _$ViolationDraftCopyWith<$Res> {
  __$ViolationDraftCopyWithImpl(this._self, this._then);

  final _ViolationDraft _self;
  final $Res Function(_ViolationDraft) _then;

/// Create a copy of ViolationDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? values = null,Object? currentStep = null,Object? updatedAt = null,}) {
  return _then(_ViolationDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ViolationCategory,values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as Map<ViolationField, Object?>,currentStep: null == currentStep ? _self.currentStep : currentStep // ignore: cast_nullable_to_non_nullable
as RecordingStep,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
