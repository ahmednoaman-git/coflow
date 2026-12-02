import 'dart:math' as math;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../domain/entities/entities.dart';
import '../layout/layout.dart';
import '../widgets/widgets.dart';
import 'compass_hub.dart';
import 'compass_line_badge.dart';
import 'preference_chip.dart';

/// The Preferences compass, as in the design: the Coflow hub in the middle,
/// each activity line's badge around it, and each line's tags in its own
/// triangle of the screen (Sky above, Sea below, Earth and Energy at the
/// sides), stacked as a pyramid pointing at the hub. See [CompassLayout].
///
/// The canvas is at least the area between [insets] (the top bar and the save
/// dock). When the tags need more, it grows and pans, starting centred on the
/// hub, and a button brings the hub back.
class PreferencesCompass extends StatefulWidget {
  const PreferencesCompass({
    super.key,
    required this.lines,
    required this.selectedTagIds,
    required this.onToggle,
    required this.atmosphere,
    required this.insets,
    this.meshShift,
    this.barFrost,
  });

  /// The lines to show. Lines without tags are left out.
  final List<PreferenceActivityLineEntity> lines;
  final Set<int> selectedTagIds;

  /// A tag was tapped: its id, its line's accent, and the global point it was
  /// tapped at.
  final void Function(int tagId, Color accent, Offset origin) onToggle;
  final PreferencesAtmosphere atmosphere;

  /// What covers the top and bottom of the screen at rest.
  final EdgeInsets insets;

  /// Set to how far the hub has been panned from the middle, scaled for
  /// parallax, so the background can follow.
  final ValueNotifier<Offset>? meshShift;

  /// Set from 0 to 1 by how far the tags have been panned under the top bar.
  final ValueNotifier<double>? barFrost;

  @override
  State<PreferencesCompass> createState() => _PreferencesCompassState();
}

/// The gaps the compass is laid out with.
({double margin, double spacing, double runSpacing, double coreGap}) _gaps(BuildContext context) =>
    (
      margin: context.spacing.s12,
      spacing: context.spacing.s8,
      runSpacing: context.spacing.s12,
      coreGap: context.spacing.s8,
    );

class _PreferencesCompassState extends State<PreferencesCompass> {
  _LayoutInputs? _inputs;
  CompassLayout? _layout;

