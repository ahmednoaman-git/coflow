import 'dart:math' as math;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';

import '../widgets/widgets.dart';

/// The middle of the compass: the Coflow mark on a glass disc, as in the
/// design. It breathes on the atmosphere's clock and gives a little bump each
/// time the number of picks changes.
class CompassHub extends StatefulWidget {
  const CompassHub({super.key, required this.atmosphere, this.picked = 0});

  static const double diameter = 80;

  final PreferencesAtmosphere atmosphere;
  final int picked;

  @override
  State<CompassHub> createState() => _CompassHubState();
}

class _CompassHubState extends State<CompassHub> with SingleTickerProviderStateMixin {
  late final AnimationController _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );

  @override
  void didUpdateWidget(CompassHub oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.picked != widget.picked && !MediaQuery.disableAnimationsOf(context)) {
      _bump.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disc = DecoratedBox(
      decoration: ShapeDecoration(
        color: PreferencesGlass.fill(context, strength: 1.3),
        shape: CircleBorder(side: BorderSide(color: PreferencesGlass.rim(context), width: 1.5)),
        shadows: [
          ...context.shadows.lg,
          BoxShadow(
            color: context.colors.signatureBlueSecondary.withValues(alpha: 0.5),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Assets.svgs.logo.svg(
          width: CompassHub.diameter * 0.52,
          height: CompassHub.diameter * 0.52,
        ),
      ),
    );

    return Semantics(
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.atmosphere, _bump]),
        child: disc,
        builder: (context, child) {
          final breath = widget.atmosphere.animate
              ? math.sin(widget.atmosphere.time * 1.1) * 0.015
              : 0.0;
          final t = _bump.value;
          final bump = math.sin(t * math.pi) * (1 - t) * 0.12;
          return Transform.scale(scale: 1 + breath + bump, child: child);
        },
      ),
    );
  }
}
