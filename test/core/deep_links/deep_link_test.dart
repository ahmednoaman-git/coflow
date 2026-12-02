import 'package:app_links/app_links.dart';
import 'package:coflow_users_v2/core/deep_links/deep_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppDeepLink.fromUri', () {
    test('reads a facility from the web link', () {
      expect(
        AppDeepLink.fromUri(Uri.parse('https://coflow.co/facility/191')),
        const FacilityDeepLink(191),
      );
      expect(
        AppDeepLink.fromUri(Uri.parse('https://www.coflow.co/facility/191/?utm_source=x')),
        const FacilityDeepLink(191),
      );
    });

    test('reads a facility from the custom scheme', () {
      expect(AppDeepLink.fromUri(Uri.parse('coflow://facility/191')), const FacilityDeepLink(191));
    });

    test('ignores other hosts, paths and bad ids', () {
      for (final link in [
        'https://example.com/facility/191',
        'https://coflow.co/facility',
        'https://coflow.co/facility/abc',
        'https://coflow.co/facility/0',
        'https://coflow.co/facility/191/tickets',
        'https://coflow.co/promotion/4',
        'mailto:flow@coflow.co',
      ]) {
        expect(AppDeepLink.fromUri(Uri.parse(link)), isNull, reason: link);
      }
    });

    test('round-trips through the shared URL', () {
      const link = FacilityDeepLink(191);
      expect(link.toUri().toString(), 'https://coflow.co/facility/191');
      expect(AppDeepLink.fromUri(link.toUri()), link);
    });
  });

  group('DeepLinkService', () {
    late DeepLinkService service;
    setUp(() => service = DeepLinkService(AppLinks()));

    test('holds the latest link until an opener attaches', () {
      service
        ..open(const FacilityDeepLink(1))
        ..open(const FacilityDeepLink(2));

      final opened = <AppDeepLink>[];
      service.attach(opened.add);
      expect(opened, [const FacilityDeepLink(2)]);

      service.open(const FacilityDeepLink(3));
      expect(opened, [const FacilityDeepLink(2), const FacilityDeepLink(3)]);
    });

    test('holds links again once detached', () {
      final opened = <AppDeepLink>[];
      final detach = service.attach(opened.add);
      detach();

      service.open(const FacilityDeepLink(4));
      expect(opened, isEmpty);

      service.attach(opened.add);
      expect(opened, [const FacilityDeepLink(4)]);
    });

    test("a replaced opener's detach leaves the new one attached", () {
      final first = <AppDeepLink>[];
      final second = <AppDeepLink>[];
      final detachFirst = service.attach(first.add);
      service.attach(second.add);
      detachFirst();

      service.open(const FacilityDeepLink(5));
      expect(first, isEmpty);
      expect(second, [const FacilityDeepLink(5)]);
    });
  });
}
