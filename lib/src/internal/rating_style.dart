// Internal helper; documented on the class.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/rating_bar_theme.dart';
import 'package:flutter_rating_bar/src/rating_motion_scheme.dart';
import 'package:material_ui/material_ui.dart' show ColorScheme, Colors, Theme;

/// Colors and motion defaults resolved from the ambient themes.
///
/// Expressive mode (a non-null [motionScheme]) takes its default colors from
/// the Material [ColorScheme]; otherwise the 4.x defaults (amber, the
/// [IconTheme] color) apply.
@immutable
class const RatingStyle({
  required final ColorScheme colorScheme,
  required final Color iconColor,
  final RatingMotionScheme? motionScheme,
}) {
  /// Resolves the style for [context]; a widget-level [motionScheme] wins
  /// over the [theme]'s.
  factory of(
    BuildContext context,
    RatingBarThemeData theme, {
    RatingMotionScheme? motionScheme,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return RatingStyle(
      motionScheme: motionScheme ?? theme.motionScheme,
      colorScheme: colorScheme,
      iconColor: IconTheme.of(context).color ?? colorScheme.onSurface,
    );
  }

  /// Whether expressive mode is on.
  bool get expressive => motionScheme != null;

  /// The default rated color.
  Color get ratedColor => expressive ? colorScheme.primary : Colors.amber;

  /// The default unrated color.
  Color get unratedColor => expressive
      ? colorScheme.surfaceContainerHighest
      : iconColor.withValues(alpha: 0.38);

  /// The default focus ring color.
  Color get focusColor => expressive ? colorScheme.secondary : iconColor;
}
