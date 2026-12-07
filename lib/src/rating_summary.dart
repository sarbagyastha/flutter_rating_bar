import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/rating_bar_indicator.dart';
import 'package:flutter_rating_bar/src/rating_bar_theme.dart';

/// An app-store-style rating summary: the average, a small indicator, the
/// total count and a histogram with one bar per star value.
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
  /// Defaults to [RatingBarThemeData.ratedColor], then amber.
  final Color? barColor,

  /// Color of the empty part of the histogram bars.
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
  /// Defaults to [RatingBarThemeData.animationDuration], then 400ms.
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
    final textDirection = Directionality.of(context);
    final baseStyle = DefaultTextStyle.of(context).style;
    final mutedColor =
        baseStyle.color ??
        IconTheme.of(context).color ??
        const Color(0xFF000000);
    final color = barColor ?? theme.ratedColor ?? const Color(0xFFFFC107);
    final background = barBackgroundColor ?? mutedColor.withValues(alpha: 0.12);
    final duration =
        animationDuration ??
        theme.animationDuration ??
        const Duration(milliseconds: 400);
    final avg = average ?? computedAverage;
    final sum = total;
    final maxCount = counts.values.fold(0, (a, b) => a > b ? a : b);

    final headline = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          avg.toStringAsFixed(1),
          style: baseStyle.copyWith(
            fontSize: 48,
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
          style: baseStyle.copyWith(
            fontSize: 12,
            color: mutedColor.withValues(alpha: 0.7),
          ),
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
            background: background,
            height: barHeight,
            duration: duration,
            showLabel: showLabels,
            labelStyle: baseStyle.copyWith(fontSize: 12),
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
  required final Color background,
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
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CustomPaint(
                    size: Size.fromHeight(height),
                    painter: _BarPainter(
                      fraction: value,
                      color: color,
                      background: background,
                      textDirection: textDirection,
                    ),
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

class _BarPainter({
  required final double fraction,
  required final Color color,
  required final Color background,
  required final TextDirection textDirection,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final track = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, radius),
      Paint()..color = background,
    );
    if (fraction <= 0) return;
    final width = size.width * fraction.clamp(0.0, 1.0);
    final fill = textDirection == TextDirection.ltr
        ? Rect.fromLTWH(0, 0, width, size.height)
        : Rect.fromLTWH(size.width - width, 0, width, size.height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(fill, radius),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.color != color ||
      oldDelegate.background != background ||
      oldDelegate.textDirection != textDirection;
}
