import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

/// The three widgets used by [RatingBar] to draw each item, depending on how
/// much of that item is rated.
///
/// Unlike [RatingBar.builder], these widgets are painted as given: no unrated
/// color mask is applied.
///
/// ```dart
/// RatingBar(
///   items: RatingItems(
///     full: Image.asset('assets/heart.png'),
///     half: Image.asset('assets/heart_half.png'),
///     empty: Image.asset('assets/heart_border.png'),
///   ),
///   onRatingUpdate: print,
/// )
/// ```
@immutable
class const RatingItems({
  /// Widget used when the item is completely rated.
  required final Widget full,

  /// Widget used when the item is partially rated.
  ///
  /// It is mirrored horizontally in right-to-left layouts.
  required final Widget half,

  /// Widget used when the item is not rated.
  required final Widget empty,
}) {
  /// Creates the set of widgets used to draw rating items.
  this;
}

/// Former name of [RatingItems].
@Deprecated(
  'Use RatingItems instead. '
  'This alias will be removed in 6.0.0.',
)
typedef RatingWidget = RatingItems;
