import 'dart:math' as math;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/widgets.dart';

/// A tag on the Preferences screen, picked and unpicked with a tap.
///
/// Picking floods it with the line's [accent] from where the finger landed,
/// morphs its + into a ✓, springs it up and throws a ring of sparks.
/// Unpicking drains the colour back into the finger and lets the chip sag.
/// Both states are the same size, so a toggle never reflows the chips around
/// it. A change that didn't come from a tap, such as a refresh, plays from the
/// middle with no haptics.
class PreferenceChip extends StatefulWidget {
  const PreferenceChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.accent,
    required this.onToggle,
  });

  final String label;
  final bool isSelected;
  final Color accent;

  /// Tapped, with the global point the toggle starts from.
  final ValueChanged<Offset> onToggle;

  static const double iconSize = 14;
  static const double iconGap = 6;

  /// Room the +/✓ takes ahead of the label.
  static const double iconSlot = iconSize + iconGap;

  static EdgeInsetsDirectional padding(BuildContext context) =>
      EdgeInsetsDirectional.fromSTEB(context.spacing.s12, 10, context.spacing.s16, 10);

  static TextStyle labelStyle(BuildContext context) => context.typography.medium14;

  /// The size a chip for [label] lays out at, measured the way its [Text]
  /// lays the label out (the same style, text scale, locale and height
  /// behaviour), so a layout can place chips before building them. Widths are
  /// rounded up, so a chip given exactly this size never truncates its label.
  ///
  /// Past [maxWidth] the label is cut short with an ellipsis instead.
  static Size measure(BuildContext context, String label, {double maxWidth = double.infinity}) {
    final defaults = DefaultTextStyle.of(context);
    var style = defaults.style.merge(labelStyle(context));
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final direction = Directionality.of(context);
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: direction,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
      locale: Localizations.maybeLocaleOf(context),
      textWidthBasis: defaults.textWidthBasis,
      textHeightBehavior: defaults.textHeightBehavior ?? DefaultTextHeightBehavior.maybeOf(context),
    )..layout();
    final insets = padding(context).resolve(direction);
    final size = Size(
      math.min(insets.horizontal + iconSlot + painter.width.ceilToDouble(), maxWidth),
      insets.vertical + math.max(iconSize, painter.height),
    );
    painter.dispose();
    return size;
  }

  /// What reads on a fill of [accent]: white on the deeper accents (Sky,
  /// Energy), and the brand's navy on the light ones (Sea, Earth, and every
  /// accent in the dark theme), where white wouldn't read.
  static Color inkOn(BuildContext context, Color accent) {
    if (ThemeData.estimateBrightnessForColor(accent) == Brightness.dark) {
      return context.colors.textWhite;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? context.colors.signatureBlueSecondary : context.colors.signatureBlue;
  }

  @override
  State<PreferenceChip> createState() => _PreferenceChipState();
}

