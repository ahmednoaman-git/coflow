import 'dart:ui' as ui;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';

/// Frosted-glass surfaces for the Preferences mesh. They are translucent so
/// the colour flows through, with a light rim so they still read as objects
/// in both themes.
abstract final class PreferencesGlass {
  static bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  /// The glass itself. Scale it with [strength] to fade the glass in.
  static Color fill(BuildContext context, {double strength = 1}) =>
      context.colors.backgroundWhite.withValues(alpha: (_isDark(context) ? 0.5 : 0.66) * strength);

  /// The rim around a glass surface.
  static Color rim(BuildContext context, {double strength = 1}) =>
      context.colors.textWhite.withValues(alpha: (_isDark(context) ? 0.12 : 0.8) * strength);
}

/// A frosted panel that blurs whatever is behind it: the save dock floating
/// over the mesh.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.borderRadius, required this.child, this.blur = 24});

  final BorderRadius borderRadius;
  final double blur;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedSuperellipseBorder(
      borderRadius: borderRadius,
      side: BorderSide(color: PreferencesGlass.rim(context)),
    );

    return DecoratedBox(
      decoration: ShapeDecoration(shape: shape, shadows: context.shadows.lg),
      child: ClipRSuperellipse(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: ShapeDecoration(color: PreferencesGlass.fill(context), shape: shape),
            child: child,
          ),
        ),
      ),
    );
  }
}
