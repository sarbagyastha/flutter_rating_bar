/// Shows `RatingBar.builder`: a different widget for each item.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const BuilderRating({super.key}) extends StatefulWidget {
  @override
  State<BuilderRating> createState() => _BuilderRatingState();
}

class _BuilderRatingState extends State<BuilderRating> {
  static const List<(IconData, Color, String)> _faces = [
    (Icons.sentiment_very_dissatisfied_rounded, Colors.red, 'Awful'),
    (Icons.sentiment_dissatisfied_rounded, Colors.deepOrange, 'Meh'),
    (Icons.sentiment_neutral_rounded, Colors.amber, 'Okay'),
    (Icons.sentiment_satisfied_rounded, Colors.lightGreen, 'Good'),
    (Icons.sentiment_very_satisfied_rounded, Colors.green, 'Great'),
  ];

  double _rating = 3;

  @override
  Widget build(BuildContext context) {
    final mood = _rating == 0 ? 'Tap a face' : _faces[_rating.toInt() - 1].$3;

    return Column(
      spacing: 16,
      children: [
        // ▼ itemBuilder returns any widget. The unrated part is masked with
        //   unratedColor, so the faces turn gray until selected.
        RatingBar.builder(
          itemBuilder: (context, index) {
            final (icon, color, _) = _faces[index];
            return Icon(icon, color: color);
          },
          initialRating: _rating,
          itemSize: 48,
          itemSpacing: 4,
          onRatingUpdate: (rating) => setState(() => _rating = rating),
        ),
        Text(mood, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
