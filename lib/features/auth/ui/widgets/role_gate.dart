import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/auth_cubit.dart';
import '../../cubit/auth_state.dart';
import '../../data/models/user_data.dart';

/// Shows [child] only to users with one of [roles]; everyone else sees
/// [fallback] (nothing by default). Rebuilds when the user changes.
///
/// ```dart
/// RoleGate(
///   roles: const {UserRole.reviewer, UserRole.branchSupervisor},
///   child: const ApproveButton(),
/// )
/// ```
class RoleGate extends StatelessWidget {
  const RoleGate({
    super.key,
    required this.roles,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  final Set<UserRole> roles;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) => switch (state) {
        Authenticated(:final user) when user.hasAnyRole(roles) => child,
        _ => fallback,
      },
    );
  }
}

extension CurrentUserExtension on BuildContext {
  /// The logged-in user, or null. Rebuilds the widget when it changes.
  UserData? get currentUser => watch<AuthCubit>().user;
}
