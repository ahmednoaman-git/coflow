import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'preferences_atmosphere.dart';

/// One colour cloud in an [ElementMeshBackground].
@immutable
class ElementCloud {
  const ElementCloud({required this.idle, required this.vivid, required this.energy});

  /// Its colour with nothing picked.
  final Color idle;

  /// Its colour when everything in it is picked.
  final Color vivid;

  /// How much of it is picked, from 0 to 1. More energy blends its colour
  /// from [idle] toward [vivid] and, depending on the mesh's [CloudGrowth],
  /// spreads the cloud or deepens it.
  final double energy;

  @override
  bool operator ==(Object other) =>
      other is ElementCloud && other.idle == idle && other.vivid == vivid && other.energy == energy;

  @override
  int get hashCode => Object.hash(idle, vivid, energy);
}

/// How a cloud shows its energy (how much of its line is picked).
enum CloudGrowth {
  /// It spreads, growing wider until it fills much of the screen. Suits a
  /// list of sections, each of which runs the full width.
  spread,

  /// It deepens: it stays about the size of its own area, spilling only a
  /// little past it, and grows denser and more saturated there. Suits the
  /// compass, where each element owns a triangle.
  deepen,
}

/// A living mesh gradient: [cloudCount] colour clouds drift over [base], warp
/// into each other, and ripple when the [atmosphere] sends a ripple through.
///
/// Each cloud drifts round its anchor in [orbits], given as fractions of the
/// mesh less [padding]: [CloudOrbit.stacked] puts them top to bottom on
/// alternating sides, behind a list of sections, and [CloudOrbit.compass] puts
/// each element at the centre of its triangle. [shift] moves every anchor, so
/// the clouds can follow content that pans. When a cloud's energy changes, it
/// eases to the new value instead of jumping, growing as [growth] says.
///
/// It's drawn by a fragment shader (`shaders/element_mesh.frag`). Until the
/// shader loads, or if it can't, the clouds are drawn as soft radial
/// gradients instead.
class ElementMeshBackground extends StatefulWidget {
  const ElementMeshBackground({
    super.key,
    required this.atmosphere,
    required this.base,
    required this.clouds,
    this.orbits = CloudOrbit.stacked,
    this.padding = EdgeInsets.zero,
    this.growth = CloudGrowth.spread,
    this.shift,
  }) : assert(clouds.length == cloudCount),
       assert(orbits.length == cloudCount);

  static const int cloudCount = 5;

  final PreferencesAtmosphere atmosphere;
  final Color base;
  final List<ElementCloud> clouds;

  /// Where each cloud drifts, in the same order as [clouds].
  final List<CloudOrbit> orbits;

  /// Trimmed off the mesh to get the area [orbits] are fractions of, such as
  /// the bars over its top and bottom.
  final EdgeInsets padding;

  final CloudGrowth growth;

  /// Added to every cloud's position, in logical pixels.
  final ValueListenable<Offset>? shift;

  @override
  State<ElementMeshBackground> createState() => _ElementMeshBackgroundState();
}

class _ElementMeshBackgroundState extends State<ElementMeshBackground> {
  static final Future<ui.FragmentProgram?> _program = ui.FragmentProgram.fromAsset(
    'shaders/element_mesh.frag',
  ).then<ui.FragmentProgram?>((program) => program, onError: (Object _) => null);

  ui.FragmentShader? _shader;

  /// Each cloud's energy as currently drawn, easing toward its target.
  late final List<double> _energy = [for (final cloud in widget.clouds) cloud.energy];

  @override
  void initState() {
    super.initState();
    widget.atmosphere.addListener(_settle);
    _program.then((program) {
      if (!mounted || program == null) return;
      setState(() => _shader = program.fragmentShader());
    });
  }

  @override
  void didUpdateWidget(ElementMeshBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.atmosphere != widget.atmosphere) {
      oldWidget.atmosphere.removeListener(_settle);
      widget.atmosphere.addListener(_settle);
    }
    // Nothing ticks without motion, so take the new energies directly.
    if (!widget.atmosphere.animate) {
      for (var i = 0; i < _energy.length; i++) {
        _energy[i] = widget.clouds[i].energy;
      }
    }
  }

  @override
  void dispose() {
    widget.atmosphere.removeListener(_settle);
    _shader?.dispose();
    super.dispose();
  }

  void _settle() {
    final pull = 1 - math.exp(-widget.atmosphere.delta * 2.4);
    for (var i = 0; i < _energy.length; i++) {
      _energy[i] += (widget.clouds[i].energy - _energy[i]) * pull;
    }
  }

  Offset _toLocal(Offset global) {
    final box = context.findRenderObject() as RenderBox?;
    return box == null || !box.hasSize ? global : box.globalToLocal(global);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _MeshPainter(
          shader: _shader,
          atmosphere: widget.atmosphere,
          base: widget.base,
          clouds: widget.clouds,
          orbits: widget.orbits,
          padding: widget.padding,
          growth: widget.growth,
          shift: widget.shift,
          energy: _energy,
          toLocal: _toLocal,
        ),
      ),
    );
  }
}

