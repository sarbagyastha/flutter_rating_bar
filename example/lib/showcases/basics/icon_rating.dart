/// Shows `RatingBar.icon`: an icon glyph painted directly, the fastest
/// variant.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/widgets/value_badge.dart';
import 'package:material_ui/material_ui.dart';

class const IconRating({super.key}) extends StatefulWidget {
  @override
  State<IconRating> createState() => _IconRatingState();
}

class _IconRatingState extends State<IconRating> {
  double _stars = 3;
  double _hearts = 4;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 20,
      children: [
        // ▼ Classic amber stars with half ratings.
        RatingBar.icon(
          Icons.star_rounded,
          color: Colors.amber,
          initialRating: _stars,
          allowHalfRating: true,
          itemSize: 44,
          onRatingUpdate: (rating) => setState(() => _stars = rating),
        ),
        ValueBadge(value: _stars),

        // ▼ Any IconData works; color defaults to the theme's rated color.
        RatingBar.icon(
          Icons.favorite_rounded,
          initialRating: _hearts,
          itemSize: 32,
          itemSpacing: 4,
          onRatingUpdate: (rating) => setState(() => _hearts = rating),
        ),
        ValueBadge(value: _hearts, fractionDigits: 0),
      ],
    );
  }
}
