import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../../auth/ui/widgets/role_gate.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../cubit/record_violation_state.dart';
import '../widgets/record_violation_view.dart';

typedef RecordViolationArgs = ({ViolationCategory category, String? draftId});

class RecordViolationScreen extends StatelessWidget {
  const RecordViolationScreen({super.key, required this.args});

  final RecordViolationArgs args;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final String branchId = context.currentUser?.branch?.id ?? '';
    final String title = switch (args.category) {
      ViolationCategory.encroachment => tr.recordEncroachmentTitle,
      ViolationCategory.contractViolation => tr.recordContractViolationTitle,
    };
    final AppScreenHeader header = AppScreenHeader(
      title: title,
      onBack: () => Navigator.maybePop(context),
    );

    return BlocProvider(
      create: (_) {
        final RecordViolationCubit cubit = RecordViolationCubit(
          getIt(),
          getIt(),
          getIt(),
        );
        // in case args.draftId != null, resume the draft.
        /// COMPLETE 1
        if (args.draftId case final String draftId) {
          cubit.resume(draftId: draftId, branchId: branchId);
        } else {
          cubit.startNew(category: args.category, branchId: branchId);
        }
        return cubit;
      },
      child: BlocBuilder<RecordViolationCubit, RecordViolationState>(
        buildWhen: (previous, current) =>
            previous.runtimeType != current.runtimeType,
        builder: (context, state) => switch (state) {
          RecordViolationLoading() => AppScaffold(
            header: header,
            body: const AppLoading(),
          ),
          RecordViolationFailure(:final message) => AppScaffold(
            header: header,
            body: AppStateView(
              type: ServerErrorState(
                message: message,
                onRetry: context.read<RecordViolationCubit>().retry,
              ),
            ),
          ),
          RecordViolationEditing() => RecordViolationView(header: header),
        },
      ),
    );
  }
}
