/// Shows `ratedColorBuilder`: the rated color follows the value.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/widgets/value_badge.dart';
import 'package:material_ui/material_ui.dart';

class const ValueColors({super.key}) extends StatefulWidget {
  @override
  State<ValueColors> createState() => _ValueColorsState();
}

class _ValueColorsState extends State<ValueColors> {
  double _rating = 2.5;

  /// Red at 1 star, through amber, to green at 5 stars.
  static Color _colorFor(double rating) => HSVColor.fromAHSV(
    1,
    ((rating - 1) / 4).clamp(0, 1) * 120,
    0.8,
    0.85,
  ).toColor();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 16,
      children: [
        // ▼ The builder runs with the current (or dragged) rating.
        RatingBar.morph(
          rated: MaterialShapes.sunny,
          initialRating: _rating,
          allowHalfRating: true,
          itemSize: 44,
          reportWhileDragging: true,
          ratedColorBuilder: _colorFor,
          onRatingUpdate: (rating) => setState(() => _rating = rating),
        ),
        ValueBadge(value: _rating),
      ],
    );
  }
}
