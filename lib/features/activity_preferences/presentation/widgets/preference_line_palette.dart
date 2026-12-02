import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/entities.dart';

/// How an activity line looks on the Preferences screen. Lines the app knows
/// (Sky, Sea, Earth, Energy) get their element's colours, name and icon;
/// any other line gets the brand's colours and the server's name.
abstract final class PreferenceLinePalette {
  static bool isKnown(int lineId) => ActivityLineEntity.all.any((known) => known.id == lineId);

  /// The line's (accent, container) colours.
  static (Color, Color) colorsFor(BuildContext context, int lineId) => isKnown(lineId)
      ? ActivityLineEntity.fromId(lineId).getColors(context)
      : (context.colors.signatureBlue, context.colors.signatureBlueSecondary);

  static String nameOf(BuildContext context, PreferenceActivityLineEntity line) =>
      isKnown(line.id) ? ActivityLineEntity.fromId(line.id).getName(context.l10n) : line.name;

  static String? iconFor(int lineId) =>
      isKnown(lineId) ? ActivityLineEntity.fromId(lineId).iconPath : null;
}
