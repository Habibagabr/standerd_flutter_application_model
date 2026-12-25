import 'package:flutter_test/flutter_test.dart';
import 'package:standerd_flutter_application_model/core/network/api/api_result.dart';
import 'package:standerd_flutter_application_model/features/record_violation/data/repository/drafts_repository.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/entities/violation_draft.dart';
import 'package:standerd_flutter_application_model/features/record_violation/domain/enums/violation_field.dart';
import 'package:standerd_flutter_application_model/shared/domain/enums/violation_category.dart';

void main() {
  late DraftsRepository repository;

  setUp(() => repository = DraftsRepository());

  test('returns a dummy draft by its id', () async {
    final ApiResult<ViolationDraft> result = await repository.getDraft('27');
    expect(result.dataOrNull?.id, '27');
  });

  test('returns a failure for an unknown id', () async {
    final ApiResult<ViolationDraft> result = await repository.getDraft('nope');
    expect(result, isA<ApiFailure<ViolationDraft>>());
  });

  test('a saved draft is returned with its latest values', () async {
    final ViolationDraft draft = repository
        .createDraft(ViolationCategory.encroachment)
        .copyWith(values: {ViolationField.offenderName: 'محمد أحمد علي حسن'});
    await repository.saveDraft(draft);
    final ApiResult<ViolationDraft> result = await repository.getDraft(
      draft.id,
    );
    expect(
      result.dataOrNull?.valueOf(ViolationField.offenderName),
      'محمد أحمد علي حسن',
    );
  });

  test('a deleted draft is gone', () async {
    await repository.deleteDraft('21');
    expect(await repository.getDraft('21'), isA<ApiFailure<ViolationDraft>>());
  });
}
