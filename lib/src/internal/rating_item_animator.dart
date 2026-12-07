import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/rating_fill_mode.dart';

/// Drives the per-item springs of a rating bar in expressive mode.
///
/// Every item has a [fill] spring (effects: never overshoots) that follows
/// the item's share of the bar's rating. Morph bars add a morph spring
/// ([morphOf]; spatial: may overshoot), and press bounce adds a [scale]
/// spring (spatial).
///
/// Springs keep their velocity when retargeted, so interrupted motion (a
/// drag, a hover, a second tap) continues smoothly instead of restarting.
///
/// When several items change in one update, their springs start one after
/// another, [staggerDelay] apart, in the direction the rating moved.
class RatingItemAnimator {
  /// Creates the springs of [itemCount] items following [rating].
  new({
    required TickerProvider vsync,
    required ValueListenable<double> rating,
    required int itemCount,
    required this.spatial,
    required this.effects,
    this.staggerDelay = Duration.zero,
    bool morph = false,
    bool bounce = false,
    this._reduceMotion = false,
    this._fillMode = .cumulative,
  }) : _vsync = vsync,
       _rating = rating,
       _lastValue = rating.value {
    _ticker = vsync.createTicker(_tick);
    _resize(itemCount);
    this.morph = morph;
    this.bounce = bounce;
    _rating.addListener(_onRating);
  }

  /// Scale of a pressed item.
  static const pressedScale = 0.85;

  final TickerProvider _vsync;
  final ValueListenable<double> _rating;
  late final Ticker _ticker;

  final List<AnimationController> _fill = [];
  final List<AnimationController> _morph = [];
  final List<AnimationController> _scale = [];
  final List<double> _targets = [];

  /// Pending staggered starts: item index to the ticker time it starts at.
  final Map<int, Duration> _pending = {};
  Duration _now = Duration.zero;

  double _lastValue;
  int? _pressed;

  /// The spring for spatial properties (morph and scale).
  SpringDescription spatial;

  /// The spring for effects (fill).
  SpringDescription effects;

  /// Delay between the starts of items that change together.
  Duration staggerDelay;

  /// Whether motion is reduced: targets are applied instantly.
  bool get reduceMotion => _reduceMotion;
  bool _reduceMotion;
  set reduceMotion(bool value) {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    if (value) _settleAll();
  }

  /// Which items the rating fills.
  RatingFillMode get fillMode => _fillMode;
  RatingFillMode _fillMode;
  set fillMode(RatingFillMode value) {
    if (_fillMode == value) return;
    _fillMode = value;
    _retarget(_rating.value);
  }

  /// The number of items.
  int get itemCount => _fill.length;
  set itemCount(int value) {
    if (value == itemCount) return;
    _resize(value);
    final hadMorph = _morph.isNotEmpty;
    final hadBounce = _scale.isNotEmpty;
    _disposeAll(_morph);
    _disposeAll(_scale);
    morph = hadMorph;
    bounce = hadBounce;
  }

  /// Whether morph springs exist.
  bool get morph => _morph.isNotEmpty;
  set morph(bool value) {
    if (value == morph) return;
    if (!value) return _disposeAll(_morph);
    for (var i = 0; i < itemCount; i++) {
      _morph.add(_controller(_fill[i].value));
    }
  }

  /// Whether press bounce springs exist.
  bool get bounce => _scale.isNotEmpty;
  set bounce(bool value) {
    if (value == bounce) return;
    _pressed = null;
    if (!value) return _disposeAll(_scale);
    for (var i = 0; i < itemCount; i++) {
      _scale.add(_controller(1));
    }
  }

  /// The animated fill of item [index], within `[0, 1]`.
  ValueListenable<double> fill(int index) => _fill[index];

  /// The animated morph progress of item [index], or null without morphing.
  ValueListenable<double>? morphOf(int index) =>
      index < _morph.length ? _morph[index] : null;

  /// The animated scale of item [index], or null without press bounce.
  ValueListenable<double>? scale(int index) =>
      index < _scale.length ? _scale[index] : null;

