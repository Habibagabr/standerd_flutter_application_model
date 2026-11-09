import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_data.freezed.dart';
part 'user_data.g.dart';

enum UserRole {
  @JsonValue('admin')
  admin,

  @JsonValue('manager')
  manager,

  @JsonValue('user')
  user,

  unknown,
}

@freezed
abstract class UserData with _$UserData {
  const UserData._();

  const factory UserData({
    @JsonKey(fromJson: _idFromJson) required String id,
    required String name,
    @Default('') String email,
    @JsonKey(unknownEnumValue: UserRole.unknown)
    @Default(UserRole.user)
    UserRole role,
    String? phone,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
  }) = _UserData;

  factory UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);

  bool get isAdmin => role == UserRole.admin;
  bool get isManager => role == UserRole.manager;

  /// Whether the user has one of [roles].
  bool hasAnyRole(Set<UserRole> roles) => roles.contains(role);
}

String _idFromJson(Object? value) => value.toString();
