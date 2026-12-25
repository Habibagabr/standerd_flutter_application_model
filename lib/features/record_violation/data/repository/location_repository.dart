import 'package:dio/dio.dart';

import '../../../../core/network/api/api_result.dart';
import '../../domain/entities/geo_point.dart';

class LocationRepository {
  Future<ApiResult<GeoPoint>> current({required CancelToken cancelToken}) =>
      ApiResult.guard(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        if (cancelToken.isCancelled) {
          throw DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.cancel,
          );
        }
        return (latitude: 26.5591, longitude: 31.6957, accuracy: 8.0);
      });
}
