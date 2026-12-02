import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import 'deep_link.dart';

/// Opens an [AppDeepLink] — navigates to it.
typedef DeepLinkOpener = void Function(AppDeepLink link);

/// Hands deep links to whatever can open them, holding each one until then.
///
/// Links reach the app before it can act on them: the one it was launched from
/// arrives during the splash, and any link can arrive while nobody is signed
/// in. So the service only collects them; the signed-in shell [attach]es an
/// opener, which receives the link that was waiting and every one after, and
/// detaches when the user signs out.
///
/// [open] is the entry point for links the app raises itself — e.g. a tapped
/// notification, once those carry a destination.
@lazySingleton
class DeepLinkService {
  DeepLinkService(this._appLinks);

  final AppLinks _appLinks;

  StreamSubscription<Uri>? _platformLinks;
  DeepLinkOpener? _opener;

  /// The latest link that arrived with nothing to open it. Only the latest is
  /// kept: a user who tapped two links before signing in wants the second.
  AppDeepLink? _pending;

  /// Starts listening for the links the OS hands the app, the one it was
  /// launched from included. Safe to call more than once.
  void start() {
    _platformLinks ??= _appLinks.uriLinkStream.listen(
      _onPlatformLink,
      onError: (Object error) => debugPrint('Deep link stream failed: $error'),
    );
  }

  void _onPlatformLink(Uri uri) {
    final link = AppDeepLink.fromUri(uri);
    if (link == null) {
      debugPrint('Ignoring unrecognized deep link: $uri');
      return;
    }
    open(link);
  }

  /// Opens [link] now if an opener is attached, otherwise keeps it for the
  /// next one.
  void open(AppDeepLink link) {
    final opener = _opener;
    if (opener == null) {
      _pending = link;
      return;
    }
    opener(link);
  }

  /// Sends links to [opener] from now on, starting with the one waiting, if
  /// any. The returned callback detaches it again.
  ///
  /// A later [attach] replaces [opener]; detaching an opener that was already
  /// replaced does nothing.
  VoidCallback attach(DeepLinkOpener opener) {
    _opener = opener;
    final pending = _pending;
    _pending = null;
    if (pending != null) opener(pending);

    return () {
      if (identical(_opener, opener)) _opener = null;
    };
  }

  @disposeMethod
  Future<void> dispose() async => _platformLinks?.cancel();
}
