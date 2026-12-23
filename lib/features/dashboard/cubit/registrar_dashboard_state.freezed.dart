// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'registrar_dashboard_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RegistrarDashboardState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrarDashboardState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrarDashboardState()';
}


}

/// @nodoc
class $RegistrarDashboardStateCopyWith<$Res>  {
$RegistrarDashboardStateCopyWith(RegistrarDashboardState _, $Res Function(RegistrarDashboardState) __);
}


/// Adds pattern-matching-related methods to [RegistrarDashboardState].
extension RegistrarDashboardStatePatterns on RegistrarDashboardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RegistrarDashboardLoading value)?  loading,TResult Function( RegistrarDashboardLoaded value)?  loaded,TResult Function( RegistrarDashboardFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RegistrarDashboardLoading() when loading != null:
return loading(_that);case RegistrarDashboardLoaded() when loaded != null:
return loaded(_that);case RegistrarDashboardFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RegistrarDashboardLoading value)  loading,required TResult Function( RegistrarDashboardLoaded value)  loaded,required TResult Function( RegistrarDashboardFailure value)  failure,}){
final _that = this;
switch (_that) {
case RegistrarDashboardLoading():
return loading(_that);case RegistrarDashboardLoaded():
return loaded(_that);case RegistrarDashboardFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RegistrarDashboardLoading value)?  loading,TResult? Function( RegistrarDashboardLoaded value)?  loaded,TResult? Function( RegistrarDashboardFailure value)?  failure,}){
final _that = this;
switch (_that) {
case RegistrarDashboardLoading() when loading != null:
return loading(_that);case RegistrarDashboardLoaded() when loaded != null:
return loaded(_that);case RegistrarDashboardFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<ViolationItem> pendingSync,  List<ViolationItem> returned,  List<ViolationItem> drafts,  List<ViolationItem> all)?  loaded,TResult Function( String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RegistrarDashboardLoading() when loading != null:
return loading();case RegistrarDashboardLoaded() when loaded != null:
return loaded(_that.pendingSync,_that.returned,_that.drafts,_that.all);case RegistrarDashboardFailure() when failure != null:
return failure(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<ViolationItem> pendingSync,  List<ViolationItem> returned,  List<ViolationItem> drafts,  List<ViolationItem> all)  loaded,required TResult Function( String message)  failure,}) {final _that = this;
switch (_that) {
case RegistrarDashboardLoading():
return loading();case RegistrarDashboardLoaded():
return loaded(_that.pendingSync,_that.returned,_that.drafts,_that.all);case RegistrarDashboardFailure():
return failure(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<ViolationItem> pendingSync,  List<ViolationItem> returned,  List<ViolationItem> drafts,  List<ViolationItem> all)?  loaded,TResult? Function( String message)?  failure,}) {final _that = this;
switch (_that) {
case RegistrarDashboardLoading() when loading != null:
return loading();case RegistrarDashboardLoaded() when loaded != null:
return loaded(_that.pendingSync,_that.returned,_that.drafts,_that.all);case RegistrarDashboardFailure() when failure != null:
return failure(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class RegistrarDashboardLoading implements RegistrarDashboardState {
  const RegistrarDashboardLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrarDashboardLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RegistrarDashboardState.loading()';
}


}




/// @nodoc


class RegistrarDashboardLoaded implements RegistrarDashboardState {
  const RegistrarDashboardLoaded({required  List<ViolationItem> pendingSync, required  List<ViolationItem> returned, required  List<ViolationItem> drafts, required  List<ViolationItem> all}): _pendingSync = pendingSync,_returned = returned,_drafts = drafts,_all = all;
  

 final  List<ViolationItem> _pendingSync;
 List<ViolationItem> get pendingSync {
  if (_pendingSync is EqualUnmodifiableListView) return _pendingSync;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingSync);
}

 final  List<ViolationItem> _returned;
 List<ViolationItem> get returned {
  if (_returned is EqualUnmodifiableListView) return _returned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_returned);
}

 final  List<ViolationItem> _drafts;
 List<ViolationItem> get drafts {
  if (_drafts is EqualUnmodifiableListView) return _drafts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drafts);
}

 final  List<ViolationItem> _all;
 List<ViolationItem> get all {
  if (_all is EqualUnmodifiableListView) return _all;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_all);
}


