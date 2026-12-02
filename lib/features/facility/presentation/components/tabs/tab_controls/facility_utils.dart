import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';

import '../../../../../activity_line/domain/entities/collapsed_facility_entity.dart';
import '../../../../domain/enums/enums.dart';
import '../pricing/pricing_tab_screen.dart';
import '../profile/profile_tab_screen.dart';
import '../schedule/schedule_tab_screen.dart';
import '../services/activities_tab_screen.dart';
import '../services/services_tab_screen.dart';

/// Utility class for facility tab management.
///
/// Tabs are resolved dynamically from [AccountType] and [SubscriptionStatus]:
/// - **Profile** — always shown.
/// - **Activities** — GO activities, plus PRO activities behind a GO/PRO
///   switch on Pro accounts (see [activityTypes]).
/// - **Flows** — shown for Flow accounts.
/// - **Schedule/Calendar** — shown depending on subscription tier.
/// - **Pricing** — shown when [FacilityFeature.purchasing] is available.
///
/// [getFacilityTabs], [getFacilityTabWidgets], and [pricingTabIndex] all
/// derive their ordering from the same [FacilityFeature] checks below and
/// must be kept in sync — the tab bar and tab body lists are index-aligned.
class FacilityUtils {
  FacilityUtils._();

  static List<String> getFacilityTabs(
    BuildContext context,
    CollapsedFacilityEntity facility,
  ) {
    final l10n = context.l10n;
    final features = facility.accountType.features(facility.subscriptionStatus);

    return [
      l10n.facilityDetails_profileTab,
      if (activityTypes(features).isNotEmpty) l10n.facilityDetails_activitiesTab,
      if (features.contains(FacilityFeature.flows)) l10n.facilityDetails_flowsTab,
      if (features.contains(FacilityFeature.schedule)) l10n.facilityDetails_scheduleTab,
      if (features.contains(FacilityFeature.calendar)) l10n.facilityDetails_calendarTab,
      if (features.contains(FacilityFeature.purchasing)) l10n.facilityDetails_pricingTab,
    ];
  }

  static List<Widget> getFacilityTabWidgets(CollapsedFacilityEntity facility) {
    final features = facility.accountType.features(facility.subscriptionStatus);
    final activities = activityTypes(features);

    return [
      const ProfileTabScreen(),
      if (activities.isNotEmpty) ActivitiesTabScreen(types: activities),
      if (features.contains(FacilityFeature.flows))
        const ServicesTabScreen(type: FacilityServiceType.flow),
      if (features.contains(FacilityFeature.schedule)) const ScheduleTabScreen(),
      if (features.contains(FacilityFeature.calendar)) const ScheduleTabScreen(),
      if (features.contains(FacilityFeature.purchasing)) const PricingTabScreen(),
    ];
  }

  /// The activity types behind the Activities tab, in GO/PRO switch order.
  /// More than one shows the switch.
  static List<FacilityServiceType> activityTypes(Set<FacilityFeature> features) => [
    if (features.contains(FacilityFeature.goActivities)) FacilityServiceType.go,
    if (features.contains(FacilityFeature.proActivities)) FacilityServiceType.pro,
  ];

  /// Index of the Pricing tab within [getFacilityTabWidgets] for [facility].
  /// Used to programmatically switch the main tab (e.g. the "View Pricing"
  /// CTA on the service details screen).
  static int pricingTabIndex(CollapsedFacilityEntity facility) {
    final features = facility.accountType.features(facility.subscriptionStatus);

    var index = 0; // Profile
    if (activityTypes(features).isNotEmpty) index++;
    if (features.contains(FacilityFeature.flows)) index++;
    if (features.contains(FacilityFeature.schedule)) index++;
    if (features.contains(FacilityFeature.calendar)) index++;
    return index;
  }
}
