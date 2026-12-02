import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// One clock for all the ambient motion on the Preferences screen (the mesh
/// background's drift and the chips' float), plus the ripples that picks send
/// through the background.
///
/// It ticks only while [animate] is on; the screen turns it off under reduced
/// motion. It runs on the screen's own ticker, so it also pauses while another
/// route covers the screen.
class PreferencesAtmosphere extends ChangeNotifier {
  PreferencesAtmosphere({required TickerProvider vsync}) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  /// Seconds of ambient motion so far.
  double get time => _time;
  double _time = 0;

  /// Seconds since the previous tick, capped so that resuming after a pause
  /// doesn't jump.
  double get delta => _delta;
  double _delta = 0;

  bool get animate => _animate;
  bool _animate = false;
  set animate(bool value) {
    if (value == _animate) return;
    _animate = value;
    if (value) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    } else {
      _ticker.stop();
      _ripples.clear();
      _delta = 0;
      notifyListeners();
    }
  }

  static const int maxRipples = 3;

  final List<AtmosphereRipple> _ripples = [];

  /// The ripples in flight, oldest first. At most [maxRipples]: a new one
  /// replaces the oldest.
  List<AtmosphereRipple> get ripples => UnmodifiableListView(_ripples);

  /// Sends a ripple of [color] through the background from [globalOrigin],
  /// starting after [delay].
  void ripple(
    Offset globalOrigin,
    Color color, {
    RippleKind kind = RippleKind.pick,
    Duration delay = Duration.zero,
  }) {
    if (!_animate) return;
    if (_ripples.length == maxRipples) _ripples.removeAt(0);
    _ripples.add(AtmosphereRipple._(globalOrigin, color, kind, delay));
  }

  void _tick(Duration elapsed) {
    final seconds = (elapsed - _lastElapsed).inMicroseconds / Duration.microsecondsPerSecond;
    _lastElapsed = elapsed;
    _delta = math.min(seconds, 0.1);
    _time += _delta;
    for (final ripple in _ripples) {
      ripple._age += _delta;
    }
    _ripples.removeWhere((ripple) => ripple.isDone);
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

enum RippleKind {
  /// A tag was picked: a ring swells out across the screen from it, with a
  /// glow where it started.
  pick(Duration(milliseconds: 1700)),

  /// A tag was unpicked: a faint ring closes in on it.
  unpick(Duration(milliseconds: 700)),

  /// The picks were saved: a slow ring that reaches the whole screen.
  save(Duration(milliseconds: 2600))
  ;

  const RippleKind(this.duration);

  final Duration duration;
}

class AtmosphereRipple {
  AtmosphereRipple._(this.origin, this.color, this.kind, Duration delay)
    : _age = -delay.inMicroseconds / Duration.microsecondsPerSecond;

  /// Where it starts, in global coordinates.
  final Offset origin;
  final Color color;
  final RippleKind kind;

  /// Seconds since it started; negative while it waits out its delay.
  double _age;

  bool get hasStarted => _age >= 0;

  /// 0 when it starts, 1 when it's spent.
  double get progress =>
      (_age / (kind.duration.inMicroseconds / Duration.microsecondsPerSecond)).clamp(0.0, 1.0);

  bool get isDone => progress >= 1;
}
