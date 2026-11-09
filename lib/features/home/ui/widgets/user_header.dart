import 'package:flutter/material.dart';

import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/data/models/user_data.dart';
import '../../../auth/ui/widgets/role_gate.dart';

/// The logged-in user's name and role, plus a card only admins see:
/// an example of UI that depends on the role.
class UserHeader extends StatelessWidget {
  const UserHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final UserData? user = context.currentUser;
    if (user == null) return const SizedBox.shrink();
    final AppThemeColors colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr.helloUser(user.name),
          style: context.textStyles.headlineSmall,
        ),
        AppGaps.verticalXs,
        Text(
          context.tr.userRole(user.role.name),
          style: AppTextStyles.bodyMedium(color: colors.textSecondary),
        ),
        RoleGate(
          roles: const {UserRole.admin},
          child: Padding(
            padding: padding(top: AppSpacing.md),
            child: Card(
              child: ListTile(
                leading: Icon(
                  Icons.admin_panel_settings_outlined,
                  color: colors.buttonColor,
                ),
                title: Text(context.tr.adminPanel),
                subtitle: Text(context.tr.adminPanelBody),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
