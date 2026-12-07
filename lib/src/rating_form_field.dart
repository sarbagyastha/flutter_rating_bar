// Forwards the deprecated itemPadding until it is removed in 6.0.0.
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/rating_bar.dart';
import 'package:flutter_rating_bar/src/rating_bar_theme.dart';
import 'package:flutter_rating_bar/src/rating_fill_mode.dart';
import 'package:flutter_rating_bar/src/rating_unrated_style.dart';
import 'package:material_ui/material_ui.dart' show Theme;

/// A [FormField] that wraps a [RatingBar], for use inside a [Form].
///
/// ```dart
/// RatingFormField(
///   icon: Icons.star,
///   validator: (value) =>
///       (value ?? 0) < 1 ? 'Please rate at least one star' : null,
///   onSaved: (value) => _rating = value,
/// )
/// ```
///
/// Items are drawn with `icon` when given, otherwise with `shape` (a star by
/// default).
class RatingFormField extends FormField<double> {
  /// Creates a rating form field.
  new({
    super.key,
    super.onSaved,
    super.validator,
    super.forceErrorText,
    double super.initialValue = 0,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    this.onChanged,
    IconData? icon,
    ShapeBorder shape = _defaultStar,
    Color? color,
    int itemCount = 5,
    double? itemSize,
    Size? itemExtent,
    @Deprecated(
      'Use itemSpacing for the gap between items, or wrap the bar in a '
      'Padding for space around it. '
      'This parameter will be removed in 6.0.0.',
    )
    EdgeInsetsGeometry? itemPadding,
    double? itemSpacing,
    double minRating = 0,
    double? maxRating,
    bool allowHalfRating = false,
    double? stepSize,
    Color? unratedColor,
    RatingUnratedStyle? unratedStyle,
    RatingFillMode? fillMode,
    Color Function(double rating)? ratedColorBuilder,
    RatingLabelBuilder? itemLabelBuilder,
    Duration? animationDuration,
    bool? enableFeedback,
    TextStyle? errorStyle,
  }) : super(
         builder: (field) {
           final state = field as _RatingFormFieldState;
           final enabled = state.widget.enabled;
           void onRatingUpdate(double value) {
             state.didChange(value);
             state.widget.onChanged?.call(value);
           }

           final value = state.value ?? 0;
           final bar = icon != null
               ? RatingBar.icon(
                   icon,
                   color: color,
                   rating: value,
                   onRatingUpdate: enabled ? onRatingUpdate : null,
                   itemCount: itemCount,
                   itemSize: itemSize,
                   itemExtent: itemExtent,
                   itemPadding: itemPadding,
                   itemSpacing: itemSpacing,
                   minRating: minRating,
                   maxRating: maxRating,
                   allowHalfRating: allowHalfRating,
                   stepSize: stepSize,
                   unratedColor: unratedColor,
                   unratedStyle: unratedStyle,
                   fillMode: fillMode,
                   ratedColorBuilder: ratedColorBuilder,
                   itemLabelBuilder: itemLabelBuilder,
                   animationDuration: animationDuration,
                   enableFeedback: enableFeedback,
                 )
               : RatingBar.shape(
                   shape,
                   color: color,
                   rating: value,
                   onRatingUpdate: enabled ? onRatingUpdate : null,
                   itemCount: itemCount,
                   itemSize: itemSize,
                   itemExtent: itemExtent,
                   itemPadding: itemPadding,
                   itemSpacing: itemSpacing,
                   minRating: minRating,
                   maxRating: maxRating,
                   allowHalfRating: allowHalfRating,
                   stepSize: stepSize,
                   unratedColor: unratedColor,
                   unratedStyle: unratedStyle,
                   fillMode: fillMode,
                   ratedColorBuilder: ratedColorBuilder,
                   itemLabelBuilder: itemLabelBuilder,
                   animationDuration: animationDuration,
                   enableFeedback: enableFeedback,
                 );

           final errorText = state.errorText;
           if (errorText == null) return bar;

           final theme = RatingBarTheme.of(state.context);
           final material = Theme.of(state.context);
           final baseStyle =
               material.textTheme.bodySmall ??
               DefaultTextStyle.of(state.context).style;
           return Column(
             mainAxisSize: MainAxisSize.min,
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               bar,
               Padding(
                 padding: const EdgeInsets.only(top: 4),
                 child: Text(
                   errorText,
                   style:
                       errorStyle ??
                       baseStyle.copyWith(
                         color: theme.errorColor ?? material.colorScheme.error,
                       ),
                 ),
               ),
             ],
           );
         },
       );

  static const _defaultStar = StarBorder(
    innerRadiusRatio: 0.45,
    pointRounding: 0.2,
  );

  /// Called when the user changes the rating.
  final ValueChanged<double>? onChanged;

  @override
  FormFieldState<double> createState() => _RatingFormFieldState();
}

class _RatingFormFieldState extends FormFieldState<double> {
  @override
  RatingFormField get widget => super.widget as RatingFormField;
}
