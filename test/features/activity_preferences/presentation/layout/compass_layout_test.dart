import 'dart:ui';

import 'package:coflow_users_v2/features/activity_preferences/presentation/layout/layout.dart';
import 'package:flutter_test/flutter_test.dart';

import 'layout_test_utils.dart';

void main() {
  const hub = 80.0;
  const badge = 74.0;
  const cut = hub / 2 + 8 + badge;

  // The phone on the test bench: 411 wide, with the top bar and the save dock
  // over the tab bar taking about 270 of its 914.
  const phone = Size(411, 644);
  const tablet = Size(800, 1100);

  CompassLayout solve(
    Size content,
    Map<CompassSide, List<Size>> chips, {
    TextDirection textDirection = TextDirection.ltr,
  }) => CompassLayout.solve(
    content: content,
    chips: chips,
    hubDiameter: hub,
    badgeExtent: badge,
    textDirection: textDirection,
  );

  final real = {
    CompassSide.top: chipsFor(sky),
    CompassSide.bottom: chipsFor(sea),
    CompassSide.start: chipsFor(earth),
    CompassSide.end: chipsFor(energy),
  };

  /// Everything a valid compass promises: each line inside its own triangle
  /// and clear of the middle, and nothing overlapping.
  void expectValid(
    CompassLayout layout,
    Map<CompassSide, List<Size>> chips, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final all = <Rect>[];
    for (final MapEntry(key: side, value: sizes) in chips.entries) {
      final line = layout.lines[side]!;
      expect(line.fits, isTrue, reason: '$side does not fit');
      expect(line.rects, hasLength(sizes.length));
      for (var i = 0; i < sizes.length; i++) {
        expect(line.rects[i].width, closeTo(sizes[i].width, 1e-6));
        expect(line.rects[i].height, closeTo(sizes[i].height, 1e-6));
      }
      expectInside(
        line.rects,
        CompassLayout.regionOf(side, layout.canvas, cut: cut, textDirection: textDirection),
        12,
      );
      expectNoOverlaps(line.rects, gap: 8);
      all.addAll(line.rects);
    }
    expectNoOverlaps([...all, layout.hub, ...layout.badges.values]);
    for (final rect in all) {
      expect((Offset.zero & layout.canvas).contains(rect.topLeft), isTrue);
      expect((Offset.zero & layout.canvas).contains(rect.bottomRight), isTrue);
    }
  }

  test('a tablet fits every line on the screen as it is', () {
    final layout = solve(tablet, real);
    expectValid(layout, real);
    expect(layout.canvas, tablet);
    expect(layout.grew, isFalse);
    expect(layout.visible, Offset.zero & tablet);
  });

  test('on a phone the side lines need room, so the canvas widens, then fits', () {
    final layout = solve(phone, real);
    expectValid(layout, real);
    expect(layout.grew, isTrue);
    expect(layout.canvas.width, greaterThan(phone.width));
    expect(layout.canvas.height, greaterThanOrEqualTo(phone.height));
    // Not much more than it needs.
    expect(layout.canvas.longestSide, lessThan(phone.longestSide * 1.6));
    // The content area at rest is centred on the hub.
    expect(layout.visible.center, layout.center);
    expect(layout.visible.size, phone);
  });

  test('the badges sit between the hub and their triangles', () {
    final layout = solve(tablet, real);
    final center = layout.center;
    expect(layout.badges[CompassSide.top]!.center.dy, lessThan(center.dy));
    expect(layout.badges[CompassSide.bottom]!.center.dy, greaterThan(center.dy));
    expect(layout.badges[CompassSide.start]!.center.dx, lessThan(center.dx));
    expect(layout.badges[CompassSide.end]!.center.dx, greaterThan(center.dx));
    for (final rect in layout.badges.values) {
      expect(rect.size, const Size(badge, badge));
    }
  });

  test('an empty line gets no badge and no triangle', () {
    final chips = {
      CompassSide.top: chipsFor(sky),
      CompassSide.bottom: const <Size>[],
      CompassSide.end: chipsFor(energy),
    };
    final layout = solve(tablet, chips);
    expect(layout.badges.keys, unorderedEquals([CompassSide.top, CompassSide.end]));
    expect(layout.lines.keys, unorderedEquals([CompassSide.top, CompassSide.end]));
  });

  test('a single tag on a single line', () {
    final chips = {
      CompassSide.top: chipsFor(['Yoga']),
    };
    final layout = solve(phone, chips);
    expectValid(layout, chips);
    expect(layout.grew, isFalse);
  });

  test('right to left mirrors the whole compass: Earth swaps to the right', () {
    final ltr = solve(phone, real);
    final rtl = solve(phone, real, textDirection: TextDirection.rtl);
    expectValid(rtl, real, textDirection: TextDirection.rtl);
    expect(rtl.canvas, ltr.canvas);
    final axis = ltr.center.dx;
    expect(rtl.badges[CompassSide.start]!.center.dx, greaterThan(axis));
    for (final side in real.keys) {
      expectRectClose(rtl.badges[side]!, mirrored(ltr.badges[side]!, axis));
      for (var i = 0; i < real[side]!.length; i++) {
        expectRectClose(rtl.lines[side]!.rects[i], mirrored(ltr.lines[side]!.rects[i], axis));
      }
    }
  });

  test('large text grows the canvas instead of shrinking or overlapping chips', () {
    final large = {
      for (final MapEntry(:key, :value) in {
        CompassSide.top: sky,
        CompassSide.bottom: sea,
        CompassSide.start: earth,
        CompassSide.end: energy,
      }.entries)
        key: chipsFor(value, scale: 2),
    };
    final normal = solve(phone, real);
    final layout = solve(phone, large);
    expectValid(layout, large);
    expect(
      layout.canvas.width * layout.canvas.height,
      greaterThan(normal.canvas.width * normal.canvas.height),
    );
  });

  test('a label longer than the screen is wide grows the canvas until it fits', () {
    final chips = {
      ...real,
      CompassSide.top: [...chipsFor(sky), const Size(395, 40)],
    };
    final layout = solve(phone, chips);
    expectValid(layout, chips);
  });

  test('many tags on one line overflow into a larger canvas', () {
    final chips = {
      ...real,
      CompassSide.bottom: chipsFor([for (var i = 0; i < 5; i++) ...sea]),
    };
    final layout = solve(phone, chips);
    expectValid(layout, chips);
    expect(layout.canvas.height, greaterThan(phone.height));
  });

  group('sidesFor', () {
    test('puts each element where the design does', () {
      expect(CompassLayout.sidesFor([1, 2, 3, 4]), {
        1: CompassSide.top,
        2: CompassSide.bottom,
        3: CompassSide.start,
        4: CompassSide.end,
      });
    });

    test('gives a line the app does not know the next free side', () {
      expect(CompassLayout.sidesFor([9, 1, 2]), {
        1: CompassSide.top,
        2: CompassSide.bottom,
        9: CompassSide.end,
      });
    });

    test('has no side for a fifth line', () {
      expect(CompassLayout.sidesFor([1, 2, 3, 4, 5]).keys, [1, 2, 3, 4]);
    });
  });

  test('a landscape area grows its height first', () {
    const landscape = Size(800, 300);
    final layout = solve(landscape, real);
    expectValid(layout, real);
    expect(layout.canvas.height, greaterThan(landscape.height));
  });
}
