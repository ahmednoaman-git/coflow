import 'package:flutter/material.dart';

/// How much of an activity line is picked, drawn round the line's badge.
///
/// The arc runs along the middle of a [track] band of glass, so it keeps a
/// light (or, in the dark theme, dark) edge on both sides: it stands out
/// from a tile filled with the same accent inside it and from a background
/// deepened to that accent outside it.
class ProgressRingPainter extends CustomPainter {
  const ProgressRingPainter({
    required this.share,
    required this.color,
    required this.track,
    required this.radius,
  });

  /// From 0 to 1.
  final double share;
  final Color color;

  /// The glass band under the arc.
  final Color track;

  /// The ring's outer corner radius.
  final BorderRadius radius;

  /// The band's width. Badges leave this much room round their tile.
  static const double band = 6;
  static const double stroke = 2.6;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = RoundedSuperellipseBorder(
      borderRadius: radius - const BorderRadius.all(Radius.circular(band / 2)),
    ).getOuterPath((Offset.zero & size).deflate(band / 2));

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(
        outline,
        paint
          ..strokeWidth = band
          ..color = track,
      )
      ..drawPath(
        outline,
        paint
          ..strokeWidth = stroke
          ..color = color.withValues(alpha: 0.2),
      );
    if (share <= 0) return;

    final progress = Path();
    for (final metric in outline.computeMetrics()) {
      progress.addPath(metric.extractPath(0, metric.length * share.clamp(0.0, 1.0)), Offset.zero);
    }
    canvas.drawPath(progress, paint..color = color);
  }

  @override
  bool shouldRepaint(ProgressRingPainter oldDelegate) =>
      oldDelegate.share != share ||
      oldDelegate.color != color ||
      oldDelegate.track != track ||
      oldDelegate.radius != radius;
}
