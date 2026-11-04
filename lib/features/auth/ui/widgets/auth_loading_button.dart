import 'package:flutter/material.dart';

import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/theme/theme.dart';

/// The main button of an auth screen: full width, a spinner and disabled
/// while [loading].
class AuthLoadingButton extends StatelessWidget {
  const AuthLoadingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.buttonHeight,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? SizedBox.square(
                dimension: AppSizes.iconMd - 4,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: context.appColors.textOnButton,
                ),
              )
            : Text(label),
      ),
    );
  }
}
