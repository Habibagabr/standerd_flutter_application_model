import 'package:dio/dio.dart';

import '../../../../core/network/api/api_result.dart';
import '../../../../shared/domain/enums/violation_category.dart';
import '../../domain/entities/violation_draft.dart';

class DraftsRepository {
  final Map<String, ViolationDraft> _drafts = {
    for (final ViolationDraft draft in ViolationDraft.dummyList) draft.id: draft,
  };

  ViolationDraft createDraft(ViolationCategory category) => ViolationDraft.empty(
    id: 'D-${DateTime.now().microsecondsSinceEpoch}',
    category: category,
  );

  Future<ApiResult<ViolationDraft>> getDraft(String id) =>
      ApiResult.guard(() async {
        final ViolationDraft? draft = _drafts[id];
        if (draft == null) {
          final RequestOptions request = RequestOptions(path: 'drafts/$id');
          throw DioException(
            requestOptions: request,
            type: DioExceptionType.badResponse,
            response: Response<Object?>(
              requestOptions: request,
              statusCode: 404,
            ),
          );
        }
        return draft;
      });

  Future<ApiResult<void>> saveDraft(ViolationDraft draft) =>
      ApiResult.guard(() async {
        _drafts[draft.id] = draft;
      });

  Future<ApiResult<void>> deleteDraft(String id) => ApiResult.guard(() async {
    _drafts.remove(id);
  });
}
