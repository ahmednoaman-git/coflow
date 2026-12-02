import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'preferences_atmosphere.dart';

/// Makes [child] bob gently on the [atmosphere]'s clock, as if it were
/// floating on water.
///
/// [seed] puts it out of step with its neighbours. Consecutive seeds give a
/// slow wave running through a row. The bob is a paint-time transform only,
/// so layout never moves. It holds still while the atmosphere isn't animating.
class Floating extends StatelessWidget {
  const Floating({
    super.key,
    required this.atmosphere,
    required this.seed,
    required this.child,
    this.lift = 2.0,
  });

  final PreferencesAtmosphere atmosphere;
  final int seed;
  final Widget child;

  /// How far it rises and sinks, in logical pixels.
  final double lift;

  @override
  Widget build(BuildContext context) {
    final speed = 1.25 + (seed % 5) * 0.07;
    final phase = seed * 0.9;

    return AnimatedBuilder(
      animation: atmosphere,
      child: child,
      // Always a Transform, even when still, so toggling motion never
      // remounts the child.
      builder: (context, child) {
        if (!atmosphere.animate) {
          return Transform(transform: Matrix4.identity(), child: child);
        }
        final t = atmosphere.time;
        final dy = math.sin(t * speed + phase) * lift;
        final dx = math.cos(t * speed * 0.55 + phase * 1.7) * lift * 0.35;
        final angle = math.sin(t * speed * 0.5 + phase) * 0.014;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.translationValues(dx, dy, 0)..rotateZ(angle),
          child: child,
        );
      },
    );
  }
}
