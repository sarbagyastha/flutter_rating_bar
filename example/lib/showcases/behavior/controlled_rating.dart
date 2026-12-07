/// Shows a controlled `RatingBar`: the parent owns the value through
/// `rating`, so buttons and a slider can change it too.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/widgets/value_badge.dart';
import 'package:material_ui/material_ui.dart';

class const ControlledRating({super.key}) extends StatefulWidget {
  @override
  State<ControlledRating> createState() => _ControlledRatingState();
}

class _ControlledRatingState extends State<ControlledRating> {
  double _rating = 2.5;

  void _set(double value) => setState(() => _rating = value.clamp(0, 5));

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 16,
      children: [
        // ▼ With `rating`, the bar always shows the parent's value and
        //   reports changes through onRatingUpdate.
        RatingBar.icon(
          Icons.star_rounded,
          rating: _rating,
          allowHalfRating: true,
          itemSize: 44,
          onRatingUpdate: _set,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            IconButton.filledTonal(
              tooltip: 'Minus half',
              onPressed: _rating > 0 ? () => _set(_rating - 0.5) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            ValueBadge(value: _rating),
            IconButton.filledTonal(
              tooltip: 'Plus half',
              onPressed: _rating < 5 ? () => _set(_rating + 0.5) : null,
              icon: const Icon(Icons.add_rounded),
            ),
            IconButton(
              tooltip: 'Reset',
              onPressed: () => _set(0),
              icon: const Icon(Icons.restart_alt_rounded),
            ),
          ],
        ),
        Slider(
          value: _rating,
          max: 5,
          divisions: 10,
          label: _rating.toStringAsFixed(1),
          onChanged: _set,
        ),
      ],
    );
  }
}
