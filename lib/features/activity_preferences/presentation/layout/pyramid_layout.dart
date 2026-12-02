import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'convex_region.dart';

/// Where one activity line's chips go inside its region: rows that taper
/// toward a focus point, so the tags read as a pyramid pointing at it.
///
/// It's a pure function of the region, the measured chip sizes and the gaps,
/// so the same inputs always give the same layout, and a toggle (which keeps
/// every chip's size) never moves anything.
///
/// ## How it works
///
/// Rows are horizontal bands of one chip-height, a `runSpacing` apart. For a
/// stack of `k` rows the stack gathers toward [focus] (so a triangle's rows
/// hug its apex, and a sideways triangle's rows centre on its axis), and each
/// band gets the horizontal span that stays inside the (inset) region for its
/// whole height.
///
/// Splitting the chips into those rows is line breaking with a different line
/// length per line, so it's solved the way Knuth and Plass break paragraphs: a
/// dynamic program over break points that minimises the summed badness of the
/// rows, here `(1 - fill)²` per row, where fill is the row's width over its
/// span. Squared slack spreads the room evenly instead of packing early rows
/// and leaving a ragged last one, and an even fill ratio against spans that
/// grow away from the apex is exactly what makes the rows taper. The fill is
/// measured against the band's span in the `shape` outline when one is given
/// (the whole triangle, where the region is the triangle less the badge), so
/// the rows echo the triangle even where the badge cuts several bands to the
/// same length. Rows are
/// filled in order of distance from the focus, so the first tags sit nearest
/// it.
///
/// The program is exact for the given order. Chip widths vary a lot, though,
/// so afterwards a bounded local search tries moving or swapping single chips
/// between rows, and keeps a change only when it lowers the total cost. Each
/// row still lists its chips in their original order.
///
/// Every row count and every stack position (in half-row steps away from the
/// focus, which lets a too-narrow apex be skipped) is tried, with a small
/// penalty for drifting from the focus. When nothing fits, the result says so
/// and lays nothing out: the caller grows the region and tries again (see
/// `CompassLayout`). Chips never leave the region, so they never overlap
/// another region's or each other.
@immutable
class PyramidLayout {
  const PyramidLayout._({
    required this.fits,
    required this.rects,
    required this.rows,
    required this.cost,
  });

  /// Nothing to lay out.
  static const PyramidLayout empty = PyramidLayout._(
    fits: true,
    rects: [],
    rows: [],
    cost: 0,
  );

  static const PyramidLayout _none = PyramidLayout._(
    fits: false,
    rects: [],
    rows: [],
    cost: double.infinity,
  );

  /// Whether every chip found a place. When false, [rects] and [rows] are
  /// empty.
  final bool fits;

  /// Each chip's box, in the order the chips were given.
  final List<Rect> rects;

  /// The rows top to bottom, each listing its chips' indices in reading
  /// order.
  final List<List<int>> rows;

  /// How far the layout is from a perfectly even pyramid; lower is better.
  final double cost;

  /// A row's cost per chip-width of it outside [solve]'s `visible` rect.
  static const double offscreenWeight = 0.5;

  /// The cost per half-row the stack sits away from the focus.
  static const double driftWeight = 0.25;

  static const double _epsilon = 1e-6;

