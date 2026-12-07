/// Shows `RatingSummary`: an app-store-style average and histogram.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const Summary({super.key}) extends StatefulWidget {
  @override
  State<Summary> createState() => _SummaryState();
}

class _SummaryState extends State<Summary> {
  final _counts = <int, int>{5: 1873, 4: 642, 3: 211, 2: 77, 1: 104};

  void _addRating(double rating) {
    final stars = rating.round();
    if (stars == 0) return;
    setState(() => _counts[stars] = _counts[stars]! + 100);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      spacing: 20,
      children: [
        // ▼ The average is computed from counts unless you pass `average`.
        RatingSummary(counts: {..._counts}),
        const Divider(),
        Text('Add 100 ratings of…', style: textTheme.labelLarge),
        RatingBar.icon(
          Icons.star_rounded,
          rating: 0,
          itemSize: 32,
          itemLabelBuilder: (index) => '${index + 1} stars',
          onRatingUpdate: _addRating,
        ),
      ],
    );
  }
}
