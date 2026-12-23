// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'violation_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ViolationItem {

 String get id; String? get number; String? get tempNumber; ViolationCategory get category; String get typeName; ViolationStage get stage; DateTime get createdAt; String? get returnReason; DateTime? get returnedAt; String? get offenderName; String? get subscriptionNumber; String? get address; int? get draftStep; double? get estimatedValue;
/// Create a copy of ViolationItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ViolationItemCopyWith<ViolationItem> get copyWith => _$ViolationItemCopyWithImpl<ViolationItem>(this as ViolationItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ViolationItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ViolationItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.tempNumber, _this.tempNumber) || other.tempNumber == _this.tempNumber)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.typeName, _this.typeName) || other.typeName == _this.typeName)&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.returnReason, _this.returnReason) || other.returnReason == _this.returnReason)&&(identical(other.returnedAt, _this.returnedAt) || other.returnedAt == _this.returnedAt)&&(identical(other.offenderName, _this.offenderName) || other.offenderName == _this.offenderName)&&(identical(other.subscriptionNumber, _this.subscriptionNumber) || other.subscriptionNumber == _this.subscriptionNumber)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.draftStep, _this.draftStep) || other.draftStep == _this.draftStep)&&(identical(other.estimatedValue, _this.estimatedValue) || other.estimatedValue == _this.estimatedValue));
}


@override
int get hashCode {
  final _this = this as ViolationItem;
  return Object.hash(runtimeType,_this.id,_this.number,_this.tempNumber,_this.category,_this.typeName,_this.stage,_this.createdAt,_this.returnReason,_this.returnedAt,_this.offenderName,_this.subscriptionNumber,_this.address,_this.draftStep,_this.estimatedValue);
}

@override
String toString() {
  final _this = this as ViolationItem;
  return 'ViolationItem(id: ${_this.id}, number: ${_this.number}, tempNumber: ${_this.tempNumber}, category: ${_this.category}, typeName: ${_this.typeName}, stage: ${_this.stage}, createdAt: ${_this.createdAt}, returnReason: ${_this.returnReason}, returnedAt: ${_this.returnedAt}, offenderName: ${_this.offenderName}, subscriptionNumber: ${_this.subscriptionNumber}, address: ${_this.address}, draftStep: ${_this.draftStep}, estimatedValue: ${_this.estimatedValue})';
}


}

