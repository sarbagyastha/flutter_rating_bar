/// Shows `itemLabelBuilder`: names for each item, used by tooltips,
/// semantics and keyboard announcements.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/widgets/fade_switcher.dart';
import 'package:material_ui/material_ui.dart';

class const Labels({super.key}) extends StatefulWidget {
  @override
  State<Labels> createState() => _LabelsState();
}

class _LabelsState extends State<Labels> {
  static const _labels = ['Terrible', 'Bad', 'Okay', 'Good', 'Excellent'];

  double _rating = 4;
  double? _hover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = _hover ?? _rating;
    final label = shown == 0 ? 'No rating' : _labels[shown.ceil() - 1];

    return Column(
      spacing: 12,
      children: [
        // ▼ Hover an item to see its tooltip.
        RatingBar.icon(
          Icons.star_rounded,
          initialRating: _rating,
          itemSize: 44,
          itemLabelBuilder: (index) => _labels[index],
          onHover: (value) => setState(() => _hover = value),
          onRatingUpdate: (rating) => setState(() => _rating = rating),
        ),
        FadeSwitcher(
          value: label,
          child: Text(
            label,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
