/// Shows `RatingBar(items: RatingItems(...))`: separate full, half and empty
/// widgets, painted as given.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/widgets/value_badge.dart';
import 'package:material_ui/material_ui.dart';

class const ImageItemsRating({super.key}) extends StatefulWidget {
  @override
  State<ImageItemsRating> createState() => _ImageItemsRatingState();
}

class _ImageItemsRatingState extends State<ImageItemsRating> {
  double _rating = 2.5;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 16,
      children: [
        // ▼ Three images from example/assets/. The half image is mirrored
        //   automatically in right-to-left layouts.
        RatingBar(
          items: RatingItems(
            full: Image.asset('assets/heart.png'),
            half: Image.asset('assets/heart_half.png'),
            empty: Image.asset('assets/heart_border.png'),
          ),
          initialRating: _rating,
          allowHalfRating: true,
          itemSize: 40,
          itemSpacing: 8,
          onRatingUpdate: (rating) => setState(() => _rating = rating),
        ),
        ValueBadge(value: _rating),
      ],
    );
  }
}
