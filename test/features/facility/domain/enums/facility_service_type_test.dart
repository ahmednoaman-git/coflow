import 'package:coflow_users_v2/core/core.dart';
import 'package:coflow_users_v2/features/facility/data/models/models.dart';
import 'package:coflow_users_v2/features/facility/domain/enums/enums.dart';
import 'package:coflow_users_v2/features/facility/presentation/components/components.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FacilityServiceType', () {
    test('services requests send the new names', () {
      expect(FacilityServiceType.values.map((t) => t.queryParam), ['go', 'pro', 'flow']);
    });

    test('calendar requests keep the names the endpoint still validates', () {
      expect(FacilityServiceType.values.map((t) => t.calendarParam), [
        'activity',
        'course',
        'flow',
      ]);
    });

    test('parses both the new and the pre-rename names', () {
      expect(FacilityServiceType.fromApi('go'), FacilityServiceType.go);
      expect(FacilityServiceType.fromApi('activity'), FacilityServiceType.go);
      expect(FacilityServiceType.fromApi(' PRO '), FacilityServiceType.pro);
      expect(FacilityServiceType.fromApi('course'), FacilityServiceType.pro);
      expect(FacilityServiceType.fromApi('flow'), FacilityServiceType.flow);
      expect(FacilityServiceType.fromApi('product'), isNull);
      expect(FacilityServiceType.fromApi(null), isNull);
    });
  });

  group('CollapsedFacilityServiceModel reservations', () {
    test('reads reservations_and_collections', () {
      final model = CollapsedFacilityServiceModel.fromJson({
        'id': 590,
        'name': 'L2 - Climbing Course',
        'reservations_and_collections': 4,
      });
      expect(model.reservations, 4);
    });

    test('still reads the old reservations field', () {
      final model = CollapsedFacilityServiceModel.fromJson({
        'id': 1,
        'name': 'Flow',
        'reservations': '7',
      });
      expect(model.reservations, 7);
    });
  });

  group('FacilityUtils.activityTypes', () {
    test('GO accounts get GO activities only, so no switch', () {
      expect(
        FacilityUtils.activityTypes(const GoAccount().features(SubscriptionStatus.active)),
        [FacilityServiceType.go],
      );
    });

    test('PRO accounts get GO and PRO activities behind one tab', () {
      expect(
        FacilityUtils.activityTypes(const ProAccount().features(SubscriptionStatus.basic)),
        [FacilityServiceType.go, FacilityServiceType.pro],
      );
    });

    test('Flow accounts have no Activities tab', () {
      expect(
        FacilityUtils.activityTypes(const FlowAccount().features(SubscriptionStatus.active)),
        isEmpty,
      );
    });
  });
}
