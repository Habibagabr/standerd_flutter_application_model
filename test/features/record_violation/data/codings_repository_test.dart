import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:standerd_flutter_application_model/core/error/error.dart';
import 'package:standerd_flutter_application_model/core/network/api/api_result.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/models/codings_json.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/repository/codings_repository.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/sources/codings_local_source.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/sources/codings_remote_source.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/entities/codings.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/violation_field.dart';

class FakeRemoteSource implements CodingsRemoteSource {
  FakeRemoteSource(this.result);

  final ApiResult<Codings> result;

  @override
  Future<ApiResult<Codings>> fetch({
    required String branchId,
    required CancelToken cancelToken,
  }) async => result;
}

class FakeLocalSource implements CodingsLocalSource {
  final Map<String, Codings> saved = {};

  @override
  Codings? read(String branchId) => saved[branchId];

  @override
  Future<void> write(String branchId, Codings codings) async =>
      saved[branchId] = codings;
}

ApiFailure<Codings> failure(ApiErrorType type) =>
    ApiFailure(AppFailure(type: type, message: type.name));

void main() {
  final Codings online = Codings(
    Codings.dummy.options,
    updatedAt: DateTime(2026, 12, 24),
  );
  final Codings cached = Codings(
    Codings.dummy.options,
    updatedAt: DateTime(2026, 12, 1),
  );

  Future<ApiResult<Codings>> load(
    ApiResult<Codings> remote,
    FakeLocalSource local, {
    String branchId = 'B-SOHAG',
  }) => CodingsRepository(
    remote: FakeRemoteSource(remote),
    local: local,
  ).getCodings(branchId: branchId, cancelToken: CancelToken());

  test('online: returns the server codings and saves them', () async {
    final FakeLocalSource local = FakeLocalSource();
    final ApiResult<Codings> result = await load(ApiSuccess(online), local);
    expect(result.dataOrNull, same(online));
    expect(local.saved['B-SOHAG'], same(online));
  });

  test('offline with saved codings: returns the saved ones', () async {
    final FakeLocalSource local = FakeLocalSource()
      ..saved['B-SOHAG'] = cached;
    final ApiResult<Codings> result = await load(
      failure(ApiErrorType.noInternet),
      local,
    );
    expect(result.dataOrNull, same(cached));
  });

  test('first launch offline: returns the failure', () async {
    final ApiResult<Codings> result = await load(
      failure(ApiErrorType.noInternet),
      FakeLocalSource(),
    );
    expect(result, isA<ApiFailure<Codings>>());
  });

  test('saved codings of another branch are not used', () async {
    final FakeLocalSource local = FakeLocalSource()
      ..saved['B-AKHMIM'] = cached;
    final ApiResult<Codings> result = await load(
      failure(ApiErrorType.noInternet),
      local,
    );
    expect(result, isA<ApiFailure<Codings>>());
  });

  test('a cancelled request does not fall back to the saved codings', () async {
    final FakeLocalSource local = FakeLocalSource()
      ..saved['B-SOHAG'] = cached;
    final ApiResult<Codings> result = await load(
      failure(ApiErrorType.cancelled),
      local,
    );
    expect(result, isA<ApiFailure<Codings>>());
  });

  test('json keeps every option and the update time', () {
    final Codings decoded = CodingsJson.decode(CodingsJson.encode(online));
    expect(decoded.updatedAt, online.updatedAt);
    for (final ViolationField field in ViolationField.values) {
      expect(
        decoded.options[field],
        online.options[field],
        reason: field.name,
      );
    }
  });

  test('json skips a field name the app does not know', () {
    final Map<String, Object?> json = CodingsJson.encode(online);
    (json['fields']! as Map<String, Object?>)['oldField'] = [
      {'code': 'X', 'label': 'X', 'parentCode': null},
    ];
    expect(
      CodingsJson.decode(json).options.length,
      online.options.length,
    );
  });
}
