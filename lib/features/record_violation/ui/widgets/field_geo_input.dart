import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/ui/app_ui.dart';
import '../../cubit/record_violation_cubit.dart';
import '../../domain/entities/geo_point.dart';

class FieldGeoInput extends StatelessWidget {
  const FieldGeoInput({super.key, required this.value});

  final GeoPoint? value;

  @override
  Widget build(BuildContext context) {
    return GeoLocationCard(
      latitude: value?.latitude,
      longitude: value?.longitude,
      accuracyMeters: value?.accuracy,
      onRefresh: context.read<RecordViolationCubit>().refreshLocation,
    );
  }
}