class _PreferenceChipState extends State<PreferenceChip> with TickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    reverseDuration: const Duration(milliseconds: 380),
    value: widget.isSelected ? 1 : 0,
  );
  late final AnimationController _spring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
  );

  late final Animation<double> _flood = CurvedAnimation(
    parent: _fill,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  late final Animation<double> _morph = CurvedAnimation(
    parent: _fill,
    curve: const ElasticOutCurve(0.55),
    reverseCurve: Curves.easeInBack,
  );

  /// Up past full size, then wobbling back.
  static final Animatable<double> _pickSpring = TweenSequence([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 1.12).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 18,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.12, end: 1.0).chain(CurveTween(curve: const ElasticOutCurve(0.35))),
      weight: 82,
    ),
  ]);

  /// A quick sag, then back up.
  static final Animatable<double> _unpickSpring = TweenSequence([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 0.92).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 0.92, end: 1.0).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 70,
    ),
  ]);

  Animatable<double> _springTween = _pickSpring;
  bool _burstIsPick = true;

  /// Where the last press landed, in the chip's own space.
  Offset? _press;

  /// Where the colour floods from and drains back to. Null means the middle.
  Offset? _origin;
  bool _toggledByTap = false;

  @override
  void didUpdateWidget(PreferenceChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSelected != widget.isSelected) _play(picked: widget.isSelected);
  }

  @override
  void dispose() {
    _fill.dispose();
    _spring.dispose();
    _burst.dispose();
    super.dispose();
  }

  void _handleTap() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final from = _press ?? box.size.center(Offset.zero);
    _origin = from;
    _toggledByTap = true;
    widget.isSelected ? HapticFeedback.selectionClick() : HapticFeedback.lightImpact();
    widget.onToggle(box.localToGlobal(from));
  }

  void _play({required bool picked}) {
    if (!_toggledByTap) _origin = null;
    _toggledByTap = false;

    if (MediaQuery.disableAnimationsOf(context)) {
      _fill.value = picked ? 1 : 0;
      return;
    }
    picked ? _fill.forward() : _fill.reverse();
    _springTween = picked ? _pickSpring : _unpickSpring;
    _spring.forward(from: 0);
    _burstIsPick = picked;
    _burst.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    final highlight = Color.lerp(accent, context.colors.textWhite, 0.45)!;

    Widget face({required bool picked}) => _ChipFace(
      label: widget.label,
      accent: accent,
      picked: picked,
      morph: _morph.value,
    );

    return Semantics(
      selected: widget.isSelected,
      child: Listener(
        onPointerDown: (event) => _press = event.localPosition,
        child: TappableScale(
          onTap: _handleTap,
          scaleEnd: 0.9,
          animationDuration: const Duration(milliseconds: 120),
          animationCurve: Curves.easeOutCubic,
          shape: const StadiumBorder(),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: AnimatedBuilder(
            animation: Listenable.merge([_fill, _spring]),
            builder: (context, _) {
              final flood = _flood.value;
              return Transform.scale(
                scale: _springTween.evaluate(_spring),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (flood > 0)
                      Positioned.fill(
                        child: _Glow(color: accent, amount: flood),
                      ),
                    face(picked: false),
                    if (flood > 0)
                      Positioned.fill(
                        child: flood >= 1
                            ? face(picked: true)
                            : ClipPath(
                                clipper: _FloodClipper(origin: _origin, amount: flood),
                                child: face(picked: true),
                              ),
                      ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _BurstPainter(
                            progress: _burst,
                            color: accent,
                            highlight: highlight,
                            pick: _burstIsPick,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The chip's surface and content in one state. The picked face is laid over
/// the unpicked one and revealed by the flood.
class _ChipFace extends StatelessWidget {
  const _ChipFace({
    required this.label,
    required this.accent,
    required this.picked,
    required this.morph,
  });

  final String label;
  final Color accent;
  final bool picked;

  /// Progress of the + to ✓ morph, which can overshoot 0..1 on the spring.
  final double morph;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = PreferenceChip.labelStyle(context);

    final decoration = picked
        ? ShapeDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [Color.lerp(accent, colors.textWhite, 0.22)!, accent],
            ),
            shape: StadiumBorder(
              side: BorderSide(
                color: Color.lerp(accent, colors.textWhite, 0.4)!.withValues(alpha: 0.7),
              ),
            ),
          )
        : ShapeDecoration(
            color: PreferencesGlass.fill(context),
            shape: StadiumBorder(side: BorderSide(color: PreferencesGlass.rim(context))),
            shadows: context.shadows.xs,
          );

    final onAccent = PreferenceChip.inkOn(context, accent);

    return DecoratedBox(
      decoration: decoration,
      child: Padding(
        padding: PreferenceChip.padding(context),
        child: Row(
          mainAxisSize: .min,
          spacing: PreferenceChip.iconGap,
          children: [
            SizedBox.square(
              dimension: PreferenceChip.iconSize,
              child: CustomPaint(
                painter: _PlusCheckPainter(
                  t: morph,
                  color: picked ? onAccent : colors.textTertiary,
                ),
              ),
            ),
            // One line, so every chip in a row is the same height; a label
            // longer than the chip may be is cut short.
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: picked ? style.withColor(onAccent) : style.primary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A glow in the line's colour under a picked chip, rising with the flood.
class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.amount});

  final Color color;
  final double amount;

  @override
  Widget build(BuildContext context) {
    // A coloured glow, not elevation, so it isn't one of the theme's shadows;
    // it stays visible in dark mode, where those are off.
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        shadows: [
          BoxShadow(
            color: color.withValues(alpha: 0.42 * amount),
            blurRadius: 18,
            spreadRadius: -3,
            offset: Offset(0, 6 * amount),
          ),
        ],
      ),
    );
  }
}

/// A circle growing from [origin] (the middle when null) until it covers the
/// chip.
class _FloodClipper extends CustomClipper<Path> {
  const _FloodClipper({required this.origin, required this.amount});

  final Offset? origin;
  final double amount;

  @override
  Path getClip(Size size) {
    final center = origin ?? size.center(Offset.zero);
    final corners = [
      Offset.zero,
      size.topRight(Offset.zero),
      size.bottomLeft(Offset.zero),
      size.bottomRight(Offset.zero),
    ];
    final reach = corners.map((corner) => (corner - center).distance).reduce(math.max);
    return Path()..addOval(Rect.fromCircle(center: center, radius: reach * amount));
  }

  @override
  bool shouldReclip(_FloodClipper oldClipper) =>
      oldClipper.origin != origin || oldClipper.amount != amount;
}

/// A + that folds into a ✓ as [t] goes from 0 to 1. Each of the plus's two
/// strokes becomes one stroke of the check.
class _PlusCheckPainter extends CustomPainter {
  const _PlusCheckPainter({required this.t, required this.color});

  final double t;
  final Color color;

  static const _plus = [
    (Offset(0.5, 0.14), Offset(0.5, 0.86)),
    (Offset(0.14, 0.5), Offset(0.86, 0.5)),
  ];
  static const _check = [
    (Offset(0.12, 0.54), Offset(0.40, 0.80)),
    (Offset(0.40, 0.80), Offset(0.90, 0.24)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;

    Offset point(Offset from, Offset to) {
      // Not clamped: the elastic curve overshoots, and so does the check.
      final unit = from + (to - from) * t;
      return Offset(unit.dx * size.width, unit.dy * size.height);
    }

    for (var i = 0; i < 2; i++) {
      canvas.drawLine(
        point(_plus[i].$1, _check[i].$1),
        point(_plus[i].$2, _check[i].$2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PlusCheckPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}

/// The burst around a toggled chip. A pick sends out a shock ring and a halo
/// of sparks. An unpick shows a faint ring closing back onto the outline.
class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.progress,
    required this.color,
    required this.highlight,
    required this.pick,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final Color highlight;
  final bool pick;

  static const int _sparks = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final rect = Offset.zero & size;

    RRect outline(double inflate) => RRect.fromRectAndRadius(
      rect.inflate(inflate),
      Radius.circular(size.height / 2 + inflate),
    );

    final ring = Paint()..style = PaintingStyle.stroke;

    if (!pick) {
      final inflate = 10 * (1 - Curves.easeOutCubic.transform(t));
      ring
        ..strokeWidth = 1.6
        ..color = color.withValues(alpha: 0.45 * math.sin(t * math.pi));
      canvas.drawRRect(outline(inflate), ring);
      return;
    }

    final out = Curves.easeOutCubic.transform(t);
    ring
      ..strokeWidth = 2.4 * (1 - t)
      ..color = color.withValues(alpha: 0.6 * (1 - t));
    canvas.drawRRect(outline(3 + 14 * out), ring);

    final center = rect.center;
    final dot = Paint();
    for (var i = 0; i < _sparks; i++) {
      final angle = i / _sparks * 2 * math.pi + 0.35 * math.sin(i * 7.3);
      final direction = Offset(math.cos(angle), math.sin(angle));
      // From the chip's edge (as an ellipse), out along the same line.
      final start = center + Offset(direction.dx * size.width / 2, direction.dy * size.height / 2);
      final reach = 12.0 + 12 * ((i * 37) % 5) / 4;
      dot.color = (i % 3 == 0 ? highlight : color).withValues(alpha: 1 - t);
      canvas.drawCircle(
        start + direction * reach * out,
        (i.isEven ? 2.6 : 1.8) * (1 - 0.8 * t),
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.highlight != highlight ||
      oldDelegate.pick != pick;
}
