import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';

import '../../../../../domain/enums/enums.dart';
import '../../services/components/facility_service_type_labels.dart';

/// GO/PRO switch shown when a facility schedules more than one listing type
/// (Pro accounts).
class SessionTypeSelector extends StatelessWidget {
  const SessionTypeSelector({
    super.key,
    required this.types,
    required this.selectedType,
    required this.onTypeSelected,
  });

  final List<FacilityServiceType> types;
  final FacilityServiceType selectedType;
  final ValueChanged<FacilityServiceType> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    return EzSlidingSelector<FacilityServiceType>(
      segments: [
        for (final type in types)
          EzSlidingSegment(
            value: type,
            label: type.segmentLabel(context),
          ),
      ],
      selectedValue: selectedType,
      onValueChanged: onTypeSelected,
      trackColor: context.colors.backgroundGreyTwo,
      thumbColor: context.colors.backgroundWhite,
      selectedTextStyle: context.typography.bold14.primary(context),
      unselectedTextStyle: context.typography.medium14.tertiary(context),
    );
  }
}
