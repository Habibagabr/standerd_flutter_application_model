import 'package:dio/dio.dart';

import '../../../../core/network/api/api_result.dart';
import '../../domain/entities/codings.dart';

class CodingsRemoteSource {
  Future<ApiResult<Codings>> fetch({
    required String branchId,
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (cancelToken.isCancelled) {
      throw DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.cancel,
      );
    }
    return Codings(Codings.dummy.options, updatedAt: DateTime.now());
  });
}
