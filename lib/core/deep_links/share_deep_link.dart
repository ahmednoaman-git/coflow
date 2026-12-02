import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

import 'deep_link.dart';

extension ShareDeepLinkContext on BuildContext {
  /// Opens the platform share sheet with [message] followed by [link]'s URL.
  ///
  /// Call it with the tapped control's own context: on iPad the sheet is a
  /// popover anchored to that widget. [subject] titles the share where the
  /// target supports one, such as an email.
  Future<void> shareDeepLink(AppDeepLink link, {required String message, String? subject}) async {
    final box = findRenderObject();
    final origin = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    await SharePlus.instance.share(
      ShareParams(
        text: '$message\n${link.toUri()}',
        subject: subject,
        sharePositionOrigin: origin,
      ),
    );
  }
}
