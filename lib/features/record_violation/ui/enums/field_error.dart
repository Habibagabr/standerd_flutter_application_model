import '../../../../l10n/app_localizations.dart';
import '../../domain/enums/field_error.dart';

export '../../domain/enums/field_error.dart';

extension FieldErrorUi on FieldError {
  String message(AppLocalizations tr) => switch (this) {
    FieldError.required => tr.fieldRequired,
    FieldError.nationalIdLength => tr.errorNationalIdLength,
    FieldError.nameNotQuadruple => tr.errorNameNotQuadruple,
    FieldError.nameTooShort => tr.errorNameTooShort,
    FieldError.invalidPhone => tr.errorInvalidPhone,
    FieldError.startDateTooOld => tr.errorStartDateTooOld,
    FieldError.startDateInFuture => tr.errorStartDateInFuture,
  };
}
