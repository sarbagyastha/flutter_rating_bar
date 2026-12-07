import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/rating_bar.dart';
import 'package:flutter_rating_bar/src/rating_motion_scheme.dart';
import 'package:flutter_rating_bar/src/rating_unrated_style.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialShapes, RoundedPolygon;

/// A read-only rating display that supports any fractional [rating], such as
/// 3.7.
///
/// Deprecated: a [RatingBar] with no `onRatingUpdate` and a `rating` does the
/// same, for example `RatingBar.icon(Icons.star, rating: 3.7)`.
@Deprecated(
  'Use RatingBar with onRatingUpdate: null and rating: instead. '
  'This widget will be removed in 6.0.0.',
)
class RatingBarIndicator extends StatelessWidget {
  /// Creates an indicator whose items are built by [itemBuilder].
  @Deprecated(
    'Use RatingBar with onRatingUpdate: null and rating: instead. '
    'This widget will be removed in 6.0.0.',
  )
  const new({
    required IndexedWidgetBuilder this.itemBuilder,
    this.rating = 0,
    this.itemCount = 5,
    this.itemSize,
    this.itemPadding,
    this.itemSpacing,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.unratedColor,
    this.unratedStyle,
    this.unratedOpacity,
    this.ratedColorBuilder,
    this.physics = const NeverScrollableScrollPhysics(),
    this.animationDuration,
    this.animationCurve,
    this.semanticLabel,
    this.motionScheme,
    this.spatialSpring,
    this.effectsSpring,
    this.staggerDelay,
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       _icon = null,
       _shape = null,
       _morphRated = null,
       _morphUnrated = null,
       _color = null;

  /// Creates an indicator that paints [icon] directly (fastest).
  @Deprecated(
    'Use RatingBar with onRatingUpdate: null and rating: instead. '
    'This widget will be removed in 6.0.0.',
  )
  const new icon(
    IconData icon, {
    this._color,
    this.rating = 0,
    this.itemCount = 5,
    this.itemSize,
    this.itemPadding,
    this.itemSpacing,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.unratedColor,
    this.unratedStyle,
    this.unratedOpacity,
    this.ratedColorBuilder,
    this.physics = const NeverScrollableScrollPhysics(),
    this.animationDuration,
    this.animationCurve,
    this.semanticLabel,
    this.motionScheme,
    this.spatialSpring,
    this.effectsSpring,
    this.staggerDelay,
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       itemBuilder = null,
       _icon = icon,
       _shape = null,
       _morphRated = null,
       _morphUnrated = null;

  /// Creates an indicator that paints the outer path of [shape].
  @Deprecated(
    'Use RatingBar with onRatingUpdate: null and rating: instead. '
    'This widget will be removed in 6.0.0.',
  )
  const new shape(
    ShapeBorder shape, {
    this._color,
    this.rating = 0,
    this.itemCount = 5,
    this.itemSize,
    this.itemPadding,
    this.itemSpacing,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.unratedColor,
    this.unratedStyle,
    this.unratedOpacity,
    this.ratedColorBuilder,
    this.physics = const NeverScrollableScrollPhysics(),
    this.animationDuration,
    this.animationCurve,
    this.semanticLabel,
    this.motionScheme,
    this.spatialSpring,
    this.effectsSpring,
    this.staggerDelay,
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       itemBuilder = null,
       _icon = null,
       _shape = shape,
       _morphRated = null,
       _morphUnrated = null;

  /// Creates an indicator whose items morph from the [unrated] to the [rated]
  /// Material 3 Expressive shape as they fill; a partly rated item takes the
  /// in-between shape and a blended color.
  ///
  /// [unrated] defaults to [MaterialShapes.circle], and [motionScheme] to
  /// [RatingMotionScheme.expressive] (after the theme).
  @Deprecated(
    'Use RatingBar with onRatingUpdate: null and rating: instead. '
    'This widget will be removed in 6.0.0.',
  )
  const new morph({
    required RoundedPolygon rated,
    RoundedPolygon? unrated,
    this._color,
    this.rating = 0,
    this.itemCount = 5,
    this.itemSize,
    this.itemPadding,
    this.itemSpacing,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.unratedColor,
    this.unratedStyle,
    this.unratedOpacity,
    this.ratedColorBuilder,
    this.physics = const NeverScrollableScrollPhysics(),
    this.animationDuration,
    this.animationCurve,
    this.semanticLabel,
    this.motionScheme,
    this.spatialSpring,
    this.effectsSpring,
    this.staggerDelay,
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       itemBuilder = null,
       _icon = null,
       _shape = null,
       _morphRated = rated,
       _morphUnrated = unrated;

  /// Builds the widget of each item. Null for `.icon`, `.shape` and `.morph`.
  final IndexedWidgetBuilder? itemBuilder;

  /// The rating to display. Any fraction is supported.
  final double rating;

  /// {@macro flutterRatingBar.itemCount}
  final int itemCount;

  /// {@macro flutterRatingBar.itemSize}
  final double? itemSize;

  /// {@macro flutterRatingBar.itemPadding}
  final EdgeInsetsGeometry? itemPadding;

  /// {@macro flutterRatingBar.itemSpacing}
  final double? itemSpacing;

  /// {@macro flutterRatingBar.direction}
  final Axis direction;

  /// {@macro flutterRatingBar.textDirection}
  final TextDirection? textDirection;

  /// {@macro flutterRatingBar.unratedColor}
  final Color? unratedColor;

  /// {@macro flutterRatingBar.unratedStyle}
  final RatingUnratedStyle? unratedStyle;

  /// {@macro flutterRatingBar.unratedOpacity}
  final double? unratedOpacity;

  /// {@macro flutterRatingBar.ratedColorBuilder}
  final Color Function(double rating)? ratedColorBuilder;

  /// Scroll physics when the items overflow. Defaults to
  /// [NeverScrollableScrollPhysics].
  final ScrollPhysics physics;

  /// {@macro flutterRatingBar.animationDuration}
  final Duration? animationDuration;

  /// {@macro flutterRatingBar.animationCurve}
  final Curve? animationCurve;

  /// Semantic label, for example "Average rating". The value is announced as
  /// "3.5 of 5".
  final String? semanticLabel;

  /// {@macro flutterRatingBar.motionScheme}
  final RatingMotionScheme? motionScheme;

  /// {@macro flutterRatingBar.spatialSpring}
  final SpringDescription? spatialSpring;

  /// {@macro flutterRatingBar.effectsSpring}
  final SpringDescription? effectsSpring;

  /// {@macro flutterRatingBar.staggerDelay}
  final Duration? staggerDelay;

  final IconData? _icon;
  final ShapeBorder? _shape;
  final RoundedPolygon? _morphRated;
  final RoundedPolygon? _morphUnrated;
  final Color? _color;

  @override
  Widget build(BuildContext context) {
    final Widget bar = switch ((itemBuilder, _icon, _shape, _morphRated)) {
      (final IndexedWidgetBuilder builder, _, _, _) => RatingBar.builder(
        itemBuilder: builder,
        rating: rating,
        itemCount: itemCount,
        itemSize: itemSize,
        itemPadding: itemPadding,
        itemSpacing: itemSpacing,
        direction: direction,
        textDirection: textDirection,
        unratedColor: unratedColor,
        unratedStyle: unratedStyle,
        unratedOpacity: unratedOpacity,
        ratedColorBuilder: ratedColorBuilder,
        animationDuration: animationDuration,
        animationCurve: animationCurve,
        semanticLabel: semanticLabel,
        motionScheme: motionScheme,
        spatialSpring: spatialSpring,
        effectsSpring: effectsSpring,
        staggerDelay: staggerDelay,
      ),
      (_, final IconData icon, _, _) => RatingBar.icon(
        icon,
        color: _color,
        rating: rating,
        itemCount: itemCount,
        itemSize: itemSize,
        itemPadding: itemPadding,
        itemSpacing: itemSpacing,
        direction: direction,
        textDirection: textDirection,
        unratedColor: unratedColor,
        unratedStyle: unratedStyle,
        unratedOpacity: unratedOpacity,
        ratedColorBuilder: ratedColorBuilder,
        animationDuration: animationDuration,
        animationCurve: animationCurve,
        semanticLabel: semanticLabel,
        motionScheme: motionScheme,
        spatialSpring: spatialSpring,
        effectsSpring: effectsSpring,
        staggerDelay: staggerDelay,
      ),
      (_, _, final ShapeBorder shape, _) => RatingBar.shape(
        shape,
        color: _color,
        rating: rating,
        itemCount: itemCount,
        itemSize: itemSize,
        itemPadding: itemPadding,
        itemSpacing: itemSpacing,
        direction: direction,
        textDirection: textDirection,
        unratedColor: unratedColor,
        unratedStyle: unratedStyle,
        unratedOpacity: unratedOpacity,
        ratedColorBuilder: ratedColorBuilder,
        animationDuration: animationDuration,
        animationCurve: animationCurve,
        semanticLabel: semanticLabel,
        motionScheme: motionScheme,
        spatialSpring: spatialSpring,
        effectsSpring: effectsSpring,
        staggerDelay: staggerDelay,
      ),
      (_, _, _, final RoundedPolygon rated) => RatingBar.morph(
        rated: rated,
        unrated: _morphUnrated,
        color: _color,
        rating: rating,
        itemCount: itemCount,
        itemSize: itemSize,
        itemPadding: itemPadding,
        itemSpacing: itemSpacing,
        direction: direction,
        textDirection: textDirection,
        unratedColor: unratedColor,
        unratedStyle: unratedStyle,
        unratedOpacity: unratedOpacity,
        ratedColorBuilder: ratedColorBuilder,
        animationDuration: animationDuration,
        animationCurve: animationCurve,
        semanticLabel: semanticLabel,
        motionScheme: motionScheme,
        spatialSpring: spatialSpring,
        effectsSpring: effectsSpring,
        staggerDelay: staggerDelay,
      ),
      _ => throw StateError('RatingBarIndicator has no item description.'),
    };
    // The items overflow into a scroll view, as in 4.x, rather than wrapping.
    return SingleChildScrollView(
      scrollDirection: direction,
      physics: physics,
      child: bar,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('rating', rating))
      ..add(IntProperty('itemCount', itemCount, defaultValue: 5))
      ..add(
        EnumProperty('direction', direction, defaultValue: Axis.horizontal),
      );
  }
}
