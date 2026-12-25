import '../../domain/entities/coding_option.dart';
import '../../domain/entities/codings.dart';
import '../../domain/enums/violation_field.dart';

abstract final class CodingsJson {
  static Map<String, Object?> encode(Codings codings) => {
    'updatedAt': codings.updatedAt?.toIso8601String(),
    'fields': {
      for (final MapEntry<ViolationField, List<CodingOption>> entry
          in codings.options.entries)
        entry.key.name: [
          for (final CodingOption option in entry.value)
            {
              'code': option.code,
              'label': option.label,
              'parentCode': option.parentCode,
            },
        ],
    },
  };

  static Codings decode(Map<String, Object?> json) {
    final Map<String, ViolationField> fieldsByName = ViolationField.values
        .asNameMap();
    final Map<String, Object?> fields = json['fields']! as Map<String, Object?>;
    return Codings(
      {
        for (final MapEntry<String, Object?> entry in fields.entries)
          if (fieldsByName[entry.key] case final ViolationField field)
            field: [
              for (final Object? item in entry.value! as List<Object?>)
                _option(item! as Map<String, Object?>),
            ],
      },
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  static CodingOption _option(Map<String, Object?> json) => CodingOption(
    code: json['code']! as String,
    label: json['label']! as String,
    parentCode: json['parentCode'] as String?,
  );
}
