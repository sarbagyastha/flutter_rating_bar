import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Drives the displayed rating, either jumping or animating to a target.
///
/// Rating items listen to [value] directly, so animation frames only repaint.
class RatingValueAnimator({
  required TickerProvider vsync,
  required double initialValue,
}) {
  /// Creates an animator starting at [initialValue].
  this {
    _controller.addListener(_tick);
  }

  /// The currently displayed rating.
  final ValueNotifier<double> value = ValueNotifier<double>(initialValue);

  final AnimationController _controller = AnimationController(vsync: vsync);
  double _from = initialValue;
  double _to = initialValue;
  Curve _curve = Curves.linear;

  /// The value the animator is heading to.
  double get target => _to;

  /// Animates to [target], or jumps there when [duration] is zero.
  void animateTo(
    double target, {
    Duration duration = Duration.zero,
    Curve curve = Curves.linear,
  }) {
    _to = target;
    if (duration <= Duration.zero || value.value == target) {
      jumpTo(target);
      return;
    }
    _from = value.value;
    _curve = curve;
    _controller
      ..duration = duration
      ..forward(from: 0);
  }

  /// Sets the value immediately, cancelling any running animation.
  void jumpTo(double target) {
    _to = target;
    _controller.stop();
    value.value = target;
  }

  void _tick() {
    value.value = lerpDouble(_from, _to, _curve.transform(_controller.value))!;
  }

  /// Releases the controller and the notifier.
  void dispose() {
    _controller.dispose();
    value.dispose();
  }
}