/// Create a copy of RegistrarDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrarDashboardLoadedCopyWith<RegistrarDashboardLoaded> get copyWith => _$RegistrarDashboardLoadedCopyWithImpl<RegistrarDashboardLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrarDashboardLoaded&&const DeepCollectionEquality().equals(other.pendingSync, _pendingSync)&&const DeepCollectionEquality().equals(other.returned, _returned)&&const DeepCollectionEquality().equals(other.drafts, _drafts)&&const DeepCollectionEquality().equals(other.all, _all));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_pendingSync),const DeepCollectionEquality().hash(_returned),const DeepCollectionEquality().hash(_drafts),const DeepCollectionEquality().hash(_all));
}

@override
String toString() {
    return 'RegistrarDashboardState.loaded(pendingSync: $pendingSync, returned: $returned, drafts: $drafts, all: $all)';
}


}

/// @nodoc
abstract mixin class $RegistrarDashboardLoadedCopyWith<$Res> implements $RegistrarDashboardStateCopyWith<$Res> {
  factory $RegistrarDashboardLoadedCopyWith(RegistrarDashboardLoaded value, $Res Function(RegistrarDashboardLoaded) _then) = _$RegistrarDashboardLoadedCopyWithImpl;
@useResult
$Res call({
 List<ViolationItem> pendingSync, List<ViolationItem> returned, List<ViolationItem> drafts, List<ViolationItem> all
});




}
/// @nodoc
class _$RegistrarDashboardLoadedCopyWithImpl<$Res>
    implements $RegistrarDashboardLoadedCopyWith<$Res> {
  _$RegistrarDashboardLoadedCopyWithImpl(this._self, this._then);

  final RegistrarDashboardLoaded _self;
  final $Res Function(RegistrarDashboardLoaded) _then;

/// Create a copy of RegistrarDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? pendingSync = null,Object? returned = null,Object? drafts = null,Object? all = null,}) {
  return _then(RegistrarDashboardLoaded(
pendingSync: null == pendingSync ? _self._pendingSync : pendingSync // ignore: cast_nullable_to_non_nullable
as List<ViolationItem>,returned: null == returned ? _self._returned : returned // ignore: cast_nullable_to_non_nullable
as List<ViolationItem>,drafts: null == drafts ? _self._drafts : drafts // ignore: cast_nullable_to_non_nullable
as List<ViolationItem>,all: null == all ? _self._all : all // ignore: cast_nullable_to_non_nullable
as List<ViolationItem>,
  ));
}


}

/// @nodoc


class RegistrarDashboardFailure implements RegistrarDashboardState {
  const RegistrarDashboardFailure(this.message);
  

 final  String message;

/// Create a copy of RegistrarDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrarDashboardFailureCopyWith<RegistrarDashboardFailure> get copyWith => _$RegistrarDashboardFailureCopyWithImpl<RegistrarDashboardFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrarDashboardFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'RegistrarDashboardState.failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $RegistrarDashboardFailureCopyWith<$Res> implements $RegistrarDashboardStateCopyWith<$Res> {
  factory $RegistrarDashboardFailureCopyWith(RegistrarDashboardFailure value, $Res Function(RegistrarDashboardFailure) _then) = _$RegistrarDashboardFailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$RegistrarDashboardFailureCopyWithImpl<$Res>
    implements $RegistrarDashboardFailureCopyWith<$Res> {
  _$RegistrarDashboardFailureCopyWithImpl(this._self, this._then);

  final RegistrarDashboardFailure _self;
  final $Res Function(RegistrarDashboardFailure) _then;

/// Create a copy of RegistrarDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(RegistrarDashboardFailure(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