  /// Solving is the expensive part, and a pick changes none of its inputs, so
  /// it only reruns when the screen, the text or the tags change.
  CompassLayout _solve(BuildContext context, _LayoutInputs inputs) {
    if (inputs == _inputs && _layout != null) return _layout!;
    final gaps = _gaps(context);
    _inputs = inputs;
    return _layout = CompassLayout.solve(
      content: inputs.content,
      chips: inputs.chips,
      hubDiameter: CompassHub.diameter,
      badgeExtent: inputs.badgeExtent,
      coreGap: gaps.coreGap,
      margin: gaps.margin,
      spacing: gaps.spacing,
      runSpacing: gaps.runSpacing,
      textDirection: inputs.textDirection,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        final content = Size(
          viewport.width,
          math.max(0, viewport.height - widget.insets.vertical),
        );
        if (content.isEmpty) return const SizedBox.shrink();

        final sides = CompassLayout.sidesFor([
          for (final line in widget.lines)
            if (line.tags.isNotEmpty) line.id,
        ]);
        final placed = [
          for (final line in widget.lines)
            if (sides[line.id] case final side?) (side: side, line: line),
        ];
        // A label longer than the screen is wide is cut short, so one tag
        // can't stretch the whole canvas.
        final widest = content.width - _gaps(context).margin * 2;
        final chips = {
          for (final (:side, :line) in placed)
            side: [
              for (final tag in line.tags)
                PreferenceChip.measure(context, tag.name, maxWidth: widest),
            ],
        };
        final layout = _solve(
          context,
          _LayoutInputs(
            content: content,
            textDirection: Directionality.of(context),
            badgeExtent: CompassLineBadge.extentFor(context, [
              for (final entry in placed) PreferenceLinePalette.nameOf(context, entry.line),
            ]),
            chips: chips,
          ),
        );

        return _CompassViewport(
          layout: layout,
          viewport: viewport,
          insets: widget.insets,
          meshShift: widget.meshShift,
          barFrost: widget.barFrost,
          child: _canvas(context, layout, placed, chips),
        );
      },
    );
  }

  Widget _canvas(
    BuildContext context,
    CompassLayout layout,
    List<({CompassSide side, PreferenceActivityLineEntity line})> placed,
    Map<CompassSide, List<Size>> chips,
  ) {
    final motion = !MediaQuery.disableAnimationsOf(context);
    final selected = widget.selectedTagIds;
    final total = placed.fold(
      0,
      (sum, entry) => sum + entry.line.tags.where((tag) => selected.contains(tag.id)).length,
    );

    final slots = <Object, Rect>{_hubSlot: layout.hub};
    final children = <Widget>[
      LayoutId(
        id: _hubSlot,
        child: _enter(
          motion: motion,
          delay: Duration.zero,
          child: CompassHub(atmosphere: widget.atmosphere, picked: total),
        ),
      ),
    ];

    var seed = 0;
    for (final (index, (:side, :line)) in placed.indexed) {
      final (accent, container) = PreferenceLinePalette.colorsFor(context, line.id);
      final pyramid = layout.lines[side];
      assert(pyramid != null && pyramid.fits, 'The compass grows until every line fits.');
      if (pyramid == null || !pyramid.fits) continue;

      final badgeSlot = (#badge, side);
      slots[badgeSlot] = layout.badges[side]!;
      children.add(
        LayoutId(
          id: badgeSlot,
          child: _enter(
            motion: motion,
            delay: Duration(milliseconds: 120 + 70 * index),
            child: CompassLineBadge(
              name: PreferenceLinePalette.nameOf(context, line),
              iconPath: PreferenceLinePalette.iconFor(line.id),
              accent: accent,
              container: container,
              picked: line.tags.where((tag) => selected.contains(tag.id)).length,
              total: line.tags.length,
            ),
          ),
        ),
      );

      for (final (i, tag) in line.tags.indexed) {
        final rect = pyramid.rects[i];
        final slot = (#chip, tag.id);
        // The layout's position with the measured size, so float rounding
        // can never leave a chip a hair narrower than its label.
        slots[slot] = rect.topLeft & chips[side]![i];
        // The chips ripple outward from the hub as they come in.
        final reach = (rect.center - layout.center).distance - layout.cut;
        children.add(
          LayoutId(
            id: slot,
            child: _enter(
              motion: motion,
              delay: Duration(milliseconds: 260 + (reach * 1.1).clamp(0, 720).round()),
              child: Floating(
                atmosphere: widget.atmosphere,
                seed: seed++,
                child: PreferenceChip(
                  label: tag.name,
                  isSelected: selected.contains(tag.id),
                  accent: accent,
                  onToggle: (origin) => widget.onToggle(tag.id, accent, origin),
                ),
              ),
            ),
          ),
        );
      }
    }

    return Stack(
      children: [
        Positioned.fill(child: GlassSeams(start: layout.cut + _gaps(context).margin)),
        Positioned.fill(
          child: CustomMultiChildLayout(delegate: _CanvasDelegate(slots), children: children),
        ),
      ],
    );
  }

  /// Pops a piece in: up from a little smaller, past full size, and settle.
  static Widget _enter({required bool motion, required Duration delay, required Widget child}) {
    if (!motion) return child;
    return child
        .animate(delay: delay)
        .fadeIn(duration: 260.ms, curve: Curves.easeOut)
        .scaleXY(begin: 0.55, end: 1, duration: 560.ms, curve: Curves.easeOutBack);
  }
}

const Object _hubSlot = #hub;

/// What the compass layout depends on. Equal inputs give an equal layout.
@immutable
class _LayoutInputs {
  const _LayoutInputs({
    required this.content,
    required this.textDirection,
    required this.badgeExtent,
    required this.chips,
  });

  final Size content;
  final TextDirection textDirection;
  final double badgeExtent;
  final Map<CompassSide, List<Size>> chips;

  @override
  bool operator ==(Object other) =>
      other is _LayoutInputs &&
      other.content == content &&
      other.textDirection == textDirection &&
      other.badgeExtent == badgeExtent &&
      other.chips.length == chips.length &&
      chips.entries.every((entry) => listEquals(other.chips[entry.key], entry.value));

  @override
  int get hashCode => Object.hash(
    content,
    textDirection,
    badgeExtent,
    Object.hashAll([
      for (final side in CompassSide.values) Object.hashAll(chips[side] ?? const []),
    ]),
  );
}

/// Puts each child in its slot from the compass layout, at exactly the slot's
/// size.
class _CanvasDelegate extends MultiChildLayoutDelegate {
  _CanvasDelegate(this.slots);

  final Map<Object, Rect> slots;

  @override
  void performLayout(Size size) {
    for (final MapEntry(key: id, value: rect) in slots.entries) {
      if (!hasChild(id)) continue;
      layoutChild(id, BoxConstraints.tight(rect.size));
      positionChild(id, rect.topLeft);
    }
  }

  @override
  bool shouldRelayout(_CanvasDelegate oldDelegate) => !mapEquals(oldDelegate.slots, slots);
}

/// Shows a compass canvas. When the canvas is larger than the screen it pans
/// (starting centred on the hub) and a button brings the hub back.
class _CompassViewport extends StatefulWidget {
  const _CompassViewport({
    required this.layout,
    required this.viewport,
    required this.insets,
    required this.child,
    this.interactive = true,
    this.meshShift,
    this.barFrost,
  });

  final CompassLayout layout;
  final Size viewport;
  final EdgeInsets insets;
  final Widget child;
  final bool interactive;
  final ValueNotifier<Offset>? meshShift;
  final ValueNotifier<double>? barFrost;

  @override
  State<_CompassViewport> createState() => _CompassViewportState();
}

class _CompassViewportState extends State<_CompassViewport> with SingleTickerProviderStateMixin {
  final TransformationController _transform = TransformationController();
  late final AnimationController _return = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  )..addListener(_followReturn);
  Animation<Matrix4>? _returning;

  /// Where the canvas rests: centred on the hub.
  Offset _rest = Offset.zero;
  (Size, Size)? _restFor;

  /// How much of a pan the background follows.
  static const double _parallax = 0.55;

  /// How far the hub may drift before the button offers to bring it back.
  static const double _offCentre = 24;

  /// How close the topmost piece may come to the top bar before it frosts.
  static const double _frostLead = 12;

  /// The top of the highest piece on the canvas.
  double get _contentTop => [
    widget.layout.hub.top,
    for (final badge in widget.layout.badges.values) badge.top,
    for (final line in widget.layout.lines.values)
      for (final rect in line.rects) rect.top,
  ].reduce(math.min);

  @override
  void initState() {
    super.initState();
    _transform.addListener(_publish);
  }

  @override
  void dispose() {
    _transform
      ..removeListener(_publish)
      ..dispose();
    _return.dispose();
    super.dispose();
  }

  Offset get _translation {
    final translation = _transform.value.getTranslation();
    return Offset(translation.x, translation.y);
  }

  void _followReturn() {
    if (_returning case final returning?) _transform.value = returning.value;
  }

  /// Tells the background and the top bar where the canvas is. During a
  /// frame (when the canvas is reset to rest) that waits for the frame to end,
  /// since they're built elsewhere.
  void _publish() {
    void apply() {
      if (!mounted) return;
      widget.meshShift?.value = (_translation - _rest) * _parallax;
      // How far the topmost piece has gone under the bar, frosting over the
      // last stretch before it gets there.
      final under = -(_translation.dy + _contentTop) + _frostLead;
      widget.barFrost?.value = (under / 48).clamp(0.0, 1.0);
    }

    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  void _recenter() {
    final rest = Matrix4.translationValues(_rest.dx, _rest.dy, 0);
    if (MediaQuery.disableAnimationsOf(context)) {
      _transform.value = rest;
      return;
    }
    _returning = Matrix4Tween(
      begin: _transform.value.clone(),
      end: rest,
    ).animate(CurvedAnimation(parent: _return, curve: Curves.easeOutCubic));
    _return.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    final viewport = widget.viewport;
    final canPan = widget.interactive && layout.grew;

    // A new canvas or screen size starts again from the middle.
    if (_restFor != (layout.canvas, viewport)) {
      _restFor = (layout.canvas, viewport);
      _rest = Offset(
        -(layout.canvas.width - viewport.width) / 2,
        -(layout.canvas.height - layout.visible.height) / 2,
      );
      _return.stop();
      _transform.value = Matrix4.translationValues(_rest.dx, _rest.dy, 0);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          panEnabled: canPan,
          scaleEnabled: false,
          boundaryMargin: EdgeInsets.zero,
          clipBehavior: Clip.none,
          onInteractionStart: (_) => _return.stop(),
          child: Padding(
            padding: EdgeInsets.only(top: widget.insets.top, bottom: widget.insets.bottom),
            child: SizedBox.fromSize(size: layout.canvas, child: widget.child),
          ),
        ),
        if (canPan)
          PositionedDirectional(
            end: context.spacing.s16,
            bottom: widget.insets.bottom + context.spacing.s12,
            child: ListenableBuilder(
              listenable: _transform,
              builder: (context, _) => _RecenterButton(
                visible: (_translation - _rest).distance > _offCentre,
                onPressed: _recenter,
              ),
            ),
          ),
      ],
    );
  }
}

