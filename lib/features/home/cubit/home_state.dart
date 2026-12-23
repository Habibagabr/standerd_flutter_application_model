import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/ui/app_ui.dart';

part 'home_state.freezed.dart';

@freezed
abstract class HomeState with _$HomeState {
  const HomeState._();

  const factory HomeState({
    required AppRole role,
    required AppNavTab currentTab,
    @Default(ViolationFilter.all) ViolationFilter myViolationsFilter,
  }) = _HomeState;

  factory HomeState.initial(AppRole role) =>
      HomeState(role: role, currentTab: role.tabs.first);

  List<AppNavTab> get tabs => role.tabs;
}
