import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/enums/enums.dart';
import '../../../cubit/cubit.dart';
import '../../facility_data_provider.dart';
import 'components/facility_service_type_labels.dart';
import 'services_tab_screen.dart';

/// The Activities tab: GO activities, plus — on PRO facilities — PRO
/// activities (formerly "courses") behind a GO/PRO switch.
class ActivitiesTabScreen extends StatelessWidget {
  const ActivitiesTabScreen({super.key, required this.types});

  /// The activity types this facility offers, in switch order.
  final List<FacilityServiceType> types;

  @override
  Widget build(BuildContext context) {
    final selected = context.select<FacilityDetailsCubit, FacilityServiceType>(
      (cubit) => cubit.state.selectedActivityType,
    );
    final type = types.contains(selected) ? selected : types.first;

    return Padding(
      padding: EdgeInsets.all(context.spacing.s16),
      child: Column(
        spacing: context.spacing.s16,
        children: [
          if (types.length > 1)
            _ActivityTypeSelector(
              types: types,
              selectedType: type,
              onTypeSelected: context.read<FacilityDetailsCubit>().setSelectedActivityType,
            ),
          FadeSwitcher(
            value: type,
            child: ServicesListing(type: type),
          ),
        ],
      ),
    );
  }
}

/// GO/PRO switch in the facility's activity-line colours, like Pricing's.
class _ActivityTypeSelector extends StatelessWidget {
  const _ActivityTypeSelector({
    required this.types,
    required this.selectedType,
    required this.onTypeSelected,
  });

  final List<FacilityServiceType> types;
  final FacilityServiceType selectedType;
  final ValueChanged<FacilityServiceType> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    final facilityData = FacilityDataProvider.of(context);

    return EzSlidingSelector<FacilityServiceType>(
      segments: [
        for (final type in types) EzSlidingSegment(value: type, label: type.segmentLabel(context)),
      ],
      selectedValue: selectedType,
      onValueChanged: onTypeSelected,
      trackColor: facilityData.activityLineColor,
      thumbColor: facilityData.activityLineBackground,
      selectedTextStyle: context.typography.bold14.primary(context),
      unselectedTextStyle: context.typography.medium14.inverse(context),
    );
  }
}
