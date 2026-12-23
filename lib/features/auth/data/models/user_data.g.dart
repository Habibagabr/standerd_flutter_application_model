// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserData _$UserDataFromJson(Map<String, dynamic> json) => _UserData(
  id: _idFromJson(json['id']),
  name: json['name'] as String,
  username: json['username'] as String? ?? '',
  email: json['email'] as String? ?? '',
  role:
      $enumDecodeNullable(
        _$UserRoleEnumMap,
        json['role'],
        unknownValue: UserRole.unknown,
      ) ??
      UserRole.unknown,
  phone: json['phone'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  branch: json['branch'] == null
      ? null
      : Branch.fromJson(json['branch'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserDataToJson(_UserData instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'username': instance.username,
  'email': instance.email,
  'role': _$UserRoleEnumMap[instance.role]!,
  'phone': instance.phone,
  'avatar_url': instance.avatarUrl,
  'branch': instance.branch,
};

const _$UserRoleEnumMap = {
  UserRole.registrar: 'registrar',
  UserRole.reviewer: 'reviewer',
  UserRole.warningDeliverer: 'warning_deliverer',
  UserRole.cutOffTeam: 'cut_off_team',
  UserRole.removalTeam: 'removal_team',
  UserRole.inspector: 'inspector',
  UserRole.branchSupervisor: 'branch_supervisor',
  UserRole.unknown: 'unknown',
};
