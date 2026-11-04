import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/auth_action_cubit.dart';
import '../../cubit/auth_action_state.dart';
import '../../data/models/auth_contact.dart';
import '../../data/models/auth_options.dart';
import '../../data/models/otp_session.dart';
import '../../data/repository/auth_repository.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/otp_channel_view.dart';

/// What "Send" did, by the env's `forgotPasswordMethod`.
sealed class _ResetSent {
  const _ResetSent();
}

/// `otp`: a code, checked on the code screen.
final class _CodeSent extends _ResetSent {
  const _CodeSent(this.session);

  final OtpSession session;
}

/// `link`: the server sent a reset link.
final class _LinkSent extends _ResetSent {
  const _LinkSent(this.contact);

  final AuthContact contact;
}

/// Resets a forgotten password, by a code or a link (`forgotPasswordMethod`
/// in the env).
///
/// When someone logged in on this phone before, their email / phone are
/// offered masked (the one they logged in with first): e.g. they logged
/// in with their email, so "h••••a@hts.com" is ready to tap. Otherwise,
/// or with "use another", they type an email or a phone number. With
/// codes, only contacts an `otpChannels` channel can reach are accepted.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthOptions options = getIt<AuthOptions>();
    final List<AuthContact> saved = [
      for (final AuthContact c in getIt<AuthRepository>().lastContacts)
        if (!options.resetByOtp || options.canSendCodeTo(c)) c,
    ];

    return BlocProvider(
      create: (_) => AuthActionCubit<_ResetSent>(),
      child:
          BlocConsumer<
            AuthActionCubit<_ResetSent>,
            AuthActionState<_ResetSent>
          >(
            listener: (context, state) => switch (state) {
              ActionSuccess(data: _CodeSent(:final session)) =>
                context.pushNamed(AppRoutes.otp, arguments: session),
              ActionFailure(:final message) => context.showErrorSnackBar(
                message,
              ),
              _ => null,
            },
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: Text(context.tr.forgotPasswordTitle)),
              body: switch (state) {
                ActionSuccess(data: _LinkSent(:final contact)) => _LinkSentView(
                  contact: contact,
                ),
                _ => _ForgotPasswordForm(saved: saved, options: options),
              },
            ),
          ),
    );
  }
}

class _ForgotPasswordForm extends StatefulWidget {
  const _ForgotPasswordForm({required this.saved, required this.options});

  final List<AuthContact> saved;
  final AuthOptions options;

  @override
  State<_ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<_ForgotPasswordForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifier = TextEditingController();
  late bool _typing = widget.saved.isEmpty;
  late AuthContact? _selected = widget.saved.firstOrNull;

  AuthOptions get _options => widget.options;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  void _send() {
    final AuthContact? contact;
    if (_typing) {
      if (!_formKey.currentState!.validate()) return;
      contact = AuthContact.parse(_identifier.text);
    } else {
      contact = _selected;
    }
    if (contact == null) return;
    final AuthRepository repository = getIt<AuthRepository>();
    context.read<AuthActionCubit<_ResetSent>>().run(
      (cancelToken) async => _options.resetByOtp
          ? (await repository.requestPasswordReset(
              contact!,
              cancelToken: cancelToken,
            )).map(_CodeSent.new)
          : (await repository.requestPasswordResetLink(
              contact!,
              cancelToken: cancelToken,
            )).map((_) => _LinkSent(contact!)),
    );
  }

  /// An email or phone, and (with codes) one a channel can reach.
  FormFieldValidator<String> _validator(BuildContext context) {
    final FormFieldValidator<String> shape = AppValidators.emailOrPhone(
      context,
    );
    return (value) {
      final String? error = shape(value);
      if (error != null || !_options.resetByOtp) return error;
      final AuthContact contact = AuthContact.parse(value!);
      if (_options.canSendCodeTo(contact)) return null;
      return contact is EmailContact
          ? context.tr.usePhoneForCode
          : context.tr.useEmailForCode;
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final bool byCode = _options.resetByOtp;

    return Form(
      key: _formKey,
      child: ListView(
        padding: screenPadding(),
        children: [
          Icon(
            Icons.lock_reset_rounded,
            size: AppSizes.iconLg * 2,
            color: colors.buttonColor,
          ),
          AppGaps.verticalMd,
          Text(
            _typing
                ? (byCode
                      ? context.tr.forgotPasswordBody
                      : context.tr.forgotPasswordLinkBody)
                : (byCode ? context.tr.sendCodeTo : context.tr.sendLinkTo),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge(color: colors.textSecondary),
          ),
          AppGaps.verticalLg,
          if (_typing)
            AppTextField(
              controller: _identifier,
              label: context.tr.emailOrPhone,
              prefixIcon: Icons.person_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [
                AutofillHints.email,
                AutofillHints.telephoneNumber,
              ],
              validator: _validator(context),
              onSubmitted: (_) => _send(),
            )
          else
            for (final AuthContact contact in widget.saved)
              _ContactOption(
                contact: contact,
                selected: contact == _selected,
                onTap: () => setState(() => _selected = contact),
              ),
          AppGaps.verticalLg,
          BlocBuilder<AuthActionCubit<_ResetSent>, AuthActionState<_ResetSent>>(
            builder: (context, state) => AuthLoadingButton(
              label: byCode ? context.tr.sendCode : context.tr.sendLink,
              loading: state is ActionLoading,
              onPressed: _send,
            ),
          ),
          if (widget.saved.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _typing = !_typing),
              child: Text(
                _typing
                    ? context.tr.useSavedContact
                    : context.tr.useAnotherContact,
              ),
            ),
        ],
      ),
    );
  }
}

/// `forgotPasswordMethod: link`: the link is on its way.
class _LinkSentView extends StatelessWidget {
  const _LinkSentView({required this.contact});

  final AuthContact contact;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return ListView(
      padding: screenPadding(),
      children: [
        Icon(
          Icons.mark_email_read_outlined,
          size: AppSizes.iconLg * 2,
          color: colors.success,
        ),
        AppGaps.verticalMd,
        Text(
          context.tr.resetLinkSentTitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineSmall(color: colors.textOnBackground),
        ),
        AppGaps.verticalSm,
        Text(
          context.tr.resetLinkSentBody,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLarge(color: colors.textSecondary),
        ),
        AppGaps.verticalXs,
        Text(
          contact.masked,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.bodyLarge(
            color: colors.textOnBackground,
            weight: AppFontWeights.semiBold,
          ),
        ),
        AppGaps.verticalLg,
        AuthLoadingButton(
          label: context.tr.backToLogin,
          onPressed: () => context.pop(),
        ),
      ],
    );
  }
}

/// One saved contact, masked, to pick where the code goes.
class _ContactOption extends StatelessWidget {
  const _ContactOption({
    required this.contact,
    required this.selected,
    required this.onTap,
  });

  final AuthContact contact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: selected ? colors.buttonColor : colors.borderColor,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        selected: selected,
        onTap: onTap,
        leading: Icon(contact.icon),
        title: Text(
          contact.masked,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.start,
        ),
        subtitle: Text(
          contact is EmailContact ? context.tr.email : context.tr.phone,
        ),
        trailing: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: selected ? colors.buttonColor : colors.iconColor,
        ),
      ),
    );
  }
}
