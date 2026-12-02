import 'dart:math' as math;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/entities/entities.dart';
import '../widgets/widgets.dart';
import 'preference_chip.dart';

/// A tag was tapped: its id, its line's accent, and the global point it was
/// tapped at.
typedef PreferenceToggle = void Function(int tagId, Color accent, Offset origin);

/// One activity line on the Preferences screen: its element badge (Sky, Sea,
/// Earth or Energy) and its tags as floating toggle chips in the line's
/// colour.
///
/// The badge is ringed by how much of the line is picked and gives a little
/// shake whenever that changes. The section's entrance is staggered by [index]
/// and its chips pop in one after another.
class PreferenceLineSection extends StatelessWidget {
  const PreferenceLineSection({
    super.key,
    required this.line,
    required this.selectedTagIds,
    required this.onToggle,
    required this.atmosphere,
    this.index = 0,
    this.seedOffset = 0,
  });

  final PreferenceActivityLineEntity line;
  final Set<int> selectedTagIds;
  final PreferenceToggle onToggle;
  final PreferencesAtmosphere atmosphere;

  /// Position among the sections, for the entrance stagger.
  final int index;

  /// How many chips the sections above hold, so the float wave runs on from
  /// one section to the next.
  final int seedOffset;

  static const double tileSize = 44;

  /// Space between the tile and the progress ring around it.
  static const double ringGap = 5;

  /// The line's (accent, container) colours. Lines the app doesn't know get
  /// the brand's.
  static (Color, Color) colorsFor(BuildContext context, int lineId) => isKnown(lineId)
      ? ActivityLineEntity.fromId(lineId).getColors(context)
      : (context.colors.signatureBlue, context.colors.signatureBlueSecondary);

  static bool isKnown(int lineId) => ActivityLineEntity.all.any((known) => known.id == lineId);

