// Keeps the deprecated itemPadding working until it is removed in 6.0.0.
// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart'
    show ColorScheme, Theme, ThemeData, ThemeExtension;

/// Default values for [RatingBar], [RatingFormField] and [RatingSummary]
/// descendants.
///
/// Provide it with a [RatingBarTheme] widget, or as a [ThemeData] extension:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: [RatingBarThemeData.expressive(colorScheme)],
///   ),
/// )
/// ```
///
/// A [RatingBarTheme] wins over the [ThemeData] extension, and any explicit
/// widget parameter wins over both.
@immutable
class const RatingBarThemeData({
  /// Color of rated glyph items (`.icon`, `.shape` and `.morph`
  /// constructors) and of [RatingSummary] bars.
  ///
  /// Defaults to `ColorScheme.primary` in expressive mode, otherwise amber.
  final Color? ratedColor,

  /// Color of the unrated portion of an item.
  ///
  /// Defaults to `ColorScheme.surfaceContainerHighest` in expressive mode,
  /// otherwise the ambient [IconTheme] color at 38% opacity.
  final Color? unratedColor,

  /// How the unrated portion of an item is drawn.
  final RatingUnratedStyle? unratedStyle,

  /// Opacity used by [RatingUnratedStyle.opacity].
  final double? unratedOpacity,

  /// Glow painted behind rated items while the user interacts.
  final RatingGlow? glowStyle,

  /// Width and height of each item.
  final double? itemSize,

  /// Width and height of each item, for non-square items; wins over
  /// [itemSize].
  final Size? itemExtent,

  /// Which items the rating fills: all up to it, or only the one it is in.
  final RatingFillMode? fillMode,

  /// Padding around each item. Deprecated: use [itemSpacing].
  @Deprecated(
    'Use itemSpacing for the gap between items, or wrap the bar in a '
    'Padding for space around it. '
    'This parameter will be removed in 6.0.0.',
  )
  final EdgeInsetsGeometry? itemPadding,

  /// Space between items along the main axis.
  final double? itemSpacing,

  /// Color of the keyboard focus ring.
  final Color? focusColor,

  /// Duration of the fill animation on tap, keyboard and value changes.
  ///
  /// Ignored in expressive mode, where springs drive the animation.
  final Duration? animationDuration,

  /// Curve of the fill animation.
  ///
  /// Ignored in expressive mode, where springs drive the animation.
  final Curve? animationCurve,

  /// Whether a haptic selection click is played when the value changes.
  final bool? enableFeedback,

  /// Color of [RatingFormField] error text.
  final Color? errorColor,

  /// The Material 3 Expressive motion scheme; non-null turns on expressive
  /// mode for every descendant rating bar.
  final RatingMotionScheme? motionScheme,

  /// Overrides the spatial spring of the motion scheme (morph, press bounce).
  final SpringDescription? spatialSpring,

  /// Overrides the effects spring of the motion scheme (fill, color, glow).
  final SpringDescription? effectsSpring,

  /// Whether the pressed item bounces in expressive mode. Defaults to true.
  final bool? pressBounce,

  /// Delay between items that start moving together in expressive mode.
  /// Defaults to 30ms; [Duration.zero] turns the cascade off.
  final Duration? staggerDelay,
}) extends ThemeExtension<RatingBarThemeData> with Diagnosticable {
  /// Creates a rating bar theme description.
  this;

  /// A Material 3 Expressive theme whose colors come from [scheme].
  factory expressive(
    ColorScheme scheme, {
    RatingMotionScheme motionScheme = RatingMotionScheme.expressive,
  }) => RatingBarThemeData(
    motionScheme: motionScheme,
    ratedColor: scheme.primary,
    unratedColor: scheme.surfaceContainerHighest,
    focusColor: scheme.secondary,
    errorColor: scheme.error,
    glowStyle: RatingGlow(color: scheme.primary),
  );

  @override
  RatingBarThemeData copyWith({
    Color? ratedColor,
    Color? unratedColor,
    RatingUnratedStyle? unratedStyle,
    double? unratedOpacity,
    RatingGlow? glowStyle,
    double? itemSize,
    Size? itemExtent,
    RatingFillMode? fillMode,
    @Deprecated(
      'Use itemSpacing for the gap between items, or wrap the bar in a '
      'Padding for space around it. '
      'This parameter will be removed in 6.0.0.',
    )
    EdgeInsetsGeometry? itemPadding,
    double? itemSpacing,
    Color? focusColor,
    Duration? animationDuration,
    Curve? animationCurve,
    bool? enableFeedback,
    Color? errorColor,
    RatingMotionScheme? motionScheme,
    SpringDescription? spatialSpring,
    SpringDescription? effectsSpring,
    bool? pressBounce,
    Duration? staggerDelay,
  }) => RatingBarThemeData(
    ratedColor: ratedColor ?? this.ratedColor,
    unratedColor: unratedColor ?? this.unratedColor,
    unratedStyle: unratedStyle ?? this.unratedStyle,
    unratedOpacity: unratedOpacity ?? this.unratedOpacity,
    glowStyle: glowStyle ?? this.glowStyle,
    itemSize: itemSize ?? this.itemSize,
    itemExtent: itemExtent ?? this.itemExtent,
    fillMode: fillMode ?? this.fillMode,
    itemPadding: itemPadding ?? this.itemPadding,
    itemSpacing: itemSpacing ?? this.itemSpacing,
    focusColor: focusColor ?? this.focusColor,
    animationDuration: animationDuration ?? this.animationDuration,
    animationCurve: animationCurve ?? this.animationCurve,
    enableFeedback: enableFeedback ?? this.enableFeedback,
    errorColor: errorColor ?? this.errorColor,
    motionScheme: motionScheme ?? this.motionScheme,
    spatialSpring: spatialSpring ?? this.spatialSpring,
    effectsSpring: effectsSpring ?? this.effectsSpring,
    pressBounce: pressBounce ?? this.pressBounce,
    staggerDelay: staggerDelay ?? this.staggerDelay,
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
      itemExtent: itemExtent ?? other.itemExtent,
      fillMode: fillMode ?? other.fillMode,
      itemPadding: itemPadding ?? other.itemPadding,
      itemSpacing: itemSpacing ?? other.itemSpacing,
      focusColor: focusColor ?? other.focusColor,
      animationDuration: animationDuration ?? other.animationDuration,
      animationCurve: animationCurve ?? other.animationCurve,
      enableFeedback: enableFeedback ?? other.enableFeedback,
      errorColor: errorColor ?? other.errorColor,
      motionScheme: motionScheme ?? other.motionScheme,
      spatialSpring: spatialSpring ?? other.spatialSpring,
      effectsSpring: effectsSpring ?? other.effectsSpring,
      pressBounce: pressBounce ?? other.pressBounce,
      staggerDelay: staggerDelay ?? other.staggerDelay,
    );
  }

  /// Linearly interpolates between this theme and [other].
  @override
  RatingBarThemeData lerp(RatingBarThemeData? other, double t) {
    if (identical(this, other)) return this;
    T? pick<T>(T? x, T? y) => t < 0.5 ? x : y;
    final b = other;
    return RatingBarThemeData(
      ratedColor: Color.lerp(ratedColor, b?.ratedColor, t),
      unratedColor: Color.lerp(unratedColor, b?.unratedColor, t),
      unratedStyle: pick(unratedStyle, b?.unratedStyle),
      unratedOpacity: lerpDouble(unratedOpacity, b?.unratedOpacity, t),
      glowStyle: pick(glowStyle, b?.glowStyle),
      itemSize: lerpDouble(itemSize, b?.itemSize, t),
      itemExtent: Size.lerp(itemExtent, b?.itemExtent, t),
      fillMode: pick(fillMode, b?.fillMode),
      itemPadding: EdgeInsetsGeometry.lerp(itemPadding, b?.itemPadding, t),
      itemSpacing: lerpDouble(itemSpacing, b?.itemSpacing, t),
      focusColor: Color.lerp(focusColor, b?.focusColor, t),
      animationDuration: pick(animationDuration, b?.animationDuration),
      animationCurve: pick(animationCurve, b?.animationCurve),
      enableFeedback: pick(enableFeedback, b?.enableFeedback),
      errorColor: Color.lerp(errorColor, b?.errorColor, t),
      motionScheme: pick(motionScheme, b?.motionScheme),
      spatialSpring: pick(spatialSpring, b?.spatialSpring),
      effectsSpring: pick(effectsSpring, b?.effectsSpring),
      pressBounce: pick(pressBounce, b?.pressBounce),
      staggerDelay: pick(staggerDelay, b?.staggerDelay),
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
      other.itemExtent == itemExtent &&
      other.fillMode == fillMode &&
      other.itemPadding == itemPadding &&
      other.itemSpacing == itemSpacing &&
      other.focusColor == focusColor &&
      other.animationDuration == animationDuration &&
      other.animationCurve == animationCurve &&
      other.enableFeedback == enableFeedback &&
      other.errorColor == errorColor &&
      other.motionScheme == motionScheme &&
      _springEquals(other.spatialSpring, spatialSpring) &&
      _springEquals(other.effectsSpring, effectsSpring) &&
      other.pressBounce == pressBounce &&
      other.staggerDelay == staggerDelay;

  @override
  int get hashCode => Object.hashAll([
    ratedColor,
    unratedColor,
    unratedStyle,
    unratedOpacity,
    glowStyle,
    itemSize,
    itemExtent,
    fillMode,
    itemPadding,
    itemSpacing,
    focusColor,
    animationDuration,
    animationCurve,
    enableFeedback,
    errorColor,
    motionScheme,
    _springHash(spatialSpring),
    _springHash(effectsSpring),
    pressBounce,
    staggerDelay,
  ]);

  // SpringDescription has no value equality.
  static bool _springEquals(SpringDescription? a, SpringDescription? b) =>
      identical(a, b) ||
      (a != null &&
          b != null &&
          a.mass == b.mass &&
          a.stiffness == b.stiffness &&
          a.damping == b.damping);

  static int _springHash(SpringDescription? spring) => spring == null
      ? 0
      : Object.hash(spring.mass, spring.stiffness, spring.damping);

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
      ..add(
        DiagnosticsProperty<Size>('itemExtent', itemExtent, defaultValue: null),
      )
      ..add(EnumProperty('fillMode', fillMode, defaultValue: null))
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
      ..add(ColorProperty('errorColor', errorColor, defaultValue: null))
      ..add(EnumProperty('motionScheme', motionScheme, defaultValue: null))
      ..add(
        DiagnosticsProperty('spatialSpring', spatialSpring, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty('effectsSpring', effectsSpring, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'pressBounce',
          value: pressBounce,
          ifTrue: 'press bounce',
          ifFalse: 'no press bounce',
        ),
      )
      ..add(
        DiagnosticsProperty('staggerDelay', staggerDelay, defaultValue: null),
      );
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
///
/// The [ThemeData] extension can be used instead; see [RatingBarThemeData].
class const RatingBarTheme({
  /// The theme values for descendant rating widgets.
  required final RatingBarThemeData data,
  required super.child,
  super.key,
}) extends InheritedTheme {
  /// Creates a theme that applies [data] to descendant rating widgets.
  this;

  /// The closest [RatingBarThemeData], merged with the [ThemeData]
  /// extension, or an empty theme when neither is provided.
  static RatingBarThemeData of(BuildContext context) {
    final inherited = context
        .dependOnInheritedWidgetOfExactType<RatingBarTheme>()
        ?.data;
    final extension = Theme.of(context).extension<RatingBarThemeData>();
    return inherited?.merge(extension) ??
        extension ??
        const RatingBarThemeData();
  }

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
