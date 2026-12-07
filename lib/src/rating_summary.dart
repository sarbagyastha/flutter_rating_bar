import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/internal/rating_style.dart';
import 'package:flutter_rating_bar/src/rating_bar_indicator.dart';
import 'package:flutter_rating_bar/src/rating_bar_theme.dart';
import 'package:material_ui/material_ui.dart'
    show Durations, Easing, LinearProgressIndicator, Theme;

/// An app-store-style rating summary: the average, a small indicator, the
/// total count and a histogram with one Material [LinearProgressIndicator]
/// per star value.
///
/// Text styles come from the ambient `TextTheme`.
///
/// ```dart
/// RatingSummary(counts: {5: 812, 4: 240, 3: 80, 2: 30, 1: 42})
/// ```
class const RatingSummary({
  /// Number of ratings per star value, for values `1..maxStars`.
  required final Map<int, int> counts,

  /// The highest star value. Defaults to 5.
  final int maxStars = 5,

  /// The average to display. Defaults to the weighted mean of [counts].
  final double? average,

  /// Builds the total label. Defaults to `'1,234 ratings'`.
  final String Function(int total)? totalLabelBuilder,

  /// Color of the histogram bars and the indicator.
  ///
  /// Defaults to [RatingBarThemeData.ratedColor], then `ColorScheme.primary`
  /// in expressive mode, otherwise amber.
  final Color? barColor,

  /// Color of the empty part of the histogram bars.
  ///
  /// Defaults to the Material progress indicator track color.
  final Color? barBackgroundColor,

  /// Height of each histogram bar.
  final double barHeight = 8,

  /// Builds the indicator below the average. Defaults to a star
  /// [RatingBarIndicator].
  final Widget Function(BuildContext context, double average)? indicatorBuilder,

  /// Whether the star value is shown next to each histogram bar.
  final bool showLabels = true,

  /// Duration of the bar fill animation.
  ///
  /// Defaults to [RatingBarThemeData.animationDuration], then
  /// [Durations.medium4].
  final Duration? animationDuration,
  super.key,
}) extends StatelessWidget {
  /// Creates a rating summary.
  this : assert(maxStars > 0, 'maxStars must be positive.');

  static const _star = StarBorder(innerRadiusRatio: 0.45, pointRounding: 0.2);

  /// The sum of all counts.
  int get total => counts.values.fold(0, (sum, count) => sum + count);

  /// The weighted mean of [counts], or 0 without ratings.
  double get computedAverage {
    final sum = total;
    if (sum == 0) return 0;
    var weighted = 0;
    counts.forEach((stars, count) => weighted += stars * count);
    return weighted / sum;
  }

  @override
  Widget build(BuildContext context) {
    assert(
      counts.entries.every(
        (e) => e.key >= 1 && e.key <= maxStars && e.value >= 0,
      ),
      'counts keys must be within 1..maxStars and values must not be negative.',
    );
    final theme = RatingBarTheme.of(context);
    final style = RatingStyle.of(context, theme);
    final textTheme = Theme.of(context).textTheme;
    final textDirection = Directionality.of(context);
    final baseStyle = DefaultTextStyle.of(context).style;
    final mutedColor = style.colorScheme.onSurfaceVariant;
    final color = barColor ?? theme.ratedColor ?? style.ratedColor;
    final duration =
        animationDuration ?? theme.animationDuration ?? Durations.medium4;
    final avg = average ?? computedAverage;
    final sum = total;
    final maxCount = counts.values.fold(0, (a, b) => a > b ? a : b);

    final headline = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          avg.toStringAsFixed(1),
          style: (textTheme.displayMedium ?? baseStyle).copyWith(
            fontWeight: FontWeight.w600,
            height: 1,
          ),
        ),
        const SizedBox(height: 6),
        indicatorBuilder?.call(context, avg) ??
            RatingBarIndicator.shape(
              _star,
              color: color,
              rating: avg,
              itemCount: maxStars,
              itemSize: 16,
              animationDuration: duration,
            ),
        const SizedBox(height: 6),
        Text(
          totalLabelBuilder?.call(sum) ?? '${_groupDigits(sum)} ratings',
          style: (textTheme.bodySmall ?? baseStyle).copyWith(color: mutedColor),
        ),
      ],
    );

    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var stars = maxStars; stars >= 1; stars--)
          _HistogramRow(
            stars: stars,
            fraction: maxCount == 0 ? 0 : (counts[stars] ?? 0) / maxCount,
            share: sum == 0 ? 0 : (counts[stars] ?? 0) / sum,
            color: color,
            background: barBackgroundColor,
            height: barHeight,
            duration: duration,
            showLabel: showLabels,
            labelStyle: textTheme.labelMedium ?? baseStyle,
            textDirection: textDirection,
          ),
      ],
    );

    return Semantics(
      container: true,
      label:
          'Average rating ${formatRating(normalizeRating(avg))} of $maxStars, '
          '$sum ratings',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: headline),
          const SizedBox(width: 24),
          Flexible(child: rows),
        ],
      ),
    );
  }

  static String _groupDigits(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

class const _HistogramRow({
  required final int stars,
  required final double fraction,
  required final double share,
  required final Color color,
  required final Color? background,
  required final double height,
  required final Duration duration,
  required final bool showLabel,
  required final TextStyle labelStyle,
  required final TextDirection textDirection,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      label: '$stars stars, ${(share * 100).round()} percent',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              if (showLabel)
                SizedBox(
                  width: 16,
                  child: Text(
                    '$stars',
                    style: labelStyle,
                    textAlign: TextAlign.end,
                  ),
                ),
              if (showLabel) const SizedBox(width: 8),
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: fraction),
                  duration: duration,
                  curve: Easing.emphasizedDecelerate,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value.clamp(0.0, 1.0),
                    color: color,
                    backgroundColor: background,
                    minHeight: height,
                    borderRadius: BorderRadius.circular(height / 2),
                    // A histogram has no end point to mark.
                    stopIndicatorRadius: 0,
                    // Opts into the 2024 Material 3 track; deprecated only
                    // because false will become the default.
                    // ignore: deprecated_member_use
                    year2023: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
