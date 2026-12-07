import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

/// Default values for [RatingBar], [RatingBarIndicator], [RatingFormField]
/// and [RatingSummary] descendants.
///
/// Provide it with a [RatingBarTheme] widget, for example from
/// `MaterialApp.builder`. Any explicit widget parameter wins over the theme.
///
/// This package only depends on the Flutter widgets layer, so it works the
/// same with Material, Cupertino or a custom design system.
@immutable
class const RatingBarThemeData({
  /// Color of rated glyph items (`.icon` and `.shape` constructors) and of
  /// [RatingSummary] bars. Defaults to amber.
  final Color? ratedColor,

  /// Color of the unrated portion of an item.
  ///
  /// Defaults to the ambient [IconTheme] color at 38% opacity.
  final Color? unratedColor,

  /// How the unrated portion of an item is drawn.
  final RatingUnratedStyle? unratedStyle,

  /// Opacity used by [RatingUnratedStyle.opacity].
  final double? unratedOpacity,

  /// Glow painted behind items while dragging.
  final RatingGlow? glowStyle,

  /// Width and height of each item.
  final double? itemSize,

  /// Padding around each item.
  final EdgeInsetsGeometry? itemPadding,

  /// Space between items along the main axis.
  final double? itemSpacing,

  /// Color of the keyboard focus ring.
  final Color? focusColor,

  /// Duration of the fill animation on tap, keyboard and value changes.
  final Duration? animationDuration,

  /// Curve of the fill animation.
  final Curve? animationCurve,

  /// Whether a haptic selection click is played when the value changes.
  final bool? enableFeedback,

  /// Color of [RatingFormField] error text.
  final Color? errorColor,
}) with Diagnosticable {
  /// Creates a rating bar theme description.
  this;

  /// Returns a copy with the given fields replaced.
  RatingBarThemeData copyWith({
    Color? ratedColor,
    Color? unratedColor,
    RatingUnratedStyle? unratedStyle,
    double? unratedOpacity,
    RatingGlow? glowStyle,
    double? itemSize,
    EdgeInsetsGeometry? itemPadding,
    double? itemSpacing,
    Color? focusColor,
    Duration? animationDuration,
    Curve? animationCurve,
    bool? enableFeedback,
    Color? errorColor,
  }) => RatingBarThemeData(
    ratedColor: ratedColor ?? this.ratedColor,
    unratedColor: unratedColor ?? this.unratedColor,
    unratedStyle: unratedStyle ?? this.unratedStyle,
    unratedOpacity: unratedOpacity ?? this.unratedOpacity,
    glowStyle: glowStyle ?? this.glowStyle,
    itemSize: itemSize ?? this.itemSize,
    itemPadding: itemPadding ?? this.itemPadding,
    itemSpacing: itemSpacing ?? this.itemSpacing,
    focusColor: focusColor ?? this.focusColor,
    animationDuration: animationDuration ?? this.animationDuration,
    animationCurve: animationCurve ?? this.animationCurve,
    enableFeedback: enableFeedback ?? this.enableFeedback,
    errorColor: errorColor ?? this.errorColor,
  );

  /// Returns a copy where null fields are taken from [other].
  RatingBarThemeData merge(RatingBarThemeData? other) {
    if (other == null) return this;
    return copyWith(
      ratedColor: ratedColor ?? other.ratedColor,
      unratedColor: unratedColor ?? other.unratedColor,
      unratedStyle: unratedStyle ?? other.unratedStyle,
      unratedOpacity: unratedOpacity ?? other.unratedOpacity,
      glowStyle: glowStyle ?? other.glowStyle,
      itemSize: itemSize ?? other.itemSize,
      itemPadding: itemPadding ?? other.itemPadding,
      itemSpacing: itemSpacing ?? other.itemSpacing,
      focusColor: focusColor ?? other.focusColor,
      animationDuration: animationDuration ?? other.animationDuration,
      animationCurve: animationCurve ?? other.animationCurve,
      enableFeedback: enableFeedback ?? other.enableFeedback,
      errorColor: errorColor ?? other.errorColor,
    );
  }

  /// Linearly interpolates between two themes.
  // Mirrors the static `lerp` of Flutter's theme data classes.
  // ignore: prefer_constructors_over_static_methods
  static RatingBarThemeData lerp(
    RatingBarThemeData? a,
    RatingBarThemeData? b,
    double t,
  ) {
    if (identical(a, b) && a != null) return a;
    T? pick<T>(T? x, T? y) => t < 0.5 ? x : y;
    return RatingBarThemeData(
      ratedColor: Color.lerp(a?.ratedColor, b?.ratedColor, t),
      unratedColor: Color.lerp(a?.unratedColor, b?.unratedColor, t),
      unratedStyle: pick(a?.unratedStyle, b?.unratedStyle),
      unratedOpacity: lerpDouble(a?.unratedOpacity, b?.unratedOpacity, t),
      glowStyle: pick(a?.glowStyle, b?.glowStyle),
      itemSize: lerpDouble(a?.itemSize, b?.itemSize, t),
      itemPadding: EdgeInsetsGeometry.lerp(a?.itemPadding, b?.itemPadding, t),
      itemSpacing: lerpDouble(a?.itemSpacing, b?.itemSpacing, t),
      focusColor: Color.lerp(a?.focusColor, b?.focusColor, t),
      animationDuration: pick(a?.animationDuration, b?.animationDuration),
      animationCurve: pick(a?.animationCurve, b?.animationCurve),
      enableFeedback: pick(a?.enableFeedback, b?.enableFeedback),
      errorColor: Color.lerp(a?.errorColor, b?.errorColor, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RatingBarThemeData &&
      other.ratedColor == ratedColor &&
      other.unratedColor == unratedColor &&
      other.unratedStyle == unratedStyle &&
      other.unratedOpacity == unratedOpacity &&
      other.glowStyle == glowStyle &&
      other.itemSize == itemSize &&
      other.itemPadding == itemPadding &&
      other.itemSpacing == itemSpacing &&
      other.focusColor == focusColor &&
      other.animationDuration == animationDuration &&
      other.animationCurve == animationCurve &&
      other.enableFeedback == enableFeedback &&
      other.errorColor == errorColor;

  @override
  int get hashCode => Object.hash(
    ratedColor,
    unratedColor,
    unratedStyle,
    unratedOpacity,
    glowStyle,
    itemSize,
    itemPadding,
    itemSpacing,
    focusColor,
    animationDuration,
    animationCurve,
    enableFeedback,
    errorColor,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('ratedColor', ratedColor, defaultValue: null))
      ..add(ColorProperty('unratedColor', unratedColor, defaultValue: null))
      ..add(EnumProperty('unratedStyle', unratedStyle, defaultValue: null))
      ..add(
        DoubleProperty('unratedOpacity', unratedOpacity, defaultValue: null),
      )
      ..add(DiagnosticsProperty('glowStyle', glowStyle, defaultValue: null))
      ..add(DoubleProperty('itemSize', itemSize, defaultValue: null))
      ..add(DiagnosticsProperty('itemPadding', itemPadding, defaultValue: null))
      ..add(DoubleProperty('itemSpacing', itemSpacing, defaultValue: null))
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null))
      ..add(
        DiagnosticsProperty(
          'animationDuration',
          animationDuration,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'animationCurve',
          animationCurve,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'enableFeedback',
          value: enableFeedback,
          ifTrue: 'feedback',
          ifFalse: 'no feedback',
        ),
      )
      ..add(ColorProperty('errorColor', errorColor, defaultValue: null));
  }
}

/// Provides [RatingBarThemeData] to descendant rating widgets.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => RatingBarTheme(
///     data: const RatingBarThemeData(itemSize: 32, ratedColor: Colors.amber),
///     child: child!,
///   ),
/// )
/// ```
class const RatingBarTheme({
  /// The theme values for descendant rating widgets.
  required final RatingBarThemeData data,
  required super.child,
  super.key,
}) extends InheritedTheme {
  /// Creates a theme that applies [data] to descendant rating widgets.
  this;

  /// The closest [RatingBarThemeData], merged with enclosing themes, or an
  /// empty theme when none is provided.
  static RatingBarThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RatingBarTheme>()?.data ??
      const RatingBarThemeData();

  /// Creates a theme that merges [data] with the enclosing theme.
  static Widget merge({
    required RatingBarThemeData data,
    required Widget child,
    Key? key,
  }) => Builder(
    builder: (context) => RatingBarTheme(
      key: key,
      data: data.merge(RatingBarTheme.of(context)),
      child: child,
    ),
  );

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RatingBarTheme(data: data, child: child);

  @override
  bool updateShouldNotify(RatingBarTheme oldWidget) => data != oldWidget.data;
}
