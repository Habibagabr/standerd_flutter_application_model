import 'package:freezed_annotation/freezed_annotation.dart';

import 'branch.dart';

part 'user_data.freezed.dart';
part 'user_data.g.dart';

/// The account's role, as the API sends it in `role`. The field app's 7
/// users (see the users guide). Their screen data (name, header tag,
/// bottom tabs) is AppRole in `shared/ui/enums/app_role.dart`.
///
/// The JSON strings must match the backend: confirm them when the API is
/// ready, then only the `@JsonValue`s change.
enum UserRole {
  /// مسجل المخالفات والخلسات
  @JsonValue('registrar')
  registrar,

  /// مراجع ومعتمد المخالفات
  @JsonValue('reviewer')
  reviewer,

  /// مسلم الإنذار الأول والثاني
  @JsonValue('warning_deliverer')
  warningDeliverer,

  /// فريق القطع ورفع العداد
  @JsonValue('cut_off_team')
  cutOffTeam,

  /// فريق الإزالة
  @JsonValue('removal_team')
  removalTeam,

  /// القائم بالمعاينة
  @JsonValue('inspector')
  inspector,

  /// مشرف الفرع
  @JsonValue('branch_supervisor')
  branchSupervisor,

  /// A role this version of the app does not know (newer backend, or a
  /// user saved by an older version). Gets no field screens.
  unknown,
}

@freezed
abstract class UserData with _$UserData {
  const UserData._();

  const factory UserData({
    @JsonKey(fromJson: _idFromJson) required String id,
    required String name,
    @Default('') String username,
    @Default('') String email,
    // No role sent = no permissions, never a guessed one.
    @JsonKey(unknownEnumValue: UserRole.unknown)
    @Default(UserRole.unknown)
    UserRole role,
    String? phone,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    Branch? branch,
  }) = _UserData;

  factory UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);

  /// Whether the user has one of [roles].
  bool hasAnyRole(Set<UserRole> roles) => roles.contains(role);
}

String _idFromJson(Object? value) => value.toString();
