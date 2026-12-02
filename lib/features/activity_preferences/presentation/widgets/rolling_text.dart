import 'package:flutter/material.dart';

/// Text for a count that rolls to its new value: the new text comes up from
/// below when [value] grows and drops in from above when it shrinks.
class RollingText extends StatefulWidget {
  const RollingText({
    super.key,
    required this.value,
    required this.text,
    required this.style,
    this.alignment = AlignmentDirectional.centerStart,
  });

  /// The count shown. Changing it rolls the text.
  final int value;
  final String text;
  final TextStyle style;
  final AlignmentGeometry alignment;

  @override
  State<RollingText> createState() => _RollingTextState();
}

class _RollingTextState extends State<RollingText> {
  /// 1 rolls up (growing), -1 rolls down.
  double _direction = 1;

  @override
  void didUpdateWidget(RollingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _direction = widget.value > oldWidget.value ? 1 : -1;
  }

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420);

    // Clipped to the line, like an odometer: the old value leaves and the new
    // one arrives through the edges instead of drifting over its neighbours.
    return ClipRect(
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: widget.alignment,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(widget.value);
          // Incoming text slides in from `from`; outgoing text runs the same
          // animation backwards, so it leaves toward its own `from`.
          final from = Offset(0, (incoming ? 0.8 : -0.8) * _direction);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(begin: from, end: Offset.zero).animate(animation),
              child: child,
            ),
          );
        },
        child: Text(widget.text, key: ValueKey(widget.value), style: widget.style),
      ),
    );
  }
}
