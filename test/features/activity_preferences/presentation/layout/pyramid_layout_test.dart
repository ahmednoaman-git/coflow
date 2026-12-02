import 'dart:math' as math;
import 'dart:ui';

import 'package:coflow_users_v2/features/activity_preferences/presentation/layout/layout.dart';
import 'package:flutter_test/flutter_test.dart';

import 'layout_test_utils.dart';

void main() {
  // The triangles of a phone-sized and a tablet-sized area, each minus a 130px
  // core round the centre (the hub and the badges).
  const area = Size(600, 800);
  const big = Size(1000, 1400);
  final center = area.center(Offset.zero);
  final bigCenter = big.center(Offset.zero);
  final top = CompassLayout.regionOf(CompassSide.top, area, cut: 130);
  final bigTop = CompassLayout.regionOf(CompassSide.top, big, cut: 130);
  final bigStart = CompassLayout.regionOf(CompassSide.start, big, cut: 130);

  PyramidLayout solve(
    List<Offset> region,
    Offset focus,
    List<Size> chips, {
    TextDirection textDirection = TextDirection.ltr,
    bool reorder = true,
    bool fitOnly = false,
  }) => PyramidLayout.solve(
    region: region,
    focus: focus,
    chips: chips,
    margin: 12,
    textDirection: textDirection,
    reorder: reorder,
    fitOnly: fitOnly,
  );

  PyramidLayout solveTop(List<Size> chips) => solve(top, center, chips);

  PyramidLayout solveBig(
    List<Size> chips, {
    TextDirection textDirection = TextDirection.ltr,
    bool reorder = true,
  }) => solve(bigTop, bigCenter, chips, textDirection: textDirection, reorder: reorder);

  group('ConvexRegion', () {
    const square = [Offset.zero, Offset(100, 0), Offset(100, 100), Offset(0, 100)];

    test('insets either winding by the margin', () {
      for (final polygon in [square, square.reversed.toList()]) {
        expectRectClose(
          ConvexRegion.bounds(ConvexRegion.inset(polygon, 10)),
          const Rect.fromLTRB(10, 10, 90, 90),
        );
      }
    });

    test('an inset past the middle is empty', () {
      expect(ConvexRegion.inset(square, 60), isEmpty);
    });

    test("a band's span is its narrowest point", () {
      const triangle = [Offset.zero, Offset(100, 0), Offset(50, 100)];
      final (left, right) = ConvexRegion.bandSpan(triangle, 40, 60)!;
      expect(left, closeTo(30, 1e-9));
      expect(right, closeTo(70, 1e-9));
      expect(ConvexRegion.bandSpan(triangle, 90, 110), isNull);
    });
  });

  group('PyramidLayout in a top triangle', () {
    test('a single tag sits on the axis, against the apex', () {
      final layout = solveTop([chipFor('Skydiving')]);
      expect(layout.fits, isTrue);
      expect(layout.rows, [
        [0],
      ]);
      final rect = layout.rects.single;
      expect(rect.center.dx, closeTo(center.dx, 1e-6));
      // Its band ends where the region does: at the cut, less the margin.
      expect(rect.bottom, closeTo(center.dy - 130 - 12, 1e-6));
      expectInside(layout.rects, top, 12);
    });

    test('a few tags form a centred pyramid that widens away from the apex', () {
      final layout = solveTop(chipsFor(sky));
      expect(layout.fits, isTrue);
      expectInside(layout.rects, top, 12);
      expectNoOverlaps(layout.rects, gap: 8);
      expect(layout.rows.expand((row) => row).toSet(), {0, 1, 2, 3, 4});
      expect(layout.rows.length, greaterThan(1));
      // Rows run top to bottom, so from the base toward the apex: none is
      // wider than the one above it.
      for (var i = 1; i < layout.rows.length; i++) {
        expect(
          rowWidth(layout, layout.rows[i]),
          lessThanOrEqualTo(rowWidth(layout, layout.rows[i - 1]) + 1e-6),
        );
      }
      for (final row in layout.rows) {
        expect(rowCentre(layout, row), closeTo(center.dx, 1e-6));
      }
    });

    test('many tags still fit, centred, without overlaps', () {
      final labels = [...sky, ...sea, ...energy, 'Yoga', 'Dance', 'Run'];
      final layout = solveBig(chipsFor(labels));
      expect(layout.fits, isTrue);
      expect(layout.rects, hasLength(labels.length));
      expectInside(layout.rects, bigTop, 12);
      expectNoOverlaps(layout.rects, gap: 8);
      expect(layout.rows.length, greaterThan(3));
      for (final row in layout.rows) {
        expect(rowCentre(layout, row), closeTo(bigCenter.dx, 1e-6));
      }
      // The base row is the widest and the apex row the narrowest: a pyramid,
      // not a block.
      final widths = [for (final row in layout.rows) rowWidth(layout, row)];
      expect(widths.first, widths.reduce(math.max));
      expect(widths.last, widths.reduce(math.min));
    });

    test('rows are evenly filled: none is left ragged next to full ones', () {
      final layout = solveBig(chipsFor([...sky, ...sea]));
      expect(layout.fits, isTrue);
      final fills = [for (final row in layout.rows) fillOf(layout, row, bigTop, 12)];
      expect(fills.reduce(math.max) - fills.reduce(math.min), lessThan(0.5));
    });

    test('moving chips between rows only ever lowers the cost', () {
      final chips = chipsFor([...energy, ...sea]);
      final inOrder = solveBig(chips, reorder: false);
      final reordered = solveBig(chips);
      expect(inOrder.fits, isTrue);
      expect(reordered.fits, isTrue);
      expect(reordered.cost, lessThanOrEqualTo(inOrder.cost + 1e-9));
      expectNoOverlaps(reordered.rects, gap: 8);
      expectInside(reordered.rects, bigTop, 12);
      // Each row still lists its chips in their original order.
      for (final row in reordered.rows) {
        expect(row, [...row]..sort());
      }
    });

    test('is deterministic', () {
      final chips = chipsFor([...energy, ...sky]);
      final first = solveBig(chips);
      expect(first.fits, isTrue);
      expect(solveBig(chips).rects, first.rects);
    });

    test('a label wider than any row does not fit, and nothing is laid out', () {
      final layout = solveTop([chipFor('Skydiving'), const Size(560, 40)]);
      expect(layout.fits, isFalse);
      expect(layout.rects, isEmpty);
    });

    test('too many tags for the triangle do not fit', () {
      expect(solveTop(chipsFor([for (var i = 0; i < 6; i++) ...energy])).fits, isFalse);
    });

    test('fitOnly agrees with a full solve on whether it fits', () {
      for (final labels in [
        sky,
        sea,
        energy,
        [...sea, ...energy, ...sky],
        [for (var i = 0; i < 4; i++) ...energy],
      ]) {
        final chips = chipsFor(labels);
        expect(solve(top, center, chips, fitOnly: true).fits, solveTop(chips).fits);
        expect(solve(bigTop, bigCenter, chips, fitOnly: true).fits, solveBig(chips).fits);
      }
    });

    test('larger text gives larger chips that still fit without overlaps', () {
      final layout = solveTop(chipsFor(sky, scale: 1.6));
      expect(layout.fits, isTrue);
      expectInside(layout.rects, top, 12);
      expectNoOverlaps(layout.rects, gap: 8);
    });

    test('right to left mirrors the layout across the axis', () {
      final chips = chipsFor([...sea, ...sky]);
      final ltr = solveBig(chips);
      final rtl = solveBig(chips, textDirection: TextDirection.rtl);
      expect(ltr.fits, isTrue);
      expect(rtl.rows, ltr.rows);
      for (var i = 0; i < chips.length; i++) {
        expectRectClose(rtl.rects[i], mirrored(ltr.rects[i], bigCenter.dx));
      }
      // So each row reads right to left.
      for (final row in rtl.rows.where((row) => row.length > 1)) {
        expect(rtl.rects[row.first].left, greaterThan(rtl.rects[row.last].left));
      }
    });

    test('no tags lay out nothing', () {
      expect(solveTop(const []), PyramidLayout.empty);
    });
  });

  group('PyramidLayout in a side triangle', () {
    PyramidLayout solveStart(List<Size> chips) => solve(bigStart, bigCenter, chips);

    test('rows stack round the axis and gather against the badge', () {
      final layout = solveStart(chipsFor(sea));
      expect(layout.fits, isTrue);
      expectInside(layout.rects, bigStart, 12);
      expectNoOverlaps(layout.rects, gap: 8);

      // Centred on the triangle's axis (mid-height).
      final topEdge = layout.rects.map((rect) => rect.top).reduce(math.min);
      final bottomEdge = layout.rects.map((rect) => rect.bottom).reduce(math.max);
      expect((topEdge + bottomEdge) / 2, closeTo(bigCenter.dy, 1e-6));

      // Each row ends as near the centre as its band allows: the middle rows
      // against the cut, the outer ones against the diagonals.
      final region = ConvexRegion.inset(bigStart, 12);
      for (final row in layout.rows) {
        final last = layout.rects[row.last];
        final span = ConvexRegion.bandSpan(region, last.top, last.bottom)!;
        expect(last.right, closeTo(span.$2, 1e-6));
      }
    });

    test('a sideways pyramid tapers above and below mid-height', () {
      final layout = solveStart(chipsFor([...energy, ...sea, ...sky]));
      expect(layout.fits, isTrue);
      expectInside(layout.rects, bigStart, 12);
      expectNoOverlaps(layout.rects, gap: 8);
      final widths = [for (final row in layout.rows) rowWidth(layout, row)];
      expect(widths.length, greaterThanOrEqualTo(3));
      expect(widths.first, lessThan(widths.reduce(math.max)));
      expect(widths.last, lessThan(widths.reduce(math.max)));
    });

    test('right to left puts the rows against the badge from the other side', () {
      final chips = chipsFor(sea);
      final ltr = solveStart(chips);
      final rtl = solve(
        ConvexRegion.mirror(bigStart).map((p) => p.translate(big.width, 0)).toList(),
        bigCenter,
        chips,
        textDirection: TextDirection.rtl,
      );
      expect(rtl.fits, isTrue);
      for (var i = 0; i < chips.length; i++) {
        expectRectClose(rtl.rects[i], mirrored(ltr.rects[i], bigCenter.dx));
      }
    });
  });
}
