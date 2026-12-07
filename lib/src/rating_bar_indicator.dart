import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_item.dart';
import 'package:flutter_rating_bar/src/internal/rating_item_animator.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/internal/rating_style.dart';
import 'package:flutter_rating_bar/src/internal/rating_value_animator.dart';
import 'package:flutter_rating_bar/src/rating_bar.dart';
import 'package:flutter_rating_bar/src/rating_bar_theme.dart';
import 'package:flutter_rating_bar/src/rating_motion_scheme.dart';
import 'package:flutter_rating_bar/src/rating_unrated_style.dart';
import 'package:material_ui/material_ui.dart'
    show Easing, MaterialShapes, RoundedPolygon;

/// A read-only rating display that supports any fractional [rating], such as
/// 3.7.
///
/// Use [RatingBar] when the user should pick a rating.
///
/// Set a [motionScheme] for Material 3 Expressive motion: rating changes
/// spring and cascade across the items.
class RatingBarIndicator extends StatefulWidget {
  /// Creates an indicator whose items are built by [itemBuilder].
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
  State<RatingBarIndicator> createState() => _RatingBarIndicatorState();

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

class _RatingBarIndicatorState extends State<RatingBarIndicator>
    with TickerProviderStateMixin {
  late final RatingValueAnimator _animator = RatingValueAnimator(
    vsync: this,
    initialValue: widget.rating,
  );

  RatingBarThemeData _theme = const RatingBarThemeData();

  /// The per-item springs, in expressive mode only.
  RatingItemAnimator? _items;
  RatingMotionScheme? _motionScheme;

  bool get _isMorph => widget._morphRated != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(RatingBarIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
    if (oldWidget.rating != widget.rating) {
      _animator.animateTo(
        widget.rating,
        // In expressive mode the per-item springs animate; the value jumps.
        duration: _motionScheme != null
            ? Duration.zero
            : widget.animationDuration ??
                  _theme.animationDuration ??
                  Duration.zero,
        curve:
            widget.animationCurve ?? _theme.animationCurve ?? Easing.standard,
      );
    }
  }

  /// Creates, updates or disposes the per-item springs.
  void _syncMotion() {
    _theme = RatingBarTheme.of(context);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final scheme = _motionScheme =
        widget.motionScheme ??
        _theme.motionScheme ??
        (_isMorph ? RatingMotionScheme.expressive : null);
    if (scheme == null) {
      _items?.dispose();
      _items = null;
      return;
    }
    final spatial =
        widget.spatialSpring ?? _theme.spatialSpring ?? scheme.spatial;
    final effects =
        widget.effectsSpring ?? _theme.effectsSpring ?? scheme.effects;
    final stagger =
        widget.staggerDelay ??
        _theme.staggerDelay ??
        const Duration(milliseconds: 30);
    final items = _items;
    if (items == null) {
      _items = RatingItemAnimator(
        vsync: this,
        rating: _animator.value,
        itemCount: widget.itemCount,
        spatial: spatial,
        effects: effects,
        staggerDelay: stagger,
        morph: _isMorph,
        reduceMotion: reduceMotion,
      );
    } else {
      items
        ..spatial = spatial
        ..effects = effects
        ..staggerDelay = stagger
        ..reduceMotion = reduceMotion
        ..itemCount = widget.itemCount
        ..morph = _isMorph;
    }
  }

  @override
  void dispose() {
    _items?.dispose();
    _animator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme;
    final style = RatingStyle.of(context, theme, motionScheme: _motionScheme);
    final textDirection = widget.textDirection ?? Directionality.of(context);
    final itemSize = widget.itemSize ?? theme.itemSize ?? 40;
    final padding = widget.itemPadding ?? theme.itemPadding;
    final unratedColor =
        widget.unratedColor ?? theme.unratedColor ?? style.unratedColor;
    final unratedStyle =
        widget.unratedStyle ?? theme.unratedStyle ?? RatingUnratedStyle.mask;
    final unratedOpacity = widget.unratedOpacity ?? theme.unratedOpacity ?? 0.3;
    final glyph = switch ((widget._icon, widget._shape, widget._morphRated)) {
      (final IconData icon, _, _) => IconGlyph(icon),
      (_, final ShapeBorder shape, _) => ShapeGlyph(shape),
      (_, _, final RoundedPolygon rated) => MorphGlyph(
        widget._morphUnrated ?? MaterialShapes.circle,
        rated,
      ),
      _ => null,
    };
    final items = _items;
    final builder = widget.itemBuilder;

    final children = <Widget>[
      for (var index = 0; index < widget.itemCount; index++)
        _padded(
          padding,
          RatingItem(
            index: index,
            rating: _animator.value,
            size: itemSize,
            textDirection: textDirection,
            unratedColor: unratedColor,
            unratedStyle: unratedStyle,
            unratedOpacity: unratedOpacity,
            ratedColorBuilder: widget.ratedColorBuilder,
            glyph: glyph,
            glyphColor:
                widget._color ??
                theme.ratedColor ??
                (style.expressive ? style.ratedColor : null),
            fillAnimation: items?.fill(index),
            morphAnimation: items?.morphOf(index),
            children: [?builder?.call(context, index)],
          ),
        ),
    ];

    return Semantics(
      label: widget.semanticLabel,
      value: '${formatRating(widget.rating)} of ${widget.itemCount}',
      readOnly: true,
      textDirection: textDirection,
      child: SingleChildScrollView(
        scrollDirection: widget.direction,
        physics: widget.physics,
        child: RepaintBoundary(
          child: Flex(
            direction: widget.direction,
            mainAxisSize: MainAxisSize.min,
            textDirection: textDirection,
            spacing: widget.itemSpacing ?? theme.itemSpacing ?? 0,
            children: children,
          ),
        ),
      ),
    );
  }

  static Widget _padded(EdgeInsetsGeometry? padding, Widget child) =>
      padding == null || padding == EdgeInsets.zero
      ? child
      : Padding(padding: padding, child: child);
}
