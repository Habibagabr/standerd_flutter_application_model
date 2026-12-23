import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/domain/entities/violation_item.dart';

part 'registrar_dashboard_state.freezed.dart';

@freezed
sealed class RegistrarDashboardState with _$RegistrarDashboardState {
  const factory RegistrarDashboardState.loading() = RegistrarDashboardLoading;

  const factory RegistrarDashboardState.loaded({
    required List<ViolationItem> pendingSync,
    required List<ViolationItem> returned,
    required List<ViolationItem> drafts,
    required List<ViolationItem> all,
  }) = RegistrarDashboardLoaded;

  const factory RegistrarDashboardState.failure(String message) =
      RegistrarDashboardFailure;
}
