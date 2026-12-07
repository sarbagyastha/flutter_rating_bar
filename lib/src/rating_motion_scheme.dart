import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart' show Springs;

/// The Material 3 Expressive motion scheme of a rating bar.
///
/// Setting a motion scheme turns on expressive mode:
///
/// * every item fill, morph, press bounce and glow is driven by springs from
///   [Springs] instead of a duration and a curve;
/// * items start one after another when several change at once (see
///   `staggerDelay`);
/// * the pressed item bounces (see `pressBounce`);
/// * colors left unset come from the ambient `ColorScheme`.
///
/// Rating items are small elements, so the fast springs are used.
///
/// See also:
///
/// * [M3 guidelines: Motion physics system](https://m3.material.io/styles/motion/overview/how-it-works)
enum RatingMotionScheme {
  /// Eases into place with minimal bounce, for utilitarian products.
  standard,

  /// Overshoots and bounces into place, for hero moments and key
  /// interactions.
  expressive;

  /// The spring for spatial properties (shape morph, press scale), which may
  /// overshoot.
  SpringDescription get spatial => switch (this) {
    standard => Springs.standardFastSpatial,
    expressive => Springs.expressiveFastSpatial,
  };

  /// The spring for effects (fill, color, glow), which never overshoots.
  SpringDescription get effects => switch (this) {
    standard => Springs.standardFastEffects,
    expressive => Springs.expressiveFastEffects,
  };
}
