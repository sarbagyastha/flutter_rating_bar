/// A fast, fully customizable rating bar for Flutter.
///
/// * `RatingBar`: rating input, or a read-only display of any fractional
///   rating when `onRatingUpdate` is null.
/// * `RatingFormField`: `RatingBar` integrated with `Form` validation.
/// * `RatingSummary`: app-store-style average and histogram.
/// * `RatingBarTheme`: shared defaults for all of the above.
///
/// Material 3 Expressive: `RatingBar.morph` morphs `MaterialShapes` as items
/// fill, and a `RatingMotionScheme` drives every animation with `Springs`.
library;

export 'package:material_ui/material_ui.dart'
    show CornerRounding, MaterialShapes, RoundedPolygon, Springs;

export 'src/rating_bar.dart';
export 'src/rating_bar_indicator.dart';
export 'src/rating_bar_theme.dart';
export 'src/rating_fill_mode.dart';
export 'src/rating_form_field.dart';
export 'src/rating_glow.dart';
export 'src/rating_items.dart';
export 'src/rating_motion_scheme.dart';
export 'src/rating_summary.dart';
export 'src/rating_unrated_style.dart';
