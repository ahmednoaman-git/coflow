import 'dart:math' as math;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../widgets/widgets.dart';
import 'preference_chip.dart';

/// An activity line's tile on the compass, between the hub and its tags: the
/// element's icon over its name, as in the design.
///
/// It's ringed by how much of the line is picked, fills with the line's
/// accent once anything is, shakes when the count changes, and wears the
/// count in a little pill on its corner.
class CompassLineBadge extends StatefulWidget {
  const CompassLineBadge({
    super.key,
    required this.name,
    required this.iconPath,
    required this.accent,
    required this.container,
    required this.picked,
    required this.total,
  });

  final String name;
  final String? iconPath;
  final Color accent;
  final Color container;
  final int picked;
  final int total;

  /// Room round the tile for the progress ring's band, which runs right
  /// against the tile's edge.
  static const double ringGap = ProgressRingPainter.band;
  static const double minTile = 64;
  static const double iconSize = 22;

  static TextStyle nameStyle(BuildContext context) => context.typography.medium12;

  /// The side of the square every badge takes, ring included: enough for the
  /// longest of [names] at the reader's text size, and never under [minTile].
  static double extentFor(BuildContext context, Iterable<String> names) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var width = 0.0;
    var lineHeight = 0.0;
    for (final name in names) {
      final painter = TextPainter(
        text: TextSpan(
          text: name,
          style: DefaultTextStyle.of(context).style.merge(nameStyle(context)),
        ),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      width = math.max(width, painter.width);
      lineHeight = math.max(lineHeight, painter.height);
      painter.dispose();
    }
    final tile = math.max(
      minTile,
      math.max(
        width + context.spacing.s8 * 2,
        iconSize + context.spacing.s4 + lineHeight + context.spacing.s8 * 2,
      ),
    );
    return (tile + ringGap * 2).ceilToDouble();
  }

  @override
  State<CompassLineBadge> createState() => _CompassLineBadgeState();
}

class _CompassLineBadgeState extends State<CompassLineBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void didUpdateWidget(CompassLineBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.picked != widget.picked && !MediaQuery.disableAnimationsOf(context)) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = !MediaQuery.disableAnimationsOf(context);
    final share = widget.total == 0 ? 0.0 : widget.picked / widget.total;
    final radius = context.spacing.s16;
    final ink = PreferenceChip.inkOn(context, widget.accent);

    final tile = TweenAnimationBuilder<double>(
      tween: Tween(end: widget.picked > 0 ? 1 : 0),
      duration: motion ? const Duration(milliseconds: 420) : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, active, _) {
        final color = Color.lerp(widget.accent, ink, active)!;
        return DecoratedBox(
          decoration: ShapeDecoration(
            color: Color.lerp(widget.container.withValues(alpha: 0.78), widget.accent, active),
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(radius),
              side: BorderSide(color: PreferencesGlass.rim(context, strength: 1 - active)),
            ),
            shadows: context.shadows.sm,
          ),
          child: Column(
            mainAxisAlignment: .center,
            spacing: context.spacing.s4,
            children: [
              if (widget.iconPath case final icon?)
                SvgPicture.asset(
                  icon,
                  width: CompassLineBadge.iconSize,
                  height: CompassLineBadge.iconSize,
                  colorFilter: color.colorFilter,
                ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.spacing.s4),
                child: Text(
                  widget.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CompassLineBadge.nameStyle(context).withColor(color),
                ),
              ),
            ],
          ),
        );
      },
    );

    final track = PreferencesGlass.fill(context, strength: 1.35);

    return Semantics(
      container: true,
      label: '${widget.name}, ${context.l10n.preferences_pickedCount(widget.picked)}',
      child: ExcludeSemantics(
        // The whole badge shakes as one: tile, ring and count.
        child: AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final t = _shake.value;
            return Transform.rotate(
              angle: math.sin(t * math.pi * 4) * (1 - t) * 0.2,
              child: Transform.scale(scale: 1 + math.sin(t * math.pi) * 0.1, child: child),
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: share),
                  duration: motion ? const Duration(milliseconds: 700) : Duration.zero,
                  curve: Curves.easeOutCubic,
                  builder: (context, share, child) => CustomPaint(
                    foregroundPainter: ProgressRingPainter(
                      share: share,
                      color: widget.accent,
                      track: track,
                      radius: BorderRadius.circular(radius + CompassLineBadge.ringGap),
                    ),
                    child: child,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(CompassLineBadge.ringGap),
                    child: tile,
                  ),
                ),
              ),
              PositionedDirectional(
                top: -context.spacing.s4,
                end: -context.spacing.s4,
                child: _CountPill(count: widget.picked, accent: widget.accent, ink: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The line's pick count on the badge's corner. It pops in with the first
/// pick, rolls as the count changes and shrinks away at zero.
class _CountPill extends StatelessWidget {
  const _CountPill({required this.count, required this.accent, required this.ink});

  final int count;
  final Color accent;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final motion = !MediaQuery.disableAnimationsOf(context);
    final style = context.typography.medium11.withColor(ink);

    return AnimatedScale(
      scale: count > 0 ? 1 : 0,
      duration: motion ? const Duration(milliseconds: 380) : Duration.zero,
      curve: count > 0 ? Curves.easeOutBack : Curves.easeInCubic,
      child: Container(
        constraints: BoxConstraints(minWidth: context.spacing.s24),
        padding: EdgeInsets.symmetric(horizontal: context.spacing.s8, vertical: 2),
        decoration: ShapeDecoration(
          color: accent,
          shape: StadiumBorder(side: BorderSide(color: PreferencesGlass.rim(context), width: 1.5)),
          shadows: [
            BoxShadow(
              color: accent.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: RollingText(
          // At zero it keeps showing 1 while it shrinks away.
          value: math.max(count, 1),
          text: '${math.max(count, 1)}',
          style: style,
          alignment: Alignment.center,
        ),
      ),
    );
  }
}