/// Where a cloud drifts: round an anchor at ([x], [y]), as fractions of its
/// area, swaying by up to [swayX] and [swayY] of it.
@immutable
class CloudOrbit {
  const CloudOrbit(this.x, this.y, this.swayX, this.swayY, this.speedX, this.speedY, this.phase);

  final double x, y, swayX, swayY, speedX, speedY, phase;

  /// Sky, Sea, Earth and Energy top to bottom on alternating sides, behind a
  /// list of their sections; the brand's cloud roams the middle.
  static const stacked = [
    CloudOrbit(0.86, 0.10, 0.16, 0.06, 0.31, 0.27, 0.0),
    CloudOrbit(0.10, 0.36, 0.20, 0.07, 0.26, 0.34, 2.1),
    CloudOrbit(0.90, 0.62, 0.16, 0.07, 0.29, 0.23, 4.2),
    CloudOrbit(0.14, 0.90, 0.22, 0.05, 0.22, 0.30, 1.3),
    CloudOrbit(0.50, 0.50, 0.32, 0.24, 0.17, 0.19, 3.4),
  ];

  /// The compass: each element anchored on the centroid of its triangle of
  /// the area (Sky above, Sea below, Earth on the left and Energy on the
  /// right), swaying along that triangle's outer edge so it stays inside; the
  /// brand's cloud breathes in the middle. Mirror it for right-to-left text.
  static const compass = [
    CloudOrbit(0.50, 1 / 6, 0.12, 0.03, 0.31, 0.27, 0.0),
    CloudOrbit(0.50, 5 / 6, 0.12, 0.03, 0.26, 0.34, 2.1),
    CloudOrbit(1 / 6, 0.50, 0.03, 0.10, 0.29, 0.23, 4.2),
    CloudOrbit(5 / 6, 0.50, 0.03, 0.10, 0.22, 0.30, 1.3),
    CloudOrbit(0.50, 0.50, 0.06, 0.05, 0.17, 0.19, 3.4),
  ];

  /// This orbit's anchor reflected left to right.
  CloudOrbit get mirrored => CloudOrbit(1 - x, y, swayX, swayY, speedX, speedY, phase);

  @override
  bool operator ==(Object other) =>
      other is CloudOrbit &&
      other.x == x &&
      other.y == y &&
      other.swayX == swayX &&
      other.swayY == swayY &&
      other.speedX == speedX &&
      other.speedY == speedY &&
      other.phase == phase;

  @override
  int get hashCode => Object.hash(x, y, swayX, swayY, speedX, speedY, phase);

  Offset at(double t, Rect area) => Offset(
    area.left + (x + swayX * math.sin(t * speedX + phase)) * area.width,
    area.top + (y + swayY * math.cos(t * speedY + phase * 1.3)) * area.height,
  );
}

class _MeshPainter extends CustomPainter {
  _MeshPainter({
    required this.shader,
    required this.atmosphere,
    required this.base,
    required this.clouds,
    required this.orbits,
    required this.padding,
    required this.growth,
    required this.shift,
    required this.energy,
    required this.toLocal,
  }) : super(repaint: shift == null ? atmosphere : Listenable.merge([atmosphere, shift]));

  final ui.FragmentShader? shader;
  final PreferencesAtmosphere atmosphere;
  final Color base;
  final List<ElementCloud> clouds;
  final List<CloudOrbit> orbits;
  final EdgeInsets padding;
  final CloudGrowth growth;
  final ValueListenable<Offset>? shift;
  final List<double> energy;
  final Offset Function(Offset global) toLocal;

  /// A deepening cloud's peak weight, idle and fully picked. The shader takes
  /// a weighted average of the clouds, so a heavier cloud wins more of its
  /// own area, and only a little beyond it: the boundary with a neighbour
  /// moves by the log of the ratio of their weights.
  static const double _idleWeight = 1;
  static const double _fullWeight = 2.2;

  /// How much wider a deepening cloud gets when fully picked.
  static const double _overflow = 0.1;

  Rect _area(Size size) => padding.deflateRect(Offset.zero & size);

  Offset _center(int i, double t, Size size) =>
      orbits[i].at(t, _area(size)) + (shift?.value ?? Offset.zero);

