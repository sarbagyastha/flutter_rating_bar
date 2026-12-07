import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Describes the glow painted behind rating items while the user drags.
///
/// Use [RatingGlow.none] to disable the glow.
@immutable
class const RatingGlow({
  /// The glow color.
  ///
  /// Defaults to the rated item color, or the ambient icon color.
  final Color? color,

  /// How far the glow extends beyond the item, in logical pixels.
  final double radius = 2,

  /// The blur radius of the glow.
  final double blurRadius = 10,

  /// Whether the glow is painted at all.
  final bool enabled = true,
}) {
  /// Creates a glow description.
  this;

  /// A glow configuration that paints nothing.
  static const none = RatingGlow(enabled: false);

  /// Returns a copy with the given fields replaced.
  RatingGlow copyWith({
    Color? color,
    double? radius,
    double? blurRadius,
    bool? enabled,
  }) => RatingGlow(
    color: color ?? this.color,
    radius: radius ?? this.radius,
    blurRadius: blurRadius ?? this.blurRadius,
    enabled: enabled ?? this.enabled,
  );

  @override
  bool operator ==(Object other) =>
      other is RatingGlow &&
      other.color == color &&
      other.radius == radius &&
      other.blurRadius == blurRadius &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(color, radius, blurRadius, enabled);

  @override
  String toString() => enabled
      ? 'RatingGlow(color: $color, radius: $radius, blurRadius: $blurRadius)'
      : 'RatingGlow.none';
}
