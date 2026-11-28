import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/widgets.dart';

import '../../../../../domain/enums/enums.dart';

/// Display labels for a [FacilityServiceType].
extension FacilityServiceTypeLabels on FacilityServiceType {
  /// Segment label on the GO/PRO switches (Activities and Calendar tabs).
  String segmentLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      FacilityServiceType.go => l10n.facilityDetails_goSegment,
      FacilityServiceType.pro => l10n.facilityDetails_proSegment,
      FacilityServiceType.flow => l10n.facilityDetails_flowsTab.toUpperCase(),
    };
  }
}