/// Brings the hub back to the middle; shown once it has been panned away.
class _RecenterButton extends StatelessWidget {
  const _RecenterButton({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final motion = !MediaQuery.disableAnimationsOf(context);
    final duration = motion ? const Duration(milliseconds: 280) : Duration.zero;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: duration,
        child: AnimatedScale(
          scale: visible ? 1 : 0.6,
          duration: duration,
          curve: visible ? Curves.easeOutBack : Curves.easeInCubic,
          child: Tooltip(
            message: context.l10n.preferences_recenter,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: CircleBorder(side: BorderSide(color: PreferencesGlass.rim(context))),
                shadows: context.shadows.md,
              ),
              child: CircularButton(
                icon: SolarIconsOutline.gps,
                onPressed: onPressed,
                backgroundColor: PreferencesGlass.fill(context, strength: 1.3),
                iconColor: context.colors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Placeholder for [PreferencesCompass] while the tags load: the same layout
/// over typical tags, with the real hub in the middle.
class PreferencesCompassSkeleton extends StatelessWidget {
  const PreferencesCompassSkeleton({super.key, required this.atmosphere, required this.insets});

  final PreferencesAtmosphere atmosphere;
  final EdgeInsets insets;

  /// Label widths standing in for each line's tags.
  static const Map<CompassSide, List<double>> _labels = {
    CompassSide.top: [64, 88, 76, 96, 72],
    CompassSide.bottom: [80, 64, 96, 72, 88, 60],
    CompassSide.start: [72, 90],
    CompassSide.end: [56, 84, 110, 76, 64, 92],
  };

  @override
  Widget build(BuildContext context) {
    final gaps = _gaps(context);
    final padding = PreferenceChip.padding(context).resolve(Directionality.of(context));
    final style = PreferenceChip.labelStyle(context);
    final chipHeight = SkeletonText.lineHeightOf(context, style) + padding.vertical;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        final content = Size(viewport.width, math.max(0, viewport.height - insets.vertical));
        if (content.isEmpty) return const SizedBox.shrink();

        final badge = CompassLineBadge.extentFor(context, [
          for (final line in ActivityLineEntity.all) line.getName(context.l10n),
        ]);
        final layout = CompassLayout.solve(
          content: content,
          chips: {
            for (final MapEntry(key: side, value: widths) in _labels.entries)
              side: [
                for (final width in widths)
                  Size(PreferenceChip.iconSlot + width + padding.horizontal, chipHeight),
              ],
          },
          hubDiameter: CompassHub.diameter,
          badgeExtent: badge,
          coreGap: gaps.coreGap,
          margin: gaps.margin,
          spacing: gaps.spacing,
          runSpacing: gaps.runSpacing,
          textDirection: Directionality.of(context),
        );

        final slots = <Object, Rect>{_hubSlot: layout.hub};
        final children = <Widget>[
          LayoutId(
            id: _hubSlot,
            child: CompassHub(atmosphere: atmosphere),
          ),
        ];
        for (final MapEntry(key: side, value: pyramid) in layout.lines.entries) {
          final badgeSlot = (#badge, side);
          slots[badgeSlot] = layout.badges[side]!;
          children.add(
            LayoutId(
              id: badgeSlot,
              child: Padding(
                padding: const EdgeInsets.all(CompassLineBadge.ringGap),
                child: SkeletonBox(
                  width: badge - CompassLineBadge.ringGap * 2,
                  height: badge - CompassLineBadge.ringGap * 2,
                  radius: context.spacing.s16,
                ),
              ),
            ),
          );
          for (final (i, rect) in pyramid.rects.indexed) {
            final slot = (#chip, side, i);
            slots[slot] = rect;
            children.add(
              LayoutId(
                id: slot,
                child: SkeletonChip(
                  style: style,
                  labelWidth: PreferenceChip.iconSlot + _labels[side]![i],
                  padding: padding,
                ),
              ),
            );
          }
        }

        return _CompassViewport(
          layout: layout,
          viewport: viewport,
          insets: insets,
          interactive: false,
          child: Skeleton(
            child: CustomMultiChildLayout(delegate: _CanvasDelegate(slots), children: children),
          ),
        );
      },
    );
  }
}
