import 'package:flutter_test/flutter_test.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/entities/coding_option.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/entities/codings.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/entities/violation_draft.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/field_kind.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/violation_field.dart';

void main() {
  const Codings codings = Codings.dummy;

  List<String> codes(List<CodingOption> options) => [
    for (final CodingOption option in options) option.code,
  ];

  test('a child list is filtered by its parent code', () {
    expect(
      codes(codings.optionsFor(ViolationField.area, parentCode: 'G-3')),
      ['A-11', 'A-12'],
    );
  });

  test('a child list is empty until its parent is chosen', () {
    expect(codings.optionsFor(ViolationField.area), isEmpty);
  });

  test('a field without a parent returns all its options', () {
    expect(codings.optionsFor(ViolationField.group), hasLength(6));
  });

  test('labelOf returns the label of a saved code', () {
    expect(codings.labelOf(ViolationField.street, 'ST-NILE'), 'شارع النيل');
    expect(codings.labelOf(ViolationField.street, 'UNKNOWN'), isNull);
  });

  test('every code in the dummy drafts exists in the dummy codings', () {
    for (final ViolationDraft draft in ViolationDraft.dummyList) {
      for (final MapEntry<ViolationField, Object?> entry
          in draft.values.entries) {
        final ViolationField field = entry.key;
        final bool coded =
            field.kind == FieldKind.dropdown ||
            (field.kind == FieldKind.choice &&
                field != ViolationField.violationType);
        if (!coded) continue;
        final ViolationField? parent = field.parent;
        final List<CodingOption> options = codings.optionsFor(
          field,
          parentCode: parent == null ? null : draft.valueOf(parent) as String?,
        );
        expect(
          codes(options),
          contains(entry.value),
          reason: 'draft ${draft.id} · ${field.name}',
        );
      }
    }
  });
}
