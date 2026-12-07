import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_item.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/internal/rating_value_animator.dart';
import 'package:flutter_rating_bar/src/rating_bar.dart';
import 'package:flutter_rating_bar/src/rating_bar_theme.dart';
import 'package:flutter_rating_bar/src/rating_unrated_style.dart';

/// A read-only rating display that supports any fractional [rating], such as
/// 3.7.
///
/// Use [RatingBar] when the user should pick a rating.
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
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       _icon = null,
       _shape = null,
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
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       itemBuilder = null,
       _icon = icon,
       _shape = null;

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
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       itemBuilder = null,
       _icon = null,
       _shape = shape;

  /// Builds the widget of each item. Null for `.icon` and `.shape`.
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

  final IconData? _icon;
  final ShapeBorder? _shape;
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
    with SingleTickerProviderStateMixin {
  late final RatingValueAnimator _animator = RatingValueAnimator(
    vsync: this,
    initialValue: widget.rating,
  );

  @override
  void didUpdateWidget(RatingBarIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rating != widget.rating) {
      final theme = RatingBarTheme.of(context);
      _animator.animateTo(
        widget.rating,
        duration:
            widget.animationDuration ??
            theme.animationDuration ??
            Duration.zero,
        curve: widget.animationCurve ?? theme.animationCurve ?? Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _animator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = RatingBarTheme.of(context);
    final textDirection = widget.textDirection ?? Directionality.of(context);
    final iconColor = IconTheme.of(context).color ?? const Color(0xFF000000);
    final itemSize = widget.itemSize ?? theme.itemSize ?? 40;
    final padding = widget.itemPadding ?? theme.itemPadding;
    final unratedColor =
        widget.unratedColor ??
        theme.unratedColor ??
        iconColor.withValues(alpha: 0.38);
    final unratedStyle =
        widget.unratedStyle ?? theme.unratedStyle ?? RatingUnratedStyle.mask;
    final unratedOpacity = widget.unratedOpacity ?? theme.unratedOpacity ?? 0.3;
    final glyph = switch ((widget._icon, widget._shape)) {
      (final IconData icon, _) => IconGlyph(icon),
      (_, final ShapeBorder shape) => ShapeGlyph(shape),
      _ => null,
    };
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
            glyphColor: widget._color ?? theme.ratedColor,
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
