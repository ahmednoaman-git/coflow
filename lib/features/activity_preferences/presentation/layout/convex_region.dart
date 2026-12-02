import 'dart:math' as math;
import 'dart:ui';

/// Small helpers for convex polygons, given as their vertices in order
/// (either winding).
abstract final class ConvexRegion {
  static const double _epsilon = 1e-9;

  /// Twice the signed area: positive when the vertices run clockwise on screen
  /// (y pointing down).
  static double _signedArea2(List<Offset> polygon) {
    var sum = 0.0;
    for (var i = 0; i < polygon.length; i++) {
      final a = polygon[i];
      final b = polygon[(i + 1) % polygon.length];
      sum += a.dx * b.dy - b.dx * a.dy;
    }
    return sum;
  }

  /// The part of [polygon] where `(p - origin) · normal >= 0`.
  static List<Offset> clip(List<Offset> polygon, Offset origin, Offset normal) {
    double side(Offset p) => (p.dx - origin.dx) * normal.dx + (p.dy - origin.dy) * normal.dy;

    final result = <Offset>[];
    for (var i = 0; i < polygon.length; i++) {
      final current = polygon[i];
      final next = polygon[(i + 1) % polygon.length];
      final a = side(current);
      final b = side(next);
      if (a >= 0) result.add(current);
      if ((a >= 0) != (b >= 0)) {
        final t = a / (a - b);
        result.add(Offset.lerp(current, next, t)!);
      }
    }
    return result.length < 3 ? const [] : result;
  }

  /// [polygon] shrunk so that every point is at least [margin] from each of
  /// its edges. Empty when nothing is that far inside.
  static List<Offset> inset(List<Offset> polygon, double margin) {
    if (polygon.length < 3) return const [];
    if (margin <= 0) return polygon;
    final clockwise = _signedArea2(polygon) > 0;
    var result = polygon;
    for (var i = 0; i < polygon.length && result.isNotEmpty; i++) {
      final a = polygon[i];
      final b = polygon[(i + 1) % polygon.length];
      final edge = b - a;
      final length = edge.distance;
      if (length < _epsilon) continue;
      // The interior is to the right of each edge when the winding is
      // clockwise on screen, and to the left otherwise.
      final inward = clockwise
          ? Offset(-edge.dy, edge.dx) / length
          : Offset(edge.dy, -edge.dx) / length;
      result = clip(result, a + inward * margin, inward);
    }
    return result;
  }

  /// Where the horizontal line at [y] crosses [polygon], as (left, right), or
  /// null when it misses.
  static (double, double)? spanAt(List<Offset> polygon, double y) {
    var left = double.infinity;
    var right = double.negativeInfinity;
    for (var i = 0; i < polygon.length; i++) {
      final a = polygon[i];
      final b = polygon[(i + 1) % polygon.length];
      final low = math.min(a.dy, b.dy);
      final high = math.max(a.dy, b.dy);
      if (y < low - _epsilon || y > high + _epsilon) continue;
      if ((b.dy - a.dy).abs() < _epsilon) {
        left = math.min(left, math.min(a.dx, b.dx));
        right = math.max(right, math.max(a.dx, b.dx));
      } else {
        final x = a.dx + (b.dx - a.dx) * ((y - a.dy) / (b.dy - a.dy)).clamp(0.0, 1.0);
        left = math.min(left, x);
        right = math.max(right, x);
      }
    }
    return left > right ? null : (left, right);
  }

  /// The horizontal stretch that stays inside [polygon] for every y from
  /// [top] to [bottom], or null when there is none.
  ///
  /// A convex polygon's left side is convex and its right side concave, so
  /// the narrowest point of the band is at its top or its bottom.
  static (double, double)? bandSpan(List<Offset> polygon, double top, double bottom) {
    final upper = spanAt(polygon, top);
    final lower = spanAt(polygon, bottom);
    if (upper == null || lower == null) return null;
    final left = math.max(upper.$1, lower.$1);
    final right = math.min(upper.$2, lower.$2);
    return left > right ? null : (left, right);
  }

  static Rect bounds(List<Offset> polygon) {
    var rect = Rect.fromPoints(polygon.first, polygon.first);
    for (final point in polygon) {
      rect = rect.expandToInclude(Rect.fromPoints(point, point));
    }
    return rect;
  }

  /// [polygon] reflected across the vertical line x = 0.
  static List<Offset> mirror(List<Offset> polygon) => [
    for (final point in polygon.reversed) Offset(-point.dx, point.dy),
  ];
}
