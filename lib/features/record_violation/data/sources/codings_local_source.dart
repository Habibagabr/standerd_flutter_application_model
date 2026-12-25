import 'dart:convert';

import '../../../../core/cache/cache_helper.dart';
import '../../domain/entities/codings.dart';
import '../models/codings_json.dart';

class CodingsLocalSource {
  Codings? read(String branchId) {
    final String? raw = CacheHelper.getCodings();
    if (raw == null) return null;
    try {
      final Map<String, Object?> json =
          jsonDecode(raw) as Map<String, Object?>;
      if (json['branchId'] != branchId) return null;
      return CodingsJson.decode(json['codings']! as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  Future<void> write(String branchId, Codings codings) => CacheHelper.setCodings(
    jsonEncode({'branchId': branchId, 'codings': CodingsJson.encode(codings)}),
  );
}