  double _radius(int i, Size size) => switch (growth) {
    CloudGrowth.spread => size.height * (0.19 + 0.17 * energy[i]),
    // About the reach of a triangle of the area from its centroid.
    CloudGrowth.deepen => _area(size).shortestSide * 0.4 * (1 + _overflow * energy[i]),
  };

  double _weight(int i) => switch (growth) {
    CloudGrowth.spread => 1,
    CloudGrowth.deepen => _idleWeight + (_fullWeight - _idleWeight) * energy[i],
  };

  Color _color(int i) => Color.lerp(clouds[i].idle, clouds[i].vivid, energy[i])!;

  /// A ripple as it's drawn right now: (origin, ring radius, ring strength,
  /// glow at the origin).
  (Offset, double, double, double) _ripple(AtmosphereRipple ripple, Size size) {
    final p = ripple.progress;
    final reach = size.longestSide;
    final origin = toLocal(ripple.origin);
    double fade(double exponent) => math.pow(1 - p, exponent).toDouble();
    return switch (ripple.kind) {
      RippleKind.pick => (
        origin,
        Curves.easeOutCubic.transform(p) * reach * 0.85,
        fade(1.3) * 0.9,
        fade(2.2) * 0.9,
      ),
      RippleKind.unpick => (
        origin,
        8 + (1 - Curves.easeOutCubic.transform(p)) * 150,
        math.sin(p * math.pi) * 0.45,
        0.0,
      ),
      RippleKind.save => (
        origin,
        Curves.easeOutQuart.transform(p) * reach * 1.15,
        fade(1.1),
        fade(1.6) * 0.8,
      ),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final shader = this.shader;
    if (shader == null) {
      _paintFallback(canvas, size);
      return;
    }

    var index = 0;
    void vec4(double x, double y, double z, double w) {
      shader
        ..setFloat(index++, x)
        ..setFloat(index++, y)
        ..setFloat(index++, z)
        ..setFloat(index++, w);
    }

    void color(Color c, [double w = 0]) => vec4(c.r, c.g, c.b, w);

    final t = atmosphere.time;
    vec4(size.width, size.height, t, 0);
    color(base);
    for (var i = 0; i < ElementMeshBackground.cloudCount; i++) {
      final center = _center(i, t, size);
      vec4(center.dx, center.dy, _radius(i, size), _weight(i));
    }
    for (var i = 0; i < ElementMeshBackground.cloudCount; i++) {
      color(_color(i));
    }

    final ripples = [
      for (final ripple in atmosphere.ripples)
        if (ripple.hasStarted) ripple,
    ];
    final drawn = [for (final ripple in ripples) _ripple(ripple, size)];
    for (var i = 0; i < PreferencesAtmosphere.maxRipples; i++) {
      if (i < drawn.length) {
        final (origin, radius, strength, _) = drawn[i];
        vec4(origin.dx, origin.dy, radius, strength);
      } else {
        vec4(0, 0, 0, 0);
      }
    }
    for (var i = 0; i < PreferencesAtmosphere.maxRipples; i++) {
      if (i < drawn.length) {
        color(ripples[i].color, drawn[i].$4);
      } else {
        vec4(0, 0, 0, 0);
      }
    }

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  /// Soft radial gradients in place of the shader.
  void _paintFallback(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final t = atmosphere.time;
    // The roaming middle cloud first, so the elements' clouds sit over it.
    for (final i in [4, 0, 1, 2, 3]) {
      final center = _center(i, t, size);
      final radius = _radius(i, size) * 1.9;
      // A deepening cloud paints more solidly as it gets heavier.
      final color = switch (growth) {
        CloudGrowth.spread => _color(i),
        CloudGrowth.deepen => _color(i).withValues(alpha: _weight(i) / _fullWeight),
      };
      canvas.drawCircle(
        center,
        radius,
        Paint()..shader = ui.Gradient.radial(center, radius, [color, color.withValues(alpha: 0)]),
      );
    }
    for (final ripple in atmosphere.ripples) {
      if (!ripple.hasStarted) continue;
      final (origin, radius, strength, _) = _ripple(ripple, size);
      canvas.drawCircle(
        origin,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 24
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
          ..color = ripple.color.withValues(alpha: 0.4 * strength),
      );
    }
  }

  @override
  bool shouldRepaint(_MeshPainter oldDelegate) =>
      oldDelegate.shader != shader ||
      oldDelegate.base != base ||
      oldDelegate.atmosphere != atmosphere ||
      oldDelegate.shift != shift ||
      oldDelegate.padding != padding ||
      oldDelegate.growth != growth ||
      !listEquals(oldDelegate.orbits, orbits) ||
      !listEquals(oldDelegate.clouds, clouds);
}
