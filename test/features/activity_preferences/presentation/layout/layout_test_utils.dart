import 'dart:ui';

import 'package:coflow_users_v2/features/activity_preferences/presentation/layout/layout.dart';
import 'package:flutter_test/flutter_test.dart';

/// A chip about as big as the real one for [label] (medium 14 text): start
/// padding, the +/✓ slot, the text, end padding; 10 above and below a 19.6
/// line.
Size chipFor(String label, {double scale = 1}) =>
    Size(12 + 20 + label.length * 7.6 * scale + 16, 20 + 19.6 * scale);

List<Size> chipsFor(List<String> labels, {double scale = 1}) => [
  for (final label in labels) chipFor(label, scale: scale),
];

// The test API's tags on 2026-12-02.
const sky = ['Skydiving', 'Parachuting', 'Paragliding', 'Wind Tunnel', 'Paramotoring'];
const sea = [
  'Kayaking',
  'Scuba Diving',
  'Kite Surfing',
  'Surfing',
  'Stand Up Paddle',
  'Snorkeling',
  'Freediving',
];
const earth = ['Horse Riding', 'Rock Climbing'];
const energy = [
  'Dance',
  'Crossfit',
  'Functional Training',
  'Calisthenics',
  'Yoga',
  'Animal Flow',
  'Aerial Arts',
  'Pole Dancing',
];

/// Whether [point] is inside the convex [polygon], give or take [slack].
bool contains(List<Offset> polygon, Offset point, {double slack = 1e-6}) {
  var sign = 0;
  for (var i = 0; i < polygon.length; i++) {
    final a = polygon[i];
    final b = polygon[(i + 1) % polygon.length];
    final edge = b - a;
    final distance = (edge.dx * (point.dy - a.dy) - edge.dy * (point.dx - a.dx)) / edge.distance;
    if (distance.abs() <= slack) continue;
    final side = distance.sign.toInt();
    if (sign == 0) {
      sign = side;
    } else if (side != sign) {
      return false;
    }
  }
  return true;
}

/// Every rect is inside [region], at least [margin] from its edges.
void expectInside(List<Rect> rects, List<Offset> region, double margin) {
  final inner = ConvexRegion.inset(region, margin);
  expect(inner, isNotEmpty);
  for (final rect in rects) {
    for (final corner in [rect.topLeft, rect.topRight, rect.bottomLeft, rect.bottomRight]) {
      expect(contains(inner, corner, slack: 1e-3), isTrue, reason: '$rect leaves the region');
    }
  }
}

/// No two rects come closer than [gap].
void expectNoOverlaps(List<Rect> rects, {double gap = 0}) {
  for (var i = 0; i < rects.length; i++) {
    for (var j = i + 1; j < rects.length; j++) {
      final a = rects[i].inflate(gap / 2 - 1e-3);
      final b = rects[j].inflate(gap / 2 - 1e-3);
      expect(a.overlaps(b), isFalse, reason: '${rects[i]} and ${rects[j]} overlap');
    }
  }
}

void expectRectClose(Rect actual, Rect expected) {
  expect(actual.left, closeTo(expected.left, 1e-6));
  expect(actual.top, closeTo(expected.top, 1e-6));
  expect(actual.right, closeTo(expected.right, 1e-6));
  expect(actual.bottom, closeTo(expected.bottom, 1e-6));
}

double rowWidth(PyramidLayout layout, List<int> row) =>
    layout.rects[row.last].right - layout.rects[row.first].left;

double rowCentre(PyramidLayout layout, List<int> row) =>
    (layout.rects[row.first].left + layout.rects[row.last].right) / 2;

/// How much of its band's span a row uses.
double fillOf(PyramidLayout layout, List<int> row, List<Offset> region, double margin) {
  final rect = layout.rects[row.first];
  final span = ConvexRegion.bandSpan(ConvexRegion.inset(region, margin), rect.top, rect.bottom)!;
  return rowWidth(layout, row) / (span.$2 - span.$1);
}

/// [rect] reflected across the vertical line x = [axis].
Rect mirrored(Rect rect, double axis) =>
    Rect.fromLTRB(2 * axis - rect.right, rect.top, 2 * axis - rect.left, rect.bottom);
