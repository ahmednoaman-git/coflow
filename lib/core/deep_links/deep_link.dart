import 'deep_link_config.dart';

/// A place in the app a link can point at.
///
/// The one shape every entry point resolves to — a link tapped outside the
/// app, a link shared from it, and later a push notification's payload — so
/// each destination is parsed, built and routed in one place.
///
/// To add a destination: add a subclass with its [pathSegments], match it in
/// [fromUri], and route it in `DeepLinkNavigation.openDeepLink`.
sealed class AppDeepLink {
  const AppDeepLink();

  /// The link's path, e.g. `['facility', '191']`.
  List<String> get pathSegments;

  /// The shareable URL, e.g. `https://coflow.co/facility/191`.
  Uri toUri() => Uri.https(DeepLinkConfig.host, pathSegments.join('/'));

  /// The destination [uri] points at, or null when it is not one of the
  /// app's links, or names nothing the app can open.
  ///
  /// Accepts both the web form (`https://coflow.co/facility/191`) and the
  /// custom scheme (`coflow://facility/191`, whose first segment parses as
  /// the host).
  static AppDeepLink? fromUri(Uri uri) {
    final segments = switch (uri.scheme) {
      'https' || 'http' when DeepLinkConfig.webHosts.contains(uri.host) => uri.pathSegments,
      DeepLinkConfig.scheme => [if (uri.host.isNotEmpty) uri.host, ...uri.pathSegments],
      _ => null,
    };
    if (segments == null) return null;

    return switch (segments.where((segment) => segment.isNotEmpty).toList()) {
      [FacilityDeepLink.segment, final id] => FacilityDeepLink.tryParse(id),
      _ => null,
    };
  }
}

/// A facility's profile.
final class FacilityDeepLink extends AppDeepLink {
  const FacilityDeepLink(this.facilityId);

  static const String segment = 'facility';

  final int facilityId;

  /// The link for the facility [id], or null when [id] is not a facility id.
  static FacilityDeepLink? tryParse(String id) => switch (int.tryParse(id)) {
    final facilityId? when facilityId > 0 => FacilityDeepLink(facilityId),
    _ => null,
  };

  @override
  List<String> get pathSegments => [segment, '$facilityId'];

  @override
  bool operator ==(Object other) => other is FacilityDeepLink && other.facilityId == facilityId;

  @override
  int get hashCode => Object.hash(segment, facilityId);

  @override
  String toString() => 'FacilityDeepLink($facilityId)';
}
