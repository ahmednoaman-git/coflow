import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'convex_region.dart';
import 'pyramid_layout.dart';

/// The four triangles of the Preferences compass, named by reading direction:
/// [start] is the left one in left-to-right text and the right one in
/// right-to-left text.
enum CompassSide { top, end, bottom, start }

/// The Preferences screen's layout: the content area's two diagonals cut it
/// into four triangles, one per activity line, around a hub with each line's
/// badge between the hub and its triangle. Each line's tags form a
/// [PyramidLayout] inside its triangle, kept clear of the badges and the
/// diagonals.
///
/// When a line doesn't fit, the canvas grows past the content area, which then
/// pans (as in the design, which centres the hub and lets the rest run off
/// the edges). It grows the shorter side first, until the canvas is square,
/// then both sides together: the thin triangles (the side ones on a phone held
/// upright) are the ones that run out of room, and widening the canvas is what
/// deepens them. Growing like this only ever enlarges every triangle, so the
/// smallest canvas that fits is found by bisection. The chips keep their real
/// size: shrinking them would undo the reader's text size and their tap
/// targets.
@immutable
class CompassLayout {
  const CompassLayout._({
    required this.canvas,
    required this.visible,
    required this.hub,
    required this.badges,
    required this.lines,
    required this.cut,
  });

  /// The whole laid-out area. At least the content area in both directions.
  final Size canvas;

  /// The content area when centred on the hub: what shows before any
  /// panning.
  final Rect visible;

  final Rect hub;

  /// Each present line's badge, by side.
  final Map<CompassSide, Rect> badges;

  /// Each present line's chips, by side.
  final Map<CompassSide, PyramidLayout> lines;

  /// How far from the centre the triangles start: the hub, the gap and the
  /// badge.
  final double cut;

  Offset get center => canvas.center(Offset.zero);

  /// Whether the canvas is larger than the content area, so it pans.
  bool get grew =>
      canvas.width > visible.width + _epsilon || canvas.height > visible.height + _epsilon;

  static const double _epsilon = 0.5;

  /// Lays out the lines in [chips] (by side; a side that's missing or has no
  /// chips is left empty) on a canvas at least [content] in size.
  ///
  /// [hubDiameter] and [badgeExtent] (badges are square) size the middle,
  /// [coreGap] is the space between the hub and each badge, and chips keep
  /// [margin] from every edge of their triangle: the canvas edges, the
  /// diagonals and the badge.
  static CompassLayout solve({
    required Size content,
    required Map<CompassSide, List<Size>> chips,
    required double hubDiameter,
    required double badgeExtent,
    double coreGap = 8,
    double margin = 12,
    double spacing = 8,
    double runSpacing = 12,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final present = {
      for (final MapEntry(:key, :value) in chips.entries)
        if (value.isNotEmpty) key: value,
    };
    final cut = hubDiameter / 2 + coreGap + badgeExtent;

    Size canvasFor(double side) =>
        Size(math.max(content.width, side), math.max(content.height, side));

    Map<CompassSide, PyramidLayout> layOut(Size canvas, {required bool fitOnly}) {
      final center = canvas.center(Offset.zero);
      final visible = Rect.fromCenter(
        center: center,
        width: content.width,
        height: content.height,
      );
      final result = <CompassSide, PyramidLayout>{};
      for (final MapEntry(key: side, value: sizes) in present.entries) {
        final layout = PyramidLayout.solve(
          region: regionOf(side, canvas, cut: cut, textDirection: textDirection),
          shape: triangleOf(side, canvas, textDirection: textDirection),
          focus: center,
          chips: sizes,
          spacing: spacing,
          runSpacing: runSpacing,
          margin: margin,
          visible: visible,
          textDirection: textDirection,
          fitOnly: fitOnly,
        );
        result[side] = layout;
        if (fitOnly && !layout.fits) break;
      }
      return result;
    }

    bool fits(double side) =>
        layOut(canvasFor(side), fitOnly: true).values.every((layout) => layout.fits);

    var low = math.min(content.width, content.height);
    var high = low;
    if (!fits(high)) {
      high = math.max(content.width, content.height);
      for (var step = 0; step < 40 && !fits(high); step++) {
        high *= 1.25;
      }
      for (var step = 0; step < 24 && high - low > 1; step++) {
        final middle = (low + high) / 2;
        if (fits(middle)) {
          high = middle;
        } else {
          low = middle;
        }
      }
    }

    final canvas = canvasFor(high);
    final center = canvas.center(Offset.zero);
    final reach = hubDiameter / 2 + coreGap + badgeExtent / 2;
    return CompassLayout._(
      canvas: canvas,
      visible: Rect.fromCenter(center: center, width: content.width, height: content.height),
      hub: Rect.fromCircle(center: center, radius: hubDiameter / 2),
      badges: {
        for (final side in present.keys)
          side: Rect.fromCenter(
            center: center + _outward(side, textDirection) * reach,
            width: badgeExtent,
            height: badgeExtent,
          ),
      },
      lines: layOut(canvas, fitOnly: false),
      cut: cut,
    );
  }

  /// The design's place for each activity line, by id: Sky above, Sea below,
  /// Earth at the start and Energy at the end.
  static const Map<int, CompassSide> homes = {
    1: CompassSide.top,
    2: CompassSide.bottom,
    3: CompassSide.start,
    4: CompassSide.end,
  };

  /// Which side each of [lineIds] takes: its home when it has one, else the
  /// next side still free (top, end, bottom, start). There are only four
  /// sides, so any line past that gets none.
  static Map<int, CompassSide> sidesFor(Iterable<int> lineIds) {
    final sides = <int, CompassSide>{};
    for (final id in lineIds) {
      final home = homes[id];
      if (home != null && !sides.containsValue(home)) sides[id] = home;
    }
    for (final id in lineIds) {
      if (sides.containsKey(id)) continue;
      final free = CompassSide.values.where((side) => !sides.containsValue(side)).firstOrNull;
      if (free == null) break;
      sides[id] = free;
    }
    return sides;
  }

  /// Unit vector from the centre toward [side]'s triangle.
  static Offset _outward(CompassSide side, TextDirection textDirection) {
    final ltr = textDirection == TextDirection.ltr;
    return switch (side) {
      CompassSide.top => const Offset(0, -1),
      CompassSide.bottom => const Offset(0, 1),
      CompassSide.start => Offset(ltr ? -1 : 1, 0),
      CompassSide.end => Offset(ltr ? 1 : -1, 0),
    };
  }

  /// The triangle [side] owns on a [canvas]: two corners and the centre.
  static List<Offset> triangleOf(
    CompassSide side,
    Size canvas, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final w = canvas.width;
    final h = canvas.height;
    final center = canvas.center(Offset.zero);
    return switch (_outward(side, textDirection)) {
      Offset(dy: < 0) => [Offset.zero, Offset(w, 0), center],
      Offset(dy: > 0) => [Offset(w, h), Offset(0, h), center],
      Offset(dx: < 0) => [Offset(0, h), Offset.zero, center],
      _ => [Offset(w, 0), Offset(w, h), center],
    };
  }

  /// Where [side]'s chips may go: its triangle, minus everything within [cut]
  /// of the centre along its axis.
  static List<Offset> regionOf(
    CompassSide side,
    Size canvas, {
    required double cut,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final outward = _outward(side, textDirection);
    return ConvexRegion.clip(
      triangleOf(side, canvas, textDirection: textDirection),
      canvas.center(Offset.zero) + outward * cut,
      outward,
    );
  }
}
