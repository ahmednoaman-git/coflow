import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'preferences_glass.dart';

/// The compass's two diagonals, drawn as faint glass seams between the
/// activity lines' triangles. All four arms taper the same way: thickest and
/// brightest just outside the badges, thinning and fading out toward their
/// corners, so they radiate from the hub like the tags do.
class GlassSeams extends StatelessWidget {
  const GlassSeams({super.key, required this.start});

  /// How far from the centre the seams begin.
  final double start;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _SeamsPainter(
          start: start,
          rim: PreferencesGlass.rim(context),
          shade: PreferencesGlass.fill(context, strength: 0.7),
        ),
      ),
    );
  }
}

class _SeamsPainter extends CustomPainter {
  const _SeamsPainter({required this.start, required this.rim, required this.shade});

  final double start;
  final Color rim;
  final Color shade;

  /// The glass band's width where it starts and where it ends.
  static const double _thick = 6;
  static const double _thin = 0.5;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final reach = center.distance;
    if (reach <= start) return;

    for (final corner in [
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ]) {
      final direction = (corner - center) / reach;
      final across = Offset(-direction.dy, direction.dx);
      final from = center + direction * start;

      // Along the arm's own start and end, so every arm fades outward,
      // whichever way it points.
      ui.Gradient fade(Color color) =>
          ui.Gradient.linear(from, corner, [color, color.withValues(alpha: 0)]);

      // A soft wedge of glass, with a bright hairline down its middle.
      final wedge = Path()
        ..moveTo(from.dx + across.dx * _thick / 2, from.dy + across.dy * _thick / 2)
        ..lineTo(corner.dx + across.dx * _thin / 2, corner.dy + across.dy * _thin / 2)
        ..lineTo(corner.dx - across.dx * _thin / 2, corner.dy - across.dy * _thin / 2)
        ..lineTo(from.dx - across.dx * _thick / 2, from.dy - across.dy * _thick / 2)
        ..close();
      canvas
        ..drawPath(
          wedge,
          Paint()
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2)
            ..shader = fade(shade),
        )
        ..drawLine(
          from,
          corner,
          Paint()
            ..strokeWidth = 1
            ..strokeCap = StrokeCap.round
            ..shader = fade(rim),
        );
    }
  }

  @override
  bool shouldRepaint(_SeamsPainter oldDelegate) =>
      oldDelegate.start != start || oldDelegate.rim != rim || oldDelegate.shade != shade;
}
