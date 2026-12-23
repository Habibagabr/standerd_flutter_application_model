import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../shared/data/repository/registrar_violations_repository.dart';
import '../../../../shared/domain/enums/violation_filter.dart';
import '../../cubit/registrar_my_violations_cubit.dart';
import '../../cubit/registrar_my_violations_state.dart';
import '../widgets/registrar_my_violations_content.dart';

class RegistrarMyViolationsScreen extends StatelessWidget {
  const RegistrarMyViolationsScreen({
    super.key,
    this.initialFilter = ViolationFilter.all,
  });

  final ViolationFilter initialFilter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegistrarMyViolationsCubit(
        getIt<RegistrarViolationsRepository>(),
        initialFilter: initialFilter,
      )..load(),
      child:
          BlocBuilder<RegistrarMyViolationsCubit, RegistrarMyViolationsState>(
            builder: (context, state) =>
                RegistrarMyViolationsContent(state: state),
          ),
    );
  }
}
