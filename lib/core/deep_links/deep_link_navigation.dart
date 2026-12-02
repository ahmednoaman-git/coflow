import 'package:auto_route/auto_route.dart';
import 'package:coflow_users_v2/core/domain/domain.dart';
import 'package:coflow_users_v2/core/routing/app_router.gr.dart';
import 'package:coflow_users_v2/features/activity_line/domain/entities/collapsed_facility_entity.dart';
import 'package:flutter/scheduler.dart';

import 'deep_link.dart';

/// Where each [AppDeepLink] lands, as seen from the signed-in shell's tabs.
extension DeepLinkNavigation on TabsRouter {
  /// Navigates to [link]'s destination.
  void openDeepLink(AppDeepLink link) {
    switch (link) {
      case FacilityDeepLink(:final facilityId):
        _pushInHome(
          FacilityDetailsRoute(facility: _facilityPreview(facilityId), isPreview: true),
          isAlreadyOpen: (route) =>
              route.name == FacilityDetailsRoute.name &&
              route.argsAs<FacilityDetailsRouteArgs>().facility.id == facilityId,
        );
    }
  }

  /// Pushes [route] on top of the Home tab's stack and brings the tab up, so
  /// the user lands where a facility opened from Home would — nav bar on
  /// screen, Back returning to where they were.
  ///
  /// Skipped when [isAlreadyOpen] says the tab is already showing it, e.g.
  /// the same link tapped twice.
  void _pushInHome(PageRouteInfo route, {required bool Function(RouteData) isAlreadyOpen}) {
    final homeIndex = stack.indexWhere((page) => page.name == HomeRouter.name);
    if (homeIndex == -1) return;
    setActiveIndex(homeIndex);

    _whenStackReady(homeIndex, (home) {
      if (isAlreadyOpen(home.current)) return;
      home.push(route);
    });
  }

  /// Runs [action] on the stack of the tab at [index] once that stack has put
  /// up its first page.
  ///
  /// A link held from launch or sign-in opens on the shell's first frame, when
  /// the tab's stack exists but is still empty: a page pushed then is replaced
  /// by the tab's initial page. So it waits, a frame at a time, and gives up
  /// after [attempts] frames rather than wait forever.
  void _whenStackReady(int index, void Function(StackRouter) action, {int attempts = 30}) {
    final router = stackRouterOfIndex(index);
    if (router != null && router.stack.isNotEmpty) {
      action(router);
      return;
    }
    if (attempts == 0) return;

    SchedulerBinding.instance
      ..addPostFrameCallback((_) => _whenStackReady(index, action, attempts: attempts - 1))
      ..scheduleFrame();
  }
}

/// All a link knows about a facility is its id; the screen opens as a preview
/// and fills the rest in from the profile it loads.
CollapsedFacilityEntity _facilityPreview(int id) => CollapsedFacilityEntity(
  id: id,
  name: '',
  description: '',
  activityLine: ActivityLineEntity.sky,
  accountType: AccountType.fromString(''),
  status: FacilityStatus.visible,
  subscriptionStatus: SubscriptionStatus.inactive,
  paymentType: PaymentType.none,
  views: 0,
);
