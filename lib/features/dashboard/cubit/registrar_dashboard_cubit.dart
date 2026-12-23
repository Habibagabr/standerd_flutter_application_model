import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cubits/cancel_on_close.dart';
import '../../../shared/data/repository/registrar_violations_repository.dart';
import '../../../shared/domain/entities/violation_item.dart';
import '../../../shared/domain/enums/violation_stage.dart';
import 'registrar_dashboard_state.dart';

class RegistrarDashboardCubit extends Cubit<RegistrarDashboardState>
    with BasicCubit<RegistrarDashboardState> {
  RegistrarDashboardCubit(this._repository)
    : super(const RegistrarDashboardState.loading());

  final RegistrarViolationsRepository _repository;

  Future<void> load() async {
    emit(const RegistrarDashboardState.loading());
    handle(
      await _repository.getMyViolations(cancelToken: cancelToken),
      onSuccess: (items) => emit(_group(items)),
      onFailure: (failure) =>
          emit(RegistrarDashboardState.failure(failure.message)),
    );
  }

  static RegistrarDashboardState _group(List<ViolationItem> items) {
    final List<ViolationItem> pendingSync = [];
    final List<ViolationItem> returned = [];
    final List<ViolationItem> drafts = [];

    for (final ViolationItem item in items) {
      switch (item.stage) {
        case ViolationStage.notSynced:
          pendingSync.add(item);
        case ViolationStage.returned:
          returned.add(item);
        case ViolationStage.draft:
          drafts.add(item);
        default:
          break;
      }
    }

    return RegistrarDashboardState.loaded(
      pendingSync: pendingSync,
      returned: returned,
      drafts: drafts,
      all: items,
    );
  }
}
