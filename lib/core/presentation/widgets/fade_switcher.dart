import 'package:flutter/material.dart';

/// Fades through to new content whenever [value] changes, such as the pane
/// under an `EzSlidingSelector` when a different segment is picked.
///
/// Pass what decides the content (the selected tab, period, type...) as
/// [value]. While [value] stays the same, [child] updates in place without a
/// fade. When it changes, the old content fades out first, then the new one
/// fades in. The two never show at the same time. A plain cross-fade would
/// overlap them, and similar layouts (lists of cards in the same spots) would
/// mask each other, so one direction would read as a pop. Each value gets its
/// own subtree, so state such as an `AsyncHandler`'s skeleton fade-in belongs
/// to its own pane.
///
/// Both panes are laid out from the top while they switch, so nothing jumps.
/// Constraints pass straight through: content that fills its space, such as a
/// list under an `Expanded`, still fills it. When the platform asks for
/// reduced motion, the switch is instant.
class FadeSwitcher extends StatelessWidget {
  const FadeSwitcher({
    super.key,
    required this.value,
    required this.child,
    this.duration = defaultDuration,
  });

  /// What [child] shows. A change to it starts the fade.
  final Object? value;

  final Widget child;

  final Duration duration;

  static const Duration defaultDuration = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration,
    // The fade-through applies its own easing per phase.
    switchInCurve: Curves.linear,
    switchOutCurve: Curves.linear,
    transitionBuilder: (child, animation) =>
        FadeTransition(opacity: _FadeThroughOpacity(animation), child: child),
    layoutBuilder: (current, previous) => Stack(
      alignment: AlignmentDirectional.topStart,
      fit: StackFit.passthrough,
      children: [...previous, ?current],
    ),
    child: KeyedSubtree(key: ValueKey(value), child: child),
  );
}

/// Opacity of one pane in a fade-through.
///
/// [AnimatedSwitcher] runs the incoming pane's animation forward from 0 and
/// the outgoing pane's in reverse from 1, over the same duration. The
/// outgoing pane is gone after the first [_split] of it, and the incoming
/// pane fades in over the rest.
class _FadeThroughOpacity extends Animation<double> with AnimationWithParentMixin<double> {
  _FadeThroughOpacity(this.parent);

  static const double _split = 0.35;

  static const Curve _fadeOut = Interval(1 - _split, 1, curve: Curves.easeIn);
  static const Curve _fadeIn = Interval(_split, 1, curve: Curves.easeOut);

  @override
  final Animation<double> parent;

  @override
  double get value => switch (parent.status) {
    // Leaving: the value runs 1 → 0, so its first stretch is the top of the
    // range.
    AnimationStatus.reverse || AnimationStatus.dismissed => _fadeOut.transform(parent.value),
    AnimationStatus.forward || AnimationStatus.completed => _fadeIn.transform(parent.value),
  };
}
