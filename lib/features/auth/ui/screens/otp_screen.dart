import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/auth_cubit.dart';
import '../../cubit/otp_cubit.dart';
import '../../cubit/otp_state.dart';
import '../../data/models/auth_options.dart';
import '../../data/models/otp_channel.dart';
import '../../data/models/otp_session.dart';
import '../../data/repository/auth_repository.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/otp_channel_view.dart';
import '../widgets/otp_code_field.dart';

/// Enter the code of an [OtpSession]: one box per digit (filled from the
/// SMS on Android), where it was sent (masked), resend after a countdown,
/// and other ways to receive it.
///
/// A sign-up code logs in (the app then opens home); a password-reset code
/// opens the new password screen.
class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key, required this.session});

  final OtpSession session;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OtpCubit(
        session: session,
        repository: getIt<AuthRepository>(),
        auth: getIt<AuthCubit>(),
      ),
      child: const _OtpView(),
    );
  }
}

class _OtpView extends StatefulWidget {
  const _OtpView();

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _onState(BuildContext context, OtpState state) {
    final String? token = state.resetToken;
    if (state.status == OtpStatus.verified && token != null) {
      context.pushReplacementNamed(AppRoutes.newPassword, arguments: token);
    }
  }

  void _onNewCode(BuildContext context, OtpState state) {
    _code.clear();
    context.showSuccessSnackBar(context.tr.otpResent);
  }

  @override
  Widget build(BuildContext context) {
    final OtpCubit cubit = context.read<OtpCubit>();
    final AppThemeColors colors = context.appColors;

    return MultiBlocListener(
      listeners: [
        BlocListener<OtpCubit, OtpState>(
          listenWhen: (a, b) => a.status != b.status,
          listener: _onState,
        ),
        BlocListener<OtpCubit, OtpState>(
          listenWhen: (a, b) => a.codesSent != b.codesSent,
          listener: _onNewCode,
        ),
      ],
      child: BlocBuilder<OtpCubit, OtpState>(
        builder: (context, state) {
          final OtpSession session = state.session;
          final bool busy = state.status != OtpStatus.idle;
          final String? error = state.error;

          return Scaffold(
            appBar: AppBar(title: Text(context.tr.otpTitle)),
            body: ListView(
              padding: screenPadding(),
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: colors.buttonColor.withValues(alpha: 0.12),
                  child: Icon(
                    session.channel.icon,
                    size: AppSizes.iconLg,
                    color: colors.buttonColor,
                  ),
                ),
                AppGaps.verticalLg,
                Text(
                  session.channel.sentTo(context.tr, session.codeLength),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyLarge(color: colors.textSecondary),
                ),
                AppGaps.verticalXs,
                _MaskedContact(text: session.contact.masked),
                Center(
                  child: TextButton(
                    onPressed: busy ? null : context.pop,
                    child: Text(context.tr.change),
                  ),
                ),
                AppGaps.verticalMd,
                OtpCodeField(
                  // A new code starts empty boxes.
                  key: ValueKey(state.codesSent),
                  controller: _code,
                  length: session.codeLength,
                  readSms: getIt<AuthOptions>().readsSms(session.channel),
                  hasError: error != null,
                  enabled: state.status != OtpStatus.verified,
                  onChanged: (_) => cubit.clearError(),
                  onCompleted: cubit.verify,
                ),
                if (error != null) ...[
                  AppGaps.verticalSm,
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall(color: colors.error),
                  ),
                ],
                if (kDebugMode) ...[
                  AppGaps.verticalSm,
                  Text(
                    context.tr.demoOtpHint(AuthRepository.demoOtp),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall(color: colors.hintText),
                  ),
                ],
                AppGaps.verticalLg,
                ListenableBuilder(
                  listenable: _code,
                  builder: (context, _) => AuthLoadingButton(
                    label: context.tr.verify,
                    loading: state.status == OtpStatus.verifying,
                    onPressed: _code.text.length == session.codeLength
                        ? () => cubit.verify(_code.text)
                        : null,
                  ),
                ),
                AppGaps.verticalMd,
                _ResendRow(state: state),
                // The other channels the env turned on for this contact.
                for (final OtpChannel other in getIt<AuthOptions>().channelsFor(
                  session.contact,
                ))
                  if (other != session.channel)
                    TextButton.icon(
                      onPressed: busy
                          ? null
                          : () => cubit.resend(channel: other),
                      icon: Icon(other.icon),
                      label: Text(
                        context.tr.sendByInstead(other.label(context.tr)),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The masked email / phone, left to right also in Arabic.
class _MaskedContact extends StatelessWidget {
  const _MaskedContact({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    style: AppTextStyles.bodyLarge(
      color: context.appColors.textOnBackground,
      weight: AppFontWeights.semiBold,
    ),
  );
}

/// "Resend code in 00:45", then a "Resend code" button.
class _ResendRow extends StatelessWidget {
  const _ResendRow({required this.state});

  final OtpState state;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    if (state.status == OtpStatus.resending) {
      return const Center(child: AppLoading(size: 24));
    }
    if (state.secondsLeft > 0) {
      final int left = state.secondsLeft;
      final String time =
          '${(left ~/ 60).toString().padLeft(2, '0')}:'
          '${(left % 60).toString().padLeft(2, '0')}';
      return Text(
        context.tr.resendCodeIn(time),
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMedium(color: colors.textSecondary),
      );
    }
    return Center(
      child: TextButton.icon(
        onPressed: state.canResend
            ? () => context.read<OtpCubit>().resend()
            : null,
        icon: const Icon(Icons.refresh_rounded),
        label: Text(context.tr.resendCode),
      ),
    );
  }
}
