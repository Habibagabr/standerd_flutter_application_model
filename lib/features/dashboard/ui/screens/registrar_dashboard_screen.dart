import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../shared/data/repository/registrar_violations_repository.dart';
import '../../../../shared/domain/enums/violation_filter.dart';
import '../../cubit/registrar_dashboard_cubit.dart';
import '../../cubit/registrar_dashboard_state.dart';
import '../widgets/registrar_dashboard_content.dart';

class RegistrarDashboardScreen extends StatelessWidget {
  const RegistrarDashboardScreen({super.key, required this.onViewAll});

  final ValueChanged<ViolationFilter> onViewAll;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RegistrarDashboardCubit(getIt<RegistrarViolationsRepository>())
            ..load(),
      child: BlocBuilder<RegistrarDashboardCubit, RegistrarDashboardState>(
        builder: (context, state) =>
            RegistrarDashboardContent(state: state, onViewAll: onViewAll),
      ),
    );
  }
}