/// @nodoc
abstract mixin class $ViolationItemCopyWith<$Res>  {
  factory $ViolationItemCopyWith(ViolationItem value, $Res Function(ViolationItem) _then) = _$ViolationItemCopyWithImpl;
@useResult
$Res call({
 String id, String? number, String? tempNumber, ViolationCategory category, String typeName, ViolationStage stage, DateTime createdAt, String? returnReason, DateTime? returnedAt, String? offenderName, String? subscriptionNumber, String? address, int? draftStep, double? estimatedValue
});




}
/// @nodoc
class _$ViolationItemCopyWithImpl<$Res>
    implements $ViolationItemCopyWith<$Res> {
  _$ViolationItemCopyWithImpl(this._self, this._then);

  final ViolationItem _self;
  final $Res Function(ViolationItem) _then;

/// Create a copy of ViolationItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = freezed,Object? tempNumber = freezed,Object? category = null,Object? typeName = null,Object? stage = null,Object? createdAt = null,Object? returnReason = freezed,Object? returnedAt = freezed,Object? offenderName = freezed,Object? subscriptionNumber = freezed,Object? address = freezed,Object? draftStep = freezed,Object? estimatedValue = freezed,}) {
  return _then(ViolationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String?,tempNumber: freezed == tempNumber ? _self.tempNumber : tempNumber // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ViolationCategory,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as ViolationStage,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,returnReason: freezed == returnReason ? _self.returnReason : returnReason // ignore: cast_nullable_to_non_nullable
as String?,returnedAt: freezed == returnedAt ? _self.returnedAt : returnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,offenderName: freezed == offenderName ? _self.offenderName : offenderName // ignore: cast_nullable_to_non_nullable
as String?,subscriptionNumber: freezed == subscriptionNumber ? _self.subscriptionNumber : subscriptionNumber // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,draftStep: freezed == draftStep ? _self.draftStep : draftStep // ignore: cast_nullable_to_non_nullable
as int?,estimatedValue: freezed == estimatedValue ? _self.estimatedValue : estimatedValue // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ViolationItem].
extension ViolationItemPatterns on ViolationItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ViolationItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ViolationItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ViolationItem value)  $default,){
final _that = this;
switch (_that) {
case _ViolationItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ViolationItem value)?  $default,){
final _that = this;
switch (_that) {
case _ViolationItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? number,  String? tempNumber,  ViolationCategory category,  String typeName,  ViolationStage stage,  DateTime createdAt,  String? returnReason,  DateTime? returnedAt,  String? offenderName,  String? subscriptionNumber,  String? address,  int? draftStep,  double? estimatedValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ViolationItem() when $default != null:
return $default(_that.id,_that.number,_that.tempNumber,_that.category,_that.typeName,_that.stage,_that.createdAt,_that.returnReason,_that.returnedAt,_that.offenderName,_that.subscriptionNumber,_that.address,_that.draftStep,_that.estimatedValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? number,  String? tempNumber,  ViolationCategory category,  String typeName,  ViolationStage stage,  DateTime createdAt,  String? returnReason,  DateTime? returnedAt,  String? offenderName,  String? subscriptionNumber,  String? address,  int? draftStep,  double? estimatedValue)  $default,) {final _that = this;
switch (_that) {
case _ViolationItem():
return $default(_that.id,_that.number,_that.tempNumber,_that.category,_that.typeName,_that.stage,_that.createdAt,_that.returnReason,_that.returnedAt,_that.offenderName,_that.subscriptionNumber,_that.address,_that.draftStep,_that.estimatedValue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? number,  String? tempNumber,  ViolationCategory category,  String typeName,  ViolationStage stage,  DateTime createdAt,  String? returnReason,  DateTime? returnedAt,  String? offenderName,  String? subscriptionNumber,  String? address,  int? draftStep,  double? estimatedValue)?  $default,) {final _that = this;
switch (_that) {
case _ViolationItem() when $default != null:
return $default(_that.id,_that.number,_that.tempNumber,_that.category,_that.typeName,_that.stage,_that.createdAt,_that.returnReason,_that.returnedAt,_that.offenderName,_that.subscriptionNumber,_that.address,_that.draftStep,_that.estimatedValue);case _:
  return null;

}
}

}

/// @nodoc


class _ViolationItem extends ViolationItem {
  const _ViolationItem({required this.id, this.number, this.tempNumber, required this.category, required this.typeName, required this.stage, required this.createdAt, this.returnReason, this.returnedAt, this.offenderName, this.subscriptionNumber, this.address, this.draftStep, this.estimatedValue}): super._();
  

@override final  String id;
@override final  String? number;
@override final  String? tempNumber;
@override final  ViolationCategory category;
@override final  String typeName;
@override final  ViolationStage stage;
@override final  DateTime createdAt;
@override final  String? returnReason;
@override final  DateTime? returnedAt;
@override final  String? offenderName;
@override final  String? subscriptionNumber;
@override final  String? address;
@override final  int? draftStep;
@override final  double? estimatedValue;

/// Create a copy of ViolationItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ViolationItemCopyWith<_ViolationItem> get copyWith => __$ViolationItemCopyWithImpl<_ViolationItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ViolationItem&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.tempNumber, tempNumber) || other.tempNumber == tempNumber)&&(identical(other.category, category) || other.category == category)&&(identical(other.typeName, typeName) || other.typeName == typeName)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.returnReason, returnReason) || other.returnReason == returnReason)&&(identical(other.returnedAt, returnedAt) || other.returnedAt == returnedAt)&&(identical(other.offenderName, offenderName) || other.offenderName == offenderName)&&(identical(other.subscriptionNumber, subscriptionNumber) || other.subscriptionNumber == subscriptionNumber)&&(identical(other.address, address) || other.address == address)&&(identical(other.draftStep, draftStep) || other.draftStep == draftStep)&&(identical(other.estimatedValue, estimatedValue) || other.estimatedValue == estimatedValue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,number,tempNumber,category,typeName,stage,createdAt,returnReason,returnedAt,offenderName,subscriptionNumber,address,draftStep,estimatedValue);
}

@override
String toString() {
    return 'ViolationItem(id: $id, number: $number, tempNumber: $tempNumber, category: $category, typeName: $typeName, stage: $stage, createdAt: $createdAt, returnReason: $returnReason, returnedAt: $returnedAt, offenderName: $offenderName, subscriptionNumber: $subscriptionNumber, address: $address, draftStep: $draftStep, estimatedValue: $estimatedValue)';
}


}

/// @nodoc
abstract mixin class _$ViolationItemCopyWith<$Res> implements $ViolationItemCopyWith<$Res> {
  factory _$ViolationItemCopyWith(_ViolationItem value, $Res Function(_ViolationItem) _then) = __$ViolationItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String? number, String? tempNumber, ViolationCategory category, String typeName, ViolationStage stage, DateTime createdAt, String? returnReason, DateTime? returnedAt, String? offenderName, String? subscriptionNumber, String? address, int? draftStep, double? estimatedValue
});




}
/// @nodoc
class __$ViolationItemCopyWithImpl<$Res>
    implements _$ViolationItemCopyWith<$Res> {
  __$ViolationItemCopyWithImpl(this._self, this._then);

  final _ViolationItem _self;
  final $Res Function(_ViolationItem) _then;

/// Create a copy of ViolationItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = freezed,Object? tempNumber = freezed,Object? category = null,Object? typeName = null,Object? stage = null,Object? createdAt = null,Object? returnReason = freezed,Object? returnedAt = freezed,Object? offenderName = freezed,Object? subscriptionNumber = freezed,Object? address = freezed,Object? draftStep = freezed,Object? estimatedValue = freezed,}) {
  return _then(_ViolationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String?,tempNumber: freezed == tempNumber ? _self.tempNumber : tempNumber // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ViolationCategory,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as ViolationStage,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,returnReason: freezed == returnReason ? _self.returnReason : returnReason // ignore: cast_nullable_to_non_nullable
as String?,returnedAt: freezed == returnedAt ? _self.returnedAt : returnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,offenderName: freezed == offenderName ? _self.offenderName : offenderName // ignore: cast_nullable_to_non_nullable
as String?,subscriptionNumber: freezed == subscriptionNumber ? _self.subscriptionNumber : subscriptionNumber // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,draftStep: freezed == draftStep ? _self.draftStep : draftStep // ignore: cast_nullable_to_non_nullable
as int?,estimatedValue: freezed == estimatedValue ? _self.estimatedValue : estimatedValue // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