  /// Lays [chips] out inside the convex [region], at least [margin] from its
  /// edges, gathering toward [focus].
  ///
  /// - [shape] is the outline the rows should echo, when that is more than
  ///   [region] (say [region] with a corner cut off). Rows still never leave
  ///   [region].
  /// - [spacing] is the gap between chips in a row, [runSpacing] between rows.
  /// - [visible], when given, is the part of the region shown at rest. Rows
  ///   prefer to stay inside it, but may leave it to fit.
  /// - In [TextDirection.rtl] the whole layout is mirrored: rows read right
  ///   to left and gather toward the focus from the other side.
  /// - [reorder] lets chips move between rows when that evens the pyramid.
  /// - [fitOnly] stops at the first layout that fits, for when only [fits]
  ///   matters.
  static PyramidLayout solve({
    required List<Offset> region,
    required Offset focus,
    required List<Size> chips,
    List<Offset>? shape,
    double spacing = 8,
    double runSpacing = 12,
    double margin = 0,
    Rect? visible,
    TextDirection textDirection = TextDirection.ltr,
    bool reorder = true,
    bool fitOnly = false,
  }) {
    if (chips.isEmpty) return empty;

    if (textDirection == TextDirection.rtl) {
      final mirrored = solve(
        region: ConvexRegion.mirror(region),
        shape: shape == null ? null : ConvexRegion.mirror(shape),
        focus: Offset(-focus.dx, focus.dy),
        chips: chips,
        spacing: spacing,
        runSpacing: runSpacing,
        margin: margin,
        visible: visible == null
            ? null
            : Rect.fromLTRB(-visible.right, visible.top, -visible.left, visible.bottom),
        reorder: reorder,
        fitOnly: fitOnly,
      );
      if (!mirrored.fits) return mirrored;
      return PyramidLayout._(
        fits: true,
        rects: [
          for (final rect in mirrored.rects)
            Rect.fromLTRB(-rect.right, rect.top, -rect.left, rect.bottom),
        ],
        rows: mirrored.rows,
        cost: mirrored.cost,
      );
    }

    final polygon = ConvexRegion.inset(region, margin);
    if (polygon.isEmpty) return _none;

    return _Solver(
      polygon: polygon,
      shape: shape == null ? polygon : ConvexRegion.inset(shape, margin),
      focus: focus,
      chips: chips,
      spacing: spacing,
      runSpacing: runSpacing,
      visible: visible,
    ).solve(reorder: reorder, fitOnly: fitOnly);
  }
}

/// One row's band: its top edge, the span it may use, and the width of the
/// shape there, which its fill is measured against.
class _Band {
  const _Band(this.top, this.left, this.right, this.ideal);

  final double top;
  final double left;
  final double right;
  final double ideal;

  double get width => right - left;
}

class _Solver {
  _Solver({
    required this.polygon,
    required this.shape,
    required this.focus,
    required this.chips,
    required this.spacing,
    required this.runSpacing,
    required this.visible,
  }) : widths = [for (final chip in chips) chip.width],
       rowHeight = chips.map((chip) => chip.height).reduce(math.max) {
    prefix = [0.0];
    for (final width in widths) {
      prefix.add(prefix.last + width);
    }
    narrowest = widths.reduce(math.min);
    meanWidth = prefix.last / widths.length;
  }

  final List<Offset> polygon;
  final List<Offset> shape;
  final Offset focus;
  final List<Size> chips;
  final double spacing;
  final double runSpacing;
  final Rect? visible;

  final List<double> widths;
  final double rowHeight;
  late final List<double> prefix;
  late final double narrowest;
  late final double meanWidth;

  int get count => widths.length;
  double get pitch => rowHeight + runSpacing;

  /// Width of a row holding [members].
  double _rowWidth(Iterable<int> members) {
    var width = 0.0;
    var n = 0;
    for (final i in members) {
      width += widths[i];
      n++;
    }
    return width + spacing * math.max(0, n - 1);
  }

  /// Where a row of [width] starts in [band]: as close to the focus as the
  /// band allows.
  double _rowStart(_Band band, double width) =>
      (focus.dx - width / 2).clamp(band.left, math.max(band.left, band.right - width));

  double _rowCost(_Band band, double width) {
    final fill = width / band.ideal;
    var cost = (1 - fill) * (1 - fill);
    final visible = this.visible;
    if (visible != null) {
      final start = _rowStart(band, width);
      final shown = math.max(
        0.0,
        math.min(start + width, visible.right) - math.max(start, visible.left),
      );
      final top = band.top;
      final bottom = band.top + rowHeight;
      final shownRows =
          math.max(0.0, math.min(bottom, visible.bottom) - math.max(top, visible.top)) / rowHeight;
      final hidden = width - shown * shownRows;
      cost += PyramidLayout.offscreenWeight * hidden / meanWidth;
    }
    return cost;
  }

