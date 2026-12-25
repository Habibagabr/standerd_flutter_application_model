import 'violation_field.dart';

enum StepLayout { fields, constructions, media, review }

enum RecordingStep {
  type(StepLayout.fields),
  location(StepLayout.fields),
  offender(StepLayout.fields),
  building(StepLayout.fields),
  constructions(StepLayout.constructions),
  description(StepLayout.fields),
  media(StepLayout.media),
  discoverer(StepLayout.fields),
  review(StepLayout.review);

  const RecordingStep(this.layout);

  final StepLayout layout;

  static final Map<RecordingStep, List<ViolationField>> _fieldsByStep = {
    for (final RecordingStep step in values)
      step: [
        for (final ViolationField field in ViolationField.values)
          if (field.step == step) field,
      ],
  };

  List<ViolationField> get fields => _fieldsByStep[this]!;

  int get number => index + 1;

  bool get isFirst => this == values.first;

  bool get isLast => this == values.last;
}
