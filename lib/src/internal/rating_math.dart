import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/rating_fill_mode.dart';

/// Hit information for a single rendered rating item, expressed in that
/// item's local coordinate space.
typedef ItemHit = ({int index, Offset local, Size size});

/// A pointer position resolved onto an item: the item `index` and how far
/// along the item (0..1, in reading order) the pointer is.
typedef ResolvedPosition = ({int index, double fraction});

const double _precision = 1000000;

/// Removes floating point noise such as `0.30000000000000004`.
double normalizeRating(double value) =>
    (value * _precision).roundToDouble() / _precision;

/// The rating increment derived from `stepSize` and `allowHalfRating`.
double effectiveStep({required bool allowHalfRating, double? stepSize}) =>
    stepSize ?? (allowHalfRating ? 0.5 : 1);

/// Rounds [value] to the nearest multiple of [step].
double roundToStep(double value, double step) =>
    normalizeRating(normalizeRating(value / step).roundToDouble() * step);

/// Rounds [value] up to the next multiple of [step].
double ceilToStep(double value, double step) =>
    normalizeRating(normalizeRating(value / step).ceilToDouble() * step);

/// Clamps [value] into `[min, max]`.
double clampRating(double value, double min, double max) =>
    value.clamp(min, math.max(min, max));

/// Resolves a pointer position onto the item under it, or onto the nearest
/// item when the pointer is in a gap (padding, spacing or wrap runs).
ResolvedPosition? resolvePosition(
  Iterable<ItemHit> items, {
  required Axis axis,
  required bool rtl,
}) {
  ItemHit? best;
  var bestDistance = double.infinity;
  for (final item in items) {
    final distance = _distanceToRect(Offset.zero & item.size, item.local);
    if (distance < bestDistance) {
      best = item;
      bestDistance = distance;
    }
  }
  if (best == null) return null;

  final (:index, :local, :size) = best;
  final raw = switch (axis) {
    Axis.horizontal => size.width == 0 ? 0.0 : local.dx / size.width,
    Axis.vertical => size.height == 0 ? 0.0 : local.dy / size.height,
  };
  var fraction = raw.clamp(0.0, 1.0);
  if (rtl && axis == Axis.horizontal) fraction = 1 - fraction;
  return (index: index, fraction: fraction);
}

double _distanceToRect(Rect rect, Offset point) {
  final dx = math.max(math.max(rect.left - point.dx, 0), point.dx - rect.right);
  final dy = math.max(math.max(rect.top - point.dy, 0), point.dy - rect.bottom);
  return math.sqrt(dx * dx + dy * dy);
}

/// The rating produced by tapping at [fraction] of item [index].
///
/// Tapping always selects at least one [step] of the tapped item. When
/// [allowClear] is set, tapping the first item while the rating is within it
/// (or, with [clearOnAnyItem], tapping the current value) clears the rating.
double tapValue({
  required int index,
  required double fraction,
  required double step,
  required double current,
  required double min,
  required double max,
  bool allowClear = true,
  bool clearOnAnyItem = false,
}) {
  var value = ceilToStep(index + fraction, step);
  if (value <= index) value = normalizeRating(value + step);

  if (allowClear) {
    final clears = clearOnAnyItem
        ? (value - current).abs() < 1 / _precision
        : index == 0 && current > 0 && current <= 1;
    if (clears) value = 0;
  }
  return clampRating(value, min, max);
}

/// The rating produced by dragging to [fraction] of item [index].
double dragValue({
  required int index,
  required double fraction,
  required double step,
  required double min,
  required double max,
}) => clampRating(roundToStep(index + fraction, step), min, max);

/// Moves [current] by [delta] and snaps it onto the [step] grid.
double stepValue({
  required double current,
  required double delta,
  required double step,
  required double min,
  required double max,
}) => clampRating(roundToStep(current + delta, step), min, max);

/// The fill (0..1) of item [index] for the given [rating].
///
/// In [RatingFillMode.single] only the item the rating falls in, the one
/// covering `(index, index + 1]`, is filled.
double itemFill(double rating, int index, {RatingFillMode mode = .cumulative}) {
  final fill = (rating - index).clamp(0.0, 1.0);
  return switch (mode) {
    .cumulative => fill,
    .single => normalizeRating(rating).ceil() - 1 == index ? fill : 0.0,
  };
}

/// Formats a rating for display and semantics: `3`, `3.5`, `3.25`.
String formatRating(double value) {
  final normalized = normalizeRating(value);
  if (normalized == normalized.roundToDouble()) {
    return normalized.toInt().toString();
  }
  var text = normalized.toStringAsFixed(2);
  while (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  return text;
}
