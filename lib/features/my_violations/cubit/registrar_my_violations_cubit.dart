import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cubits/cancel_on_close.dart';
import '../../../shared/data/repository/registrar_violations_repository.dart';
import '../../../shared/domain/entities/violation_item.dart';
import '../../../shared/domain/enums/violation_filter.dart';
import '../../../shared/domain/enums/violation_stage.dart';
import 'registrar_my_violations_state.dart';

class RegistrarMyViolationsCubit extends Cubit<RegistrarMyViolationsState>
    with BasicCubit<RegistrarMyViolationsState> {
  RegistrarMyViolationsCubit(
    this._repository, {
    required ViolationFilter initialFilter,
  }) : super(RegistrarMyViolationsState.loading(filter: initialFilter));

  final RegistrarViolationsRepository _repository;

  Future<void> load() async {
    emit(RegistrarMyViolationsState.loading(filter: state.filter));
    handle(
      await _repository.getMyViolations(cancelToken: cancelToken),
      onSuccess: (items) => emit(_group(items, state.filter)),
      onFailure: (failure) => emit(
        RegistrarMyViolationsState.failure(
          filter: state.filter,
          message: failure.message,
        ),
      ),
    );
  }

  void selectFilter(ViolationFilter filter) {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
  }

  static RegistrarMyViolationsState _group(
    List<ViolationItem> items,
    ViolationFilter filter,
  ) {
    final Map<ViolationFilter, List<ViolationItem>> lists = {
      for (final ViolationFilter value in ViolationFilter.values) value: [],
    };
    final List<ViolationItem> completed = [];

    for (final ViolationItem item in items) {
      for (final ViolationFilter value in ViolationFilter.values) {
        if (value.matches(item)) lists[value]!.add(item);
      }
      if (item.isSynced && item.stage != ViolationStage.returned) {
        completed.add(item);
      }
    }

    return RegistrarMyViolationsState.loaded(
      filter: filter,
      lists: lists,
      completed: completed,
    );
  }
}