  /// The item currently pressed, if any.
  int? get pressed => _pressed;

  /// Squashes item [index], releasing any other pressed item.
  void press(int index) {
    if (!bounce || index < 0 || index >= itemCount || _pressed == index) {
      return;
    }
    release();
    _pressed = index;
    _spring(_scale[index], pressedScale, spatial);
  }

  /// Springs the pressed item back to full size.
  void release() {
    final pressed = _pressed;
    if (pressed == null) return;
    _pressed = null;
    if (pressed < _scale.length) _spring(_scale[pressed], 1, spatial);
  }

  /// Jumps every spring to its target.
  void _settleAll() {
    _pending.clear();
    if (_ticker.isActive) _ticker.stop();
    for (var i = 0; i < itemCount; i++) {
      _set(_fill[i], _targets[i]);
      if (morph) _set(_morph[i], _targets[i]);
      if (bounce) _set(_scale[i], 1);
    }
    _pressed = null;
  }

  AnimationController _controller(double value) =>
      AnimationController.unbounded(vsync: _vsync, value: value);

  void _resize(int count) {
    final value = _rating.value;
    while (_fill.length > count) {
      _fill.removeLast().dispose();
      _targets.removeLast();
    }
    for (var i = _fill.length; i < count; i++) {
      final target = _fillOf(value, i);
      _targets.add(target);
      _fill.add(_controller(target));
    }
    _pending.removeWhere((index, _) => index >= count);
  }

  double _fillOf(double value, int index) =>
      itemFill(value, index, mode: _fillMode);

  void _onRating() {
    final value = _rating.value;
    final rising = value >= _lastValue;
    _lastValue = value;
    _retarget(value, rising: rising);
  }

  /// Springs every item whose fill for [value] differs from its target.
  void _retarget(double value, {bool rising = true}) {
    final changed = <int>[
      for (var i = 0; i < itemCount; i++)
        if (_fillOf(value, i) != _targets[i]) i,
    ];
    if (changed.isEmpty) return;
    final ordered = rising ? changed : changed.reversed.toList();

    for (var rank = 0; rank < ordered.length; rank++) {
      final index = ordered[rank];
      _targets[index] = _fillOf(value, index);
      final delay = staggerDelay * rank;
      if (_reduceMotion) {
        _pending.remove(index);
        _set(_fill[index], _targets[index]);
        if (morph) _set(_morph[index], _targets[index]);
      } else if (delay <= Duration.zero) {
        _pending.remove(index);
        _start(index);
      } else {
        if (!_ticker.isActive) {
          _now = Duration.zero;
          _ticker.start();
        }
        _pending[index] = _now + delay;
      }
    }
  }

  void _tick(Duration elapsed) {
    _now = elapsed;
    final due = [
      for (final entry in _pending.entries)
        if (entry.value <= elapsed) entry.key,
    ];
    for (final index in due) {
      _pending.remove(index);
      _start(index);
    }
    if (_pending.isEmpty) _ticker.stop();
  }

  void _start(int index) {
    final target = _targets[index];
    _spring(_fill[index], target, effects);
    if (morph) _spring(_morph[index], target, spatial);
  }

  void _spring(
    AnimationController controller,
    double target,
    SpringDescription spring,
  ) {
    if (_reduceMotion) return _set(controller, target);
    if (!controller.isAnimating && controller.value == target) return;
    final velocity = controller.isAnimating ? controller.velocity : 0.0;
    controller.animateWith(
      SpringSimulation(
        spring,
        controller.value,
        target,
        velocity,
        snapToEnd: true,
      ),
    );
  }

  static void _set(AnimationController controller, double value) {
    controller
      ..stop()
      ..value = value;
  }

  static void _disposeAll(List<AnimationController> controllers) {
    for (final controller in controllers) {
      controller.dispose();
    }
    controllers.clear();
  }

  /// Releases the springs and stops listening to the rating.
  void dispose() {
    _rating.removeListener(_onRating);
    _ticker.dispose();
    _disposeAll(_fill);
    _disposeAll(_morph);
    _disposeAll(_scale);
  }
}