  PyramidLayout solve({required bool reorder, required bool fitOnly}) {
    final area = ConvexRegion.bounds(polygon);
    final room = area.height;
    final maxRows = ((room + runSpacing + PyramidLayout._epsilon) / pitch).floor();
    if (maxRows < 1) return PyramidLayout._none;

    _Best? best;
    for (var k = 1; k <= math.min(count, maxRows); k++) {
      final stack = k * rowHeight + (k - 1) * runSpacing;
      final lowest = area.top;
      final highest = area.bottom - stack;
      if (highest < lowest - PyramidLayout._epsilon) break;
      final centred = focus.dy - stack / 2;
      final preferred = centred.clamp(lowest, highest);

      // The stack's possible tops, nearest the focus first. A stack centred on
      // the focus stays there, which keeps a side triangle's pyramid
      // symmetric. One pressed against an end (the apex) may back away from
      // it, in half-rows, to skip bands too narrow to use.
      final step = pitch / 2;
      final tops = <(double, int)>[(preferred, 0)];
      final away = centred > preferred + PyramidLayout._epsilon
          ? -1
          : centred < preferred - PyramidLayout._epsilon
          ? 1
          : 0;
      for (var j = 1; away != 0; j++) {
        final top = preferred + away * j * step;
        if (top < lowest - PyramidLayout._epsilon || top > highest + PyramidLayout._epsilon) break;
        tops.add((top, j));
      }

      for (final (top, drift) in tops) {
        final driftCost = drift * PyramidLayout.driftWeight;
        if (best != null && driftCost >= best.cost) break;

        final bands = _bands(top, k);
        if (bands == null) continue;

        final partition = _partition(bands);
        if (partition == null) continue;
        final cost = partition.cost + driftCost;
        if (best == null || cost < best.cost - PyramidLayout._epsilon) {
          best = _Best(bands: bands, rows: partition.rows, cost: cost, driftCost: driftCost);
          if (fitOnly) return _build(best);
        }
      }
    }

    if (best == null) return PyramidLayout._none;
    if (reorder) best = _refine(best);
    return _build(best);
  }

  /// The bands of a [k]-row stack starting at [top], nearest the focus first.
  /// Null when one can't hold even the narrowest chip, or all of them together
  /// can't hold every chip.
  List<_Band>? _bands(double top, int k) {
    final bands = <_Band>[];
    var capacity = 0.0;
    for (var i = 0; i < k; i++) {
      final y = top + i * pitch;
      final span = ConvexRegion.bandSpan(polygon, y, y + rowHeight);
      if (span == null || span.$2 - span.$1 < narrowest - PyramidLayout._epsilon) return null;
      final outline = ConvexRegion.bandSpan(shape, y, y + rowHeight);
      final ideal = outline == null ? 0.0 : outline.$2 - outline.$1;
      bands.add(_Band(y, span.$1, span.$2, math.max(ideal, span.$2 - span.$1)));
      capacity += span.$2 - span.$1;
    }
    if (capacity < prefix.last + spacing * (count - k) - PyramidLayout._epsilon) return null;

    final centre = focus.dy - rowHeight / 2;
    // Stable, so equally distant bands keep their top-to-bottom order.
    mergeSort(
      bands,
      compare: (a, b) => (a.top - centre).abs().compareTo((b.top - centre).abs()),
    );
    return bands;
  }

  /// The best split of the chips, in order, into one non-empty row per band.
  _Partition? _partition(List<_Band> bands) {
    final k = bands.length;
    final n = count;
    const infinity = double.infinity;
    // cost[j][i]: the first i chips in the first j bands.
    final cost = List.generate(k + 1, (_) => List.filled(n + 1, infinity));
    final from = List.generate(k + 1, (_) => List.filled(n + 1, -1));
    cost[0][0] = 0;

    for (var j = 1; j <= k; j++) {
      final band = bands[j - 1];
      for (var i = j; i <= n - (k - j); i++) {
        for (var s = i - 1; s >= j - 1; s--) {
          final width = prefix[i] - prefix[s] + spacing * (i - s - 1);
          if (width > band.width + PyramidLayout._epsilon) break;
          final previous = cost[j - 1][s];
          if (previous == infinity) continue;
          final total = previous + _rowCost(band, width);
          if (total < cost[j][i]) {
            cost[j][i] = total;
            from[j][i] = s;
          }
        }
      }
    }

    if (cost[k][n] == infinity) return null;
    final rows = List.generate(k, (_) => <int>[]);
    var end = n;
    for (var j = k; j >= 1; j--) {
      final start = from[j][end];
      rows[j - 1].addAll([for (var i = start; i < end; i++) i]);
      end = start;
    }
    return _Partition(rows, cost[k][n]);
  }

