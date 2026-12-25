// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'record_violation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecordViolationState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordViolationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RecordViolationState()';
}


}

/// @nodoc
class $RecordViolationStateCopyWith<$Res>  {
$RecordViolationStateCopyWith(RecordViolationState _, $Res Function(RecordViolationState) __);
}


/// Adds pattern-matching-related methods to [RecordViolationState].
extension RecordViolationStatePatterns on RecordViolationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RecordViolationLoading value)?  loading,TResult Function( RecordViolationEditing value)?  editing,TResult Function( RecordViolationFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RecordViolationLoading() when loading != null:
return loading(_that);case RecordViolationEditing() when editing != null:
return editing(_that);case RecordViolationFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RecordViolationLoading value)  loading,required TResult Function( RecordViolationEditing value)  editing,required TResult Function( RecordViolationFailure value)  failure,}){
final _that = this;
switch (_that) {
case RecordViolationLoading():
return loading(_that);case RecordViolationEditing():
return editing(_that);case RecordViolationFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RecordViolationLoading value)?  loading,TResult? Function( RecordViolationEditing value)?  editing,TResult? Function( RecordViolationFailure value)?  failure,}){
final _that = this;
switch (_that) {
case RecordViolationLoading() when loading != null:
return loading(_that);case RecordViolationEditing() when editing != null:
return editing(_that);case RecordViolationFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( ViolationDraft draft,  Codings codings,  RecordingStep step,  Set<RecordingStep> attemptedSteps,  int validationRound)?  editing,TResult Function( String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RecordViolationLoading() when loading != null:
return loading();case RecordViolationEditing() when editing != null:
return editing(_that.draft,_that.codings,_that.step,_that.attemptedSteps,_that.validationRound);case RecordViolationFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( ViolationDraft draft,  Codings codings,  RecordingStep step,  Set<RecordingStep> attemptedSteps,  int validationRound)  editing,required TResult Function( String message)  failure,}) {final _that = this;
switch (_that) {
case RecordViolationLoading():
return loading();case RecordViolationEditing():
return editing(_that.draft,_that.codings,_that.step,_that.attemptedSteps,_that.validationRound);case RecordViolationFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( ViolationDraft draft,  Codings codings,  RecordingStep step,  Set<RecordingStep> attemptedSteps,  int validationRound)?  editing,TResult? Function( String message)?  failure,}) {final _that = this;
switch (_that) {
case RecordViolationLoading() when loading != null:
return loading();case RecordViolationEditing() when editing != null:
return editing(_that.draft,_that.codings,_that.step,_that.attemptedSteps,_that.validationRound);case RecordViolationFailure() when failure != null:
return failure(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class RecordViolationLoading implements RecordViolationState {
  const RecordViolationLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordViolationLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RecordViolationState.loading()';
}


}




/// @nodoc


class RecordViolationEditing implements RecordViolationState {
  const RecordViolationEditing({required this.draft, required this.codings, required this.step,  Set<RecordingStep> attemptedSteps = const <RecordingStep>{}, this.validationRound = 0}): _attemptedSteps = attemptedSteps;
  

 final  ViolationDraft draft;
 final  Codings codings;
 final  RecordingStep step;
 final  Set<RecordingStep> _attemptedSteps;
@JsonKey() Set<RecordingStep> get attemptedSteps {
  if (_attemptedSteps is EqualUnmodifiableSetView) return _attemptedSteps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_attemptedSteps);
}

@JsonKey() final  int validationRound;

/// Create a copy of RecordViolationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecordViolationEditingCopyWith<RecordViolationEditing> get copyWith => _$RecordViolationEditingCopyWithImpl<RecordViolationEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordViolationEditing&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.codings, codings) || other.codings == codings)&&(identical(other.step, step) || other.step == step)&&const DeepCollectionEquality().equals(other.attemptedSteps, _attemptedSteps)&&(identical(other.validationRound, validationRound) || other.validationRound == validationRound));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft,codings,step,const DeepCollectionEquality().hash(_attemptedSteps),validationRound);
}

@override
String toString() {
    return 'RecordViolationState.editing(draft: $draft, codings: $codings, step: $step, attemptedSteps: $attemptedSteps, validationRound: $validationRound)';
}


}

/// @nodoc
abstract mixin class $RecordViolationEditingCopyWith<$Res> implements $RecordViolationStateCopyWith<$Res> {
  factory $RecordViolationEditingCopyWith(RecordViolationEditing value, $Res Function(RecordViolationEditing) _then) = _$RecordViolationEditingCopyWithImpl;
@useResult
$Res call({
 ViolationDraft draft, Codings codings, RecordingStep step, Set<RecordingStep> attemptedSteps, int validationRound
});


$ViolationDraftCopyWith<$Res> get draft;

}
/// @nodoc
class _$RecordViolationEditingCopyWithImpl<$Res>
    implements $RecordViolationEditingCopyWith<$Res> {
  _$RecordViolationEditingCopyWithImpl(this._self, this._then);

  final RecordViolationEditing _self;
  final $Res Function(RecordViolationEditing) _then;

/// Create a copy of RecordViolationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? codings = null,Object? step = null,Object? attemptedSteps = null,Object? validationRound = null,}) {
  return _then(RecordViolationEditing(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ViolationDraft,codings: null == codings ? _self.codings : codings // ignore: cast_nullable_to_non_nullable
as Codings,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as RecordingStep,attemptedSteps: null == attemptedSteps ? _self._attemptedSteps : attemptedSteps // ignore: cast_nullable_to_non_nullable
as Set<RecordingStep>,validationRound: null == validationRound ? _self.validationRound : validationRound // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of RecordViolationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ViolationDraftCopyWith<$Res> get draft {
  
  return $ViolationDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}

/// @nodoc


class RecordViolationFailure implements RecordViolationState {
  const RecordViolationFailure(this.message);
  

 final  String message;

/// Create a copy of RecordViolationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecordViolationFailureCopyWith<RecordViolationFailure> get copyWith => _$RecordViolationFailureCopyWithImpl<RecordViolationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecordViolationFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'RecordViolationState.failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $RecordViolationFailureCopyWith<$Res> implements $RecordViolationStateCopyWith<$Res> {
  factory $RecordViolationFailureCopyWith(RecordViolationFailure value, $Res Function(RecordViolationFailure) _then) = _$RecordViolationFailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$RecordViolationFailureCopyWithImpl<$Res>
    implements $RecordViolationFailureCopyWith<$Res> {
  _$RecordViolationFailureCopyWithImpl(this._self, this._then);

  final RecordViolationFailure _self;
  final $Res Function(RecordViolationFailure) _then;

/// Create a copy of RecordViolationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(RecordViolationFailure(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
