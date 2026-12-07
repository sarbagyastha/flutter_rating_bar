import 'package:flutter/painting.dart';

/// How the unrated portion of a rating item is drawn.
enum RatingUnratedStyle {
  /// Paints the item's silhouette in the unrated color.
  ///
  /// Best for single-color items such as icons. This is the default.
  mask,

  /// Desaturates the item, keeping its shape and shading.
  ///
  /// Best for multi-color items such as emoji or images.
  grayscale,

  /// Paints the item with reduced opacity (see `unratedOpacity`).
  opacity,

  /// Paints nothing: only the rated part of the bar is visible.
  ///
  /// Unrated items keep their space, so they can still be tapped. A separate
  /// empty widget (`emptyItemBuilder`, or `RatingItems.empty`) is still shown.
  hidden;

  /// The color filter applied to the unrated portion of a child item, or null
  /// when this style is not filter based.
  ColorFilter? colorFilter(Color unratedColor) => switch (this) {
    mask => ColorFilter.mode(unratedColor, BlendMode.srcIn),
    grayscale => _grayscale,
    opacity || hidden => null,
  };

  /// The color used for the unrated portion of a glyph (icon or shape) item
  /// whose rated color is [ratedColor].
  Color glyphColor({
    required Color ratedColor,
    required Color unratedColor,
    required double unratedOpacity,
  }) => switch (this) {
    mask => unratedColor,
    opacity => ratedColor.withValues(alpha: ratedColor.a * unratedOpacity),
    grayscale => _gray(ratedColor),
    hidden => ratedColor.withValues(alpha: 0),
  };

  static const _grayscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  static Color _gray(Color color) {
    final luma = 0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b;
    return Color.from(alpha: color.a, red: luma, green: luma, blue: luma);
  }
}