  /// Moves or swaps single chips between rows while that lowers the cost.
  _Best _refine(_Best best) {
    final bands = best.bands;
    final rows = [
      for (final row in best.rows) [...row],
    ];
    final rowCosts = [
      for (var j = 0; j < rows.length; j++) _rowCost(bands[j], _rowWidth(rows[j])),
    ];

    bool fits(int j, double width) => width <= bands[j].width + PyramidLayout._epsilon;

    bool tryMoves() {
      for (var a = 0; a < rows.length; a++) {
        for (var b = 0; b < rows.length; b++) {
          if (a == b) continue;
          // Move one chip from a to b.
          if (rows[a].length > 1) {
            for (final chip in [...rows[a]]) {
              final widthA = _rowWidth(rows[a].where((i) => i != chip));
              final widthB = _rowWidth([...rows[b], chip]);
              if (!fits(b, widthB)) continue;
              final costA = _rowCost(bands[a], widthA);
              final costB = _rowCost(bands[b], widthB);
              if (costA + costB < rowCosts[a] + rowCosts[b] - PyramidLayout._epsilon) {
                rows[a].remove(chip);
                rows[b]
                  ..add(chip)
                  ..sort();
                rowCosts[a] = costA;
                rowCosts[b] = costB;
                return true;
              }
            }
          }
          // Swap a chip of a with one of b.
          if (a < b) {
            for (final x in [...rows[a]]) {
              for (final y in [...rows[b]]) {
                if (widths[x] == widths[y]) continue;
                final widthA = _rowWidth([...rows[a].where((i) => i != x), y]);
                final widthB = _rowWidth([...rows[b].where((i) => i != y), x]);
                if (!fits(a, widthA) || !fits(b, widthB)) continue;
                final costA = _rowCost(bands[a], widthA);
                final costB = _rowCost(bands[b], widthB);
                if (costA + costB < rowCosts[a] + rowCosts[b] - PyramidLayout._epsilon) {
                  rows[a]
                    ..remove(x)
                    ..add(y)
                    ..sort();
                  rows[b]
                    ..remove(y)
                    ..add(x)
                    ..sort();
                  rowCosts[a] = costA;
                  rowCosts[b] = costB;
                  return true;
                }
              }
            }
          }
        }
      }
      return false;
    }

    // Each accepted change lowers the cost, so this ends; the cap only bounds
    // the work on very long lines.
    for (var round = 0; round < count * 8 && tryMoves(); round++) {}

    return _Best(
      bands: bands,
      rows: rows,
      cost: rowCosts.fold(0.0, (sum, cost) => sum + cost) + best.driftCost,
      driftCost: best.driftCost,
    );
  }

  PyramidLayout _build(_Best best) {
    final rects = List<Rect>.filled(count, Rect.zero);
    final ordered = <(double, List<int>)>[];
    for (var j = 0; j < best.bands.length; j++) {
      final band = best.bands[j];
      final members = best.rows[j];
      var x = _rowStart(band, _rowWidth(members));
      for (final i in members) {
        final size = chips[i];
        rects[i] = Rect.fromLTWH(
          x,
          band.top + (rowHeight - size.height) / 2,
          size.width,
          size.height,
        );
        x += size.width + spacing;
      }
      ordered.add((band.top, members));
    }
    ordered.sort((a, b) => a.$1.compareTo(b.$1));
    return PyramidLayout._(
      fits: true,
      rects: rects,
      rows: [for (final (_, members) in ordered) List.unmodifiable(members)],
      cost: best.cost,
    );
  }
}

class _Partition {
  const _Partition(this.rows, this.cost);

  final List<List<int>> rows;
  final double cost;
}

class _Best {
  const _Best({
    required this.bands,
    required this.rows,
    required this.cost,
    required this.driftCost,
  });

  /// Nearest the focus first, matching [rows].
  final List<_Band> bands;
  final List<List<int>> rows;
  final double cost;
  final double driftCost;
}
