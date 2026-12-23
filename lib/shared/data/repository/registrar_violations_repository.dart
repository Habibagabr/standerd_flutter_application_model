import 'package:dio/dio.dart';

import '../../../core/network/api/api_result.dart';
import '../../domain/entities/violation_item.dart';

class RegistrarViolationsRepository {
  Future<ApiResult<List<ViolationItem>>> getMyViolations({
    required CancelToken cancelToken,
  }) => ApiResult.guard(() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (cancelToken.isCancelled) {
      throw DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.cancel,
      );
    }
    return ViolationItem.dummyList;
  });
}
