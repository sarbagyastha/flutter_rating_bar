/// Shows rating precision: whole items, `allowHalfRating`, or any
/// `stepSize`.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/widgets/value_badge.dart';
import 'package:material_ui/material_ui.dart';

class const HalfAndStep({super.key}) extends StatefulWidget {
  @override
  State<HalfAndStep> createState() => _HalfAndStepState();
}

class _HalfAndStepState extends State<HalfAndStep> {
  double _step = 0.5;
  double _rating = 3.5;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 20,
      children: [
        SegmentedButton<double>(
          segments: const [
            ButtonSegment(value: 1, label: Text('Whole')),
            ButtonSegment(value: 0.5, label: Text('Half')),
            ButtonSegment(value: 0.1, label: Text('0.1')),
          ],
          selected: {_step},
          onSelectionChanged: (s) => setState(() => _step = s.single),
        ),
        // ▼ stepSize: 0.5 is the same as allowHalfRating: true.
        RatingBar.shape(
          const StarBorder(innerRadiusRatio: 0.45, pointRounding: 0.3),
          color: Colors.amber,
          initialRating: _rating,
          stepSize: _step,
          itemSize: 44,
          reportWhileDragging: true,
          onRatingUpdate: (rating) => setState(() => _rating = rating),
        ),
        ValueBadge(value: _rating),
      ],
    );
  }
}
