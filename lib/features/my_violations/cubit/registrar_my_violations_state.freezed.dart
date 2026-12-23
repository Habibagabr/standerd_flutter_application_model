// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'registrar_my_violations_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RegistrarMyViolationsState {

 ViolationFilter get filter;
/// Create a copy of RegistrarMyViolationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrarMyViolationsStateCopyWith<RegistrarMyViolationsState> get copyWith => _$RegistrarMyViolationsStateCopyWithImpl<RegistrarMyViolationsState>(this as RegistrarMyViolationsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RegistrarMyViolationsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrarMyViolationsState&&(identical(other.filter, _this.filter) || other.filter == _this.filter));
}


@override
int get hashCode {
  final _this = this as RegistrarMyViolationsState;
  return Object.hash(runtimeType,_this.filter);
}

@override
String toString() {
  final _this = this as RegistrarMyViolationsState;
  return 'RegistrarMyViolationsState(filter: ${_this.filter})';
}


}

/// @nodoc
abstract mixin class $RegistrarMyViolationsStateCopyWith<$Res>  {
  factory $RegistrarMyViolationsStateCopyWith(RegistrarMyViolationsState value, $Res Function(RegistrarMyViolationsState) _then) = _$RegistrarMyViolationsStateCopyWithImpl;
@useResult
$Res call({
 ViolationFilter filter
});




}
/// @nodoc
class _$RegistrarMyViolationsStateCopyWithImpl<$Res>
    implements $RegistrarMyViolationsStateCopyWith<$Res> {
  _$RegistrarMyViolationsStateCopyWithImpl(this._self, this._then);

  final RegistrarMyViolationsState _self;
  final $Res Function(RegistrarMyViolationsState) _then;

/// Create a copy of RegistrarMyViolationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,}) {
  return _then(_self.copyWith(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ViolationFilter,
  ));
}

}


/// Adds pattern-matching-related methods to [RegistrarMyViolationsState].
extension RegistrarMyViolationsStatePatterns on RegistrarMyViolationsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RegistrarMyViolationsLoading value)?  loading,TResult Function( RegistrarMyViolationsLoaded value)?  loaded,TResult Function( RegistrarMyViolationsFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RegistrarMyViolationsLoading() when loading != null:
return loading(_that);case RegistrarMyViolationsLoaded() when loaded != null:
return loaded(_that);case RegistrarMyViolationsFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RegistrarMyViolationsLoading value)  loading,required TResult Function( RegistrarMyViolationsLoaded value)  loaded,required TResult Function( RegistrarMyViolationsFailure value)  failure,}){
final _that = this;
switch (_that) {
case RegistrarMyViolationsLoading():
return loading(_that);case RegistrarMyViolationsLoaded():
return loaded(_that);case RegistrarMyViolationsFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RegistrarMyViolationsLoading value)?  loading,TResult? Function( RegistrarMyViolationsLoaded value)?  loaded,TResult? Function( RegistrarMyViolationsFailure value)?  failure,}){
final _that = this;
switch (_that) {
case RegistrarMyViolationsLoading() when loading != null:
return loading(_that);case RegistrarMyViolationsLoaded() when loaded != null:
return loaded(_that);case RegistrarMyViolationsFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ViolationFilter filter)?  loading,TResult Function( ViolationFilter filter,  Map<ViolationFilter, List<ViolationItem>> lists,  List<ViolationItem> completed)?  loaded,TResult Function( ViolationFilter filter,  String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RegistrarMyViolationsLoading() when loading != null:
return loading(_that.filter);case RegistrarMyViolationsLoaded() when loaded != null:
return loaded(_that.filter,_that.lists,_that.completed);case RegistrarMyViolationsFailure() when failure != null:
return failure(_that.filter,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ViolationFilter filter)  loading,required TResult Function( ViolationFilter filter,  Map<ViolationFilter, List<ViolationItem>> lists,  List<ViolationItem> completed)  loaded,required TResult Function( ViolationFilter filter,  String message)  failure,}) {final _that = this;
switch (_that) {
case RegistrarMyViolationsLoading():
return loading(_that.filter);case RegistrarMyViolationsLoaded():
return loaded(_that.filter,_that.lists,_that.completed);case RegistrarMyViolationsFailure():
return failure(_that.filter,_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ViolationFilter filter)?  loading,TResult? Function( ViolationFilter filter,  Map<ViolationFilter, List<ViolationItem>> lists,  List<ViolationItem> completed)?  loaded,TResult? Function( ViolationFilter filter,  String message)?  failure,}) {final _that = this;
switch (_that) {
case RegistrarMyViolationsLoading() when loading != null:
return loading(_that.filter);case RegistrarMyViolationsLoaded() when loaded != null:
return loaded(_that.filter,_that.lists,_that.completed);case RegistrarMyViolationsFailure() when failure != null:
return failure(_that.filter,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class RegistrarMyViolationsLoading implements RegistrarMyViolationsState {
  const RegistrarMyViolationsLoading({required this.filter});
  

@override final  ViolationFilter filter;

/// Create a copy of RegistrarMyViolationsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrarMyViolationsLoadingCopyWith<RegistrarMyViolationsLoading> get copyWith => _$RegistrarMyViolationsLoadingCopyWithImpl<RegistrarMyViolationsLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrarMyViolationsLoading&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter);
}

@override
String toString() {
    return 'RegistrarMyViolationsState.loading(filter: $filter)';
}


}

/// @nodoc
abstract mixin class $RegistrarMyViolationsLoadingCopyWith<$Res> implements $RegistrarMyViolationsStateCopyWith<$Res> {
  factory $RegistrarMyViolationsLoadingCopyWith(RegistrarMyViolationsLoading value, $Res Function(RegistrarMyViolationsLoading) _then) = _$RegistrarMyViolationsLoadingCopyWithImpl;
@override @useResult
$Res call({
 ViolationFilter filter
});




}
/// @nodoc
class _$RegistrarMyViolationsLoadingCopyWithImpl<$Res>
    implements $RegistrarMyViolationsLoadingCopyWith<$Res> {
  _$RegistrarMyViolationsLoadingCopyWithImpl(this._self, this._then);

  final RegistrarMyViolationsLoading _self;
  final $Res Function(RegistrarMyViolationsLoading) _then;

/// Create a copy of RegistrarMyViolationsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,}) {
  return _then(RegistrarMyViolationsLoading(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ViolationFilter,
  ));
}


}

/// @nodoc


class RegistrarMyViolationsLoaded implements RegistrarMyViolationsState {
  const RegistrarMyViolationsLoaded({required this.filter, required  Map<ViolationFilter, List<ViolationItem>> lists, required  List<ViolationItem> completed}): _lists = lists,_completed = completed;
  

@override final  ViolationFilter filter;
 final  Map<ViolationFilter, List<ViolationItem>> _lists;
 Map<ViolationFilter, List<ViolationItem>> get lists {
  if (_lists is EqualUnmodifiableMapView) return _lists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_lists);
}

 final  List<ViolationItem> _completed;
 List<ViolationItem> get completed {
  if (_completed is EqualUnmodifiableListView) return _completed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_completed);
}


