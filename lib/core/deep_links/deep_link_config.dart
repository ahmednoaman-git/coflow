/// Where the app's links live.
///
/// Shared links use the web host, so they stay tappable in every messenger and
/// fall back to the website when the app is not installed. The custom [scheme]
/// is accepted too, for links that only ever target the app.
///
/// Kept in step with the intent filters in `AndroidManifest.xml` and the URL
/// types in `ios/Runner/Info.plist`.
abstract final class DeepLinkConfig {
  /// The host shared links are built on.
  static const String host = 'coflow.co';

  /// Every web host a link may arrive on.
  static const Set<String> webHosts = {host, 'www.$host'};

  /// The app's own URL scheme, e.g. `coflow://facility/191`.
  static const String scheme = 'coflow';
}
