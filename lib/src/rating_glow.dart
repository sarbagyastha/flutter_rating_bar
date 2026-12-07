import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The interactions that make rating items glow.
enum RatingGlowTrigger {
  /// While the rating is dragged.
  drag,

  /// While a pointer is pressed on the bar.
  press,

  /// While a mouse pointer hovers the bar (pointer devices only).
  hover,

  /// While the bar has keyboard focus.
  focus,
}

/// Describes the glow painted behind rated items while the user interacts.
///
/// The glow follows the outline of each item (its shape, icon glyph or widget
/// silhouette), lights only the rated part of the bar, and fades in and out.
///
/// Use [RatingGlow.none] to disable the glow.
@immutable
class const RatingGlow({
  /// The glow color.
  ///
  /// Defaults to the color picked by `ratedColorBuilder`, then the rated item
  /// color.
  final Color? color,

  /// How far the glow extends beyond the item, in logical pixels.
  final double radius = 2,

  /// The blur radius of the glow.
  final double blurRadius = 10,

  /// Opacity of the glow behind a fully rated item.
  final double opacity = 0.2,

  /// The interactions that show the glow. Defaults to dragging and pressing.
  final Set<RatingGlowTrigger> showOn = const {
    RatingGlowTrigger.drag,
    RatingGlowTrigger.press,
  },

  /// Whether the glow is painted at all.
  final bool enabled = true,
}) {
  /// Creates a glow description.
  this
    : assert(radius >= 0, 'radius must not be negative.'),
      assert(blurRadius >= 0, 'blurRadius must not be negative.'),
      assert(opacity >= 0 && opacity <= 1, 'opacity must be within [0, 1].');

  /// A glow configuration that paints nothing.
  static const none = RatingGlow(enabled: false);

  /// Whether the glow is shown for [trigger].
  bool shownOn(RatingGlowTrigger trigger) =>
      enabled && showOn.contains(trigger);

  /// Returns a copy with the given fields replaced.
  RatingGlow copyWith({
    Color? color,
    double? radius,
    double? blurRadius,
    double? opacity,
    Set<RatingGlowTrigger>? showOn,
    bool? enabled,
  }) => RatingGlow(
    color: color ?? this.color,
    radius: radius ?? this.radius,
    blurRadius: blurRadius ?? this.blurRadius,
    opacity: opacity ?? this.opacity,
    showOn: showOn ?? this.showOn,
    enabled: enabled ?? this.enabled,
  );

  @override
  bool operator ==(Object other) =>
      other is RatingGlow &&
      other.color == color &&
      other.radius == radius &&
      other.blurRadius == blurRadius &&
      other.opacity == opacity &&
      setEquals(other.showOn, showOn) &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(
    color,
    radius,
    blurRadius,
    opacity,
    Object.hashAllUnordered(showOn),
    enabled,
  );

  @override
  String toString() => enabled
      ? 'RatingGlow(color: $color, radius: $radius, blurRadius: $blurRadius, '
            'opacity: $opacity, showOn: ${showOn.map((t) => t.name).toList()})'
      : 'RatingGlow.none';
}