/// Create a copy of RegistrarMyViolationsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrarMyViolationsLoadedCopyWith<RegistrarMyViolationsLoaded> get copyWith => _$RegistrarMyViolationsLoadedCopyWithImpl<RegistrarMyViolationsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrarMyViolationsLoaded&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other.lists, _lists)&&const DeepCollectionEquality().equals(other.completed, _completed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,const DeepCollectionEquality().hash(_lists),const DeepCollectionEquality().hash(_completed));
}

@override
String toString() {
    return 'RegistrarMyViolationsState.loaded(filter: $filter, lists: $lists, completed: $completed)';
}


}

/// @nodoc
abstract mixin class $RegistrarMyViolationsLoadedCopyWith<$Res> implements $RegistrarMyViolationsStateCopyWith<$Res> {
  factory $RegistrarMyViolationsLoadedCopyWith(RegistrarMyViolationsLoaded value, $Res Function(RegistrarMyViolationsLoaded) _then) = _$RegistrarMyViolationsLoadedCopyWithImpl;
@override @useResult
$Res call({
 ViolationFilter filter, Map<ViolationFilter, List<ViolationItem>> lists, List<ViolationItem> completed
});




}
/// @nodoc
class _$RegistrarMyViolationsLoadedCopyWithImpl<$Res>
    implements $RegistrarMyViolationsLoadedCopyWith<$Res> {
  _$RegistrarMyViolationsLoadedCopyWithImpl(this._self, this._then);

  final RegistrarMyViolationsLoaded _self;
  final $Res Function(RegistrarMyViolationsLoaded) _then;

/// Create a copy of RegistrarMyViolationsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? lists = null,Object? completed = null,}) {
  return _then(RegistrarMyViolationsLoaded(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ViolationFilter,lists: null == lists ? _self._lists : lists // ignore: cast_nullable_to_non_nullable
as Map<ViolationFilter, List<ViolationItem>>,completed: null == completed ? _self._completed : completed // ignore: cast_nullable_to_non_nullable
as List<ViolationItem>,
  ));
}


}

/// @nodoc


class RegistrarMyViolationsFailure implements RegistrarMyViolationsState {
  const RegistrarMyViolationsFailure({required this.filter, required this.message});
  

@override final  ViolationFilter filter;
 final  String message;

/// Create a copy of RegistrarMyViolationsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrarMyViolationsFailureCopyWith<RegistrarMyViolationsFailure> get copyWith => _$RegistrarMyViolationsFailureCopyWithImpl<RegistrarMyViolationsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrarMyViolationsFailure&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,message);
}

@override
String toString() {
    return 'RegistrarMyViolationsState.failure(filter: $filter, message: $message)';
}


}

/// @nodoc
abstract mixin class $RegistrarMyViolationsFailureCopyWith<$Res> implements $RegistrarMyViolationsStateCopyWith<$Res> {
  factory $RegistrarMyViolationsFailureCopyWith(RegistrarMyViolationsFailure value, $Res Function(RegistrarMyViolationsFailure) _then) = _$RegistrarMyViolationsFailureCopyWithImpl;
@override @useResult
$Res call({
 ViolationFilter filter, String message
});




}
/// @nodoc
class _$RegistrarMyViolationsFailureCopyWithImpl<$Res>
    implements $RegistrarMyViolationsFailureCopyWith<$Res> {
  _$RegistrarMyViolationsFailureCopyWithImpl(this._self, this._then);

  final RegistrarMyViolationsFailure _self;
  final $Res Function(RegistrarMyViolationsFailure) _then;

/// Create a copy of RegistrarMyViolationsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? message = null,}) {
  return _then(RegistrarMyViolationsFailure(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ViolationFilter,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
