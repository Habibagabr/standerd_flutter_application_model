import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/models/auth_contact.dart';

/// A country code picker and the number, read together as a
/// [PhoneContact] through [contact].
class PhoneNumberField extends StatefulWidget {
  const PhoneNumberField({
    super.key,
    required this.controller,
    this.initialDialCode = '+20',
    this.textInputAction = TextInputAction.next,
  });

  final PhoneNumberController controller;
  final String initialDialCode;
  final TextInputAction textInputAction;

  @override
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  @override
  void initState() {
    super.initState();
    widget.controller.dialCode = widget.initialDialCode;
  }

  @override
  Widget build(BuildContext context) {
    // Numbers read left to right in Arabic too.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: DropdownButtonFormField<String>(
              initialValue: widget.controller.dialCode,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.tr.countryCode,
                contentPadding: padding(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.md,
                ),
              ),
              items: [
                for (final String code in PhoneContact.dialCodes)
                  DropdownMenuItem(value: code, child: Text(code)),
              ],
              onChanged: (code) => widget.controller.dialCode = code!,
            ),
          ),
          AppGaps.horizontalSm,
          Expanded(
            child: Directionality(
              // The label and errors follow the app language.
              textDirection: Directionality.of(context),
              child: AppTextField(
                controller: widget.controller.number,
                label: context.tr.phoneNumber,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                textInputAction: widget.textInputAction,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d\s\-]')),
                ],
                validator: AppValidators.phone(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The text of a [PhoneNumberField] and its country code.
class PhoneNumberController {
  final TextEditingController number = TextEditingController();
  String dialCode = '+20';

  PhoneContact get contact =>
      PhoneContact.parse(number.text, defaultDialCode: dialCode);

  void dispose() => number.dispose();
}
