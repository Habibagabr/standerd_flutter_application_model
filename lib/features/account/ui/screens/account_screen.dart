import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/data/models/user_data.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.user, required this.role});

  final UserData user;
  final AppRole role;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: padding(all: AppSpacing.md),
      children: [
        ProfileHeaderCard(
          name: user.name,
          roleLabel: role.label(context.tr),
          details: [
            user.username,
            user.email,
          ].where((value) => value.isNotEmpty).join(' · '),
        ),
        AppGaps.verticalLg,
        AppButton(
          label: context.tr.logout,
          icon: Icons.logout_rounded,
          variant: AppButtonVariant.dangerOutline,
          onPressed: context.read<AuthCubit>().logout,
        ),
      ],
    );
  }
}
