/// Shows `RatingBar.shape`: any `ShapeBorder` as the item.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const ShapeRating({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelLarge;

    return Column(
      spacing: 8,
      children: [
        Text('StarBorder', style: labelStyle),
        // ▼ A soft, rounded star.
        RatingBar.shape(
          const StarBorder(innerRadiusRatio: 0.45, pointRounding: 0.3),
          initialRating: 3.5,
          allowHalfRating: true,
          itemSize: 40,
          onRatingUpdate: (_) {},
        ),
        const SizedBox(height: 8),
        Text('StarBorder.polygon', style: labelStyle),
        // ▼ Rounded hexagons.
        RatingBar.shape(
          const StarBorder.polygon(sides: 6, pointRounding: 0.3),
          initialRating: 2,
          itemSize: 36,
          onRatingUpdate: (_) {},
        ),
        const SizedBox(height: 8),
        Text('CircleBorder', style: labelStyle),
        // ▼ Ten dots, for a 1–10 scale.
        RatingBar.shape(
          const CircleBorder(),
          initialRating: 7,
          itemCount: 10,
          itemSize: 20,
          itemSpacing: 6,
          onRatingUpdate: (_) {},
        ),
      ],
    );
  }
}