  @override
  Widget build(BuildContext context) {
    final known = isKnown(line.id);
    final (accent, container) = colorsFor(context, line.id);
    final name = known ? ActivityLineEntity.fromId(line.id).getName(context.l10n) : line.name;
    final picked = line.tags.where((tag) => selectedTagIds.contains(tag.id)).length;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final start = Duration(milliseconds: 110 * index);

    Widget header = Row(
      spacing: context.spacing.s12,
      children: [
        _LineBadge(
          iconPath: known ? ActivityLineEntity.fromId(line.id).iconPath : null,
          accent: accent,
          container: container,
          picked: picked,
          total: line.tags.length,
        ),
        Expanded(child: Text(name, style: context.typography.bold18.primary(context))),
        RollingText(
          value: picked,
          text: picked > 0 ? context.l10n.preferences_pickedCount(picked) : '',
          style: context.typography.medium13.withColor(accent),
          alignment: AlignmentDirectional.centerEnd,
        ),
      ],
    );
    if (motion) {
      header = header
          .animate(delay: start)
          .fadeIn(duration: 360.ms, curve: Curves.easeOut)
          .moveY(begin: 14, end: 0, duration: 480.ms, curve: Curves.easeOutCubic);
    }

    return Column(
      crossAxisAlignment: .start,
      spacing: context.spacing.s16,
      children: [
        header,
        Wrap(
          spacing: context.spacing.s8,
          runSpacing: context.spacing.s12,
          children: [
            for (final (i, tag) in line.tags.indexed)
              KeyedSubtree(
                key: ValueKey(tag.id),
                child: _enter(
                  motion: motion,
                  delay: start + Duration(milliseconds: 140 + math.min(i * 28, 420)),
                  child: Floating(
                    atmosphere: atmosphere,
                    seed: seedOffset + i,
                    child: PreferenceChip(
                      label: tag.name,
                      isSelected: selectedTagIds.contains(tag.id),
                      accent: accent,
                      onToggle: (origin) => onToggle(tag.id, accent, origin),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Pops a chip in: up from a little below, past full size, and settle.
  static Widget _enter({required bool motion, required Duration delay, required Widget child}) {
    if (!motion) return child;
    return child
        .animate(delay: delay)
        .fadeIn(duration: 260.ms, curve: Curves.easeOut)
        .scaleXY(begin: 0.55, end: 1, duration: 560.ms, curve: Curves.easeOutBack)
        .moveY(begin: 18, end: 0, duration: 560.ms, curve: Curves.easeOutCubic);
  }
}

/// The line's element tile, ringed by how much of the line is picked. It
/// fills with the accent once anything is picked, and shakes when the count
/// changes.
class _LineBadge extends StatefulWidget {
  const _LineBadge({
    required this.iconPath,
    required this.accent,
    required this.container,
    required this.picked,
    required this.total,
  });

  final String? iconPath;
  final Color accent;
  final Color container;
  final int picked;
  final int total;

  @override
  State<_LineBadge> createState() => _LineBadgeState();
}

class _LineBadgeState extends State<_LineBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void didUpdateWidget(_LineBadge oldWidget) {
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
    final radius = BorderRadius.circular(context.spacing.s12);

    return TweenAnimationBuilder<double>(
      tween: Tween(end: share),
      duration: motion ? const Duration(milliseconds: 700) : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, share, child) => CustomPaint(
        foregroundPainter: _RingPainter(
          share: share,
          color: widget.accent,
          radius: BorderRadius.circular(context.spacing.s12 + PreferenceLineSection.ringGap),
        ),
        child: child,
      ),
      child: Padding(
        padding: const EdgeInsets.all(PreferenceLineSection.ringGap),
        child: AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final t = _shake.value;
            return Transform.rotate(
              angle: math.sin(t * math.pi * 4) * (1 - t) * 0.2,
              child: Transform.scale(scale: 1 + math.sin(t * math.pi) * 0.1, child: child),
            );
          },
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.picked > 0 ? 1 : 0),
            duration: motion ? const Duration(milliseconds: 420) : Duration.zero,
            curve: Curves.easeOutCubic,
            builder: (context, active, _) => Container(
              width: PreferenceLineSection.tileSize,
              height: PreferenceLineSection.tileSize,
              padding: EdgeInsets.all(context.spacing.s12),
              decoration: ShapeDecoration(
                color: Color.lerp(widget.container.withValues(alpha: 0.75), widget.accent, active),
                shape: RoundedSuperellipseBorder(borderRadius: radius),
              ),
              child: widget.iconPath == null
                  ? null
                  : SvgPicture.asset(
                      widget.iconPath!,
                      colorFilter: Color.lerp(
                        widget.accent,
                        PreferenceChip.inkOn(context, widget.accent),
                        active,
                      )!.colorFilter,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A faint track round the tile and, over it, the picked share of the line.
class _RingPainter extends CustomPainter {
  const _RingPainter({required this.share, required this.color, required this.radius});

  final double share;
  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.2;
    final outline = RoundedSuperellipseBorder(
      borderRadius: radius,
    ).getOuterPath((Offset.zero & size).deflate(stroke / 2));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(outline, paint..color = color.withValues(alpha: 0.16));
    if (share <= 0) return;

    final progress = Path();
    for (final metric in outline.computeMetrics()) {
      progress.addPath(metric.extractPath(0, metric.length * share.clamp(0.0, 1.0)), Offset.zero);
    }
    canvas.drawPath(progress, paint..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.share != share || oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Placeholder for a [PreferenceLineSection] while the tags load.
class PreferenceLineSectionSkeleton extends StatelessWidget {
  const PreferenceLineSectionSkeleton({super.key, required this.chipWidths});

  final List<double> chipWidths;

  @override
  Widget build(BuildContext context) {
    final padding = PreferenceChip.padding(context).resolve(Directionality.of(context));

    return Column(
      crossAxisAlignment: .start,
      spacing: context.spacing.s16,
      children: [
        Row(
          spacing: context.spacing.s12,
          children: [
            Padding(
              padding: const EdgeInsets.all(PreferenceLineSection.ringGap),
              child: SkeletonBox(
                width: PreferenceLineSection.tileSize,
                height: PreferenceLineSection.tileSize,
                radius: context.spacing.s12,
              ),
            ),
            SkeletonText(style: context.typography.bold18, width: 80),
          ],
        ),
        Wrap(
          spacing: context.spacing.s8,
          runSpacing: context.spacing.s12,
          children: [
            for (final width in chipWidths)
              SkeletonChip(
                style: context.typography.medium14,
                labelWidth: PreferenceChip.iconSlot + width,
                padding: padding,
              ),
          ],
        ),
      ],
    );
  }
}
