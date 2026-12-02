import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../di/injection.dart';
import 'deep_link.dart';
import 'deep_link_navigation.dart';
import 'deep_link_service.dart';

/// Opens deep links while it is mounted.
///
/// Mounted inside the signed-in shell's [AutoTabsRouter], so links only open
/// once someone is signed in: one that arrives earlier waits in
/// [DeepLinkService] until this mounts.
class DeepLinkHandler extends StatefulWidget {
  const DeepLinkHandler({super.key, required this.child});

  final Widget child;

  @override
  State<DeepLinkHandler> createState() => _DeepLinkHandlerState();
}

class _DeepLinkHandlerState extends State<DeepLinkHandler> {
  late final VoidCallback _detach;

  @override
  void initState() {
    super.initState();
    _detach = getIt<DeepLinkService>().attach(_open);
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  /// Navigates after the frame: the waiting link is handed over from
  /// [initState], mid-build, before the tabs' own stacks exist.
  void _open(AppDeepLink link) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AutoTabsRouter.of(context).openDeepLink(link);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
