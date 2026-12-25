import 'package:freezed_annotation/freezed_annotation.dart';

part 'coding_option.freezed.dart';

@freezed
abstract class CodingOption with _$CodingOption {
  const factory CodingOption({
    required String code,
    required String label,
    String? parentCode,
  }) = _CodingOption;
}
