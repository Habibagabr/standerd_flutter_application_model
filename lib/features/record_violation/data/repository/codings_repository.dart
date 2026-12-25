import 'package:dio/dio.dart';

import '../../../../core/network/api/api_result.dart';
import '../../domain/entities/codings.dart';
import '../sources/codings_local_source.dart';
import '../sources/codings_remote_source.dart';

class CodingsRepository {
  CodingsRepository({
    required CodingsRemoteSource remote,
    required CodingsLocalSource local,
  }) : _remote = remote,
       _local = local;

  final CodingsRemoteSource _remote;
  final CodingsLocalSource _local;

  Future<ApiResult<Codings>> getCodings({
    required String branchId,
    required CancelToken cancelToken,
  }) async {
    final ApiResult<Codings> remote = await _remote.fetch(
      branchId: branchId,
      cancelToken: cancelToken,
    );
    switch (remote) {
      case ApiSuccess(:final data):
        await ApiResult.guard(() => _local.write(branchId, data));
        return remote;
      case ApiFailure(isCancelled: true):
        return remote;
      case ApiFailure():
        final Codings? cached = _local.read(branchId);
        return cached == null ? remote : ApiSuccess(cached);
    }
  }
}
