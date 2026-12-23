import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/domain/entities/violation_item.dart';
import '../../../shared/domain/enums/violation_filter.dart';

part 'registrar_my_violations_state.freezed.dart';

@freezed
sealed class RegistrarMyViolationsState with _$RegistrarMyViolationsState {
  const factory RegistrarMyViolationsState.loading({
    required ViolationFilter filter,
  }) = RegistrarMyViolationsLoading;

  const factory RegistrarMyViolationsState.loaded({
    required ViolationFilter filter,
    required Map<ViolationFilter, List<ViolationItem>> lists,
    required List<ViolationItem> completed,
  }) = RegistrarMyViolationsLoaded;

  const factory RegistrarMyViolationsState.failure({
    required ViolationFilter filter,
    required String message,
  }) = RegistrarMyViolationsFailure;
}
