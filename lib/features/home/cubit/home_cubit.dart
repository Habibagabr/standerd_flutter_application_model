import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cubits/cancel_on_close.dart';
import '../../../shared/ui/app_ui.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> with BasicCubit<HomeState> {
  HomeCubit(AppRole role) : super(HomeState.initial(role));

  void selectTab(AppNavTab tab) {
    if (tab == state.currentTab || !state.tabs.contains(tab)) return;
    emit(
      state.copyWith(currentTab: tab, myViolationsFilter: ViolationFilter.all),
    );
  }

  void openMyViolations(ViolationFilter filter) {
    if (!state.tabs.contains(AppNavTab.myViolations)) return;
    emit(
      state.copyWith(
        currentTab: AppNavTab.myViolations,
        myViolationsFilter: filter,
      ),
    );
  }
}
