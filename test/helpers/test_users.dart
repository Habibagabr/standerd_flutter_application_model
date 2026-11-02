import 'dart:convert';

import 'package:standerd_flutter_application_model/features/auth/data/models/user_data.dart';

const UserData testUser = UserData(
  id: '7',
  name: 'Habiba',
  email: 'habiba@hts.com',
  role: UserRole.user,
);

const UserData testAdmin = UserData(
  id: '1',
  name: 'Admin',
  email: 'admin@hts.com',
  role: UserRole.admin,
);

/// [testUser] as the cache stores it, as if saved by an earlier login.
final String savedUser = jsonEncode(testUser.toJson());

/// [testAdmin] as the cache stores it.
final String savedAdmin = jsonEncode(testAdmin.toJson());
