/// Shows `minRating`, `maxRating` and `allowClear`.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const MinMaxClear({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: 16,
      children: [
        _Example(
          title: 'allowClear: true (default)',
          hint: 'Tap the selected star again to clear it',
          initialRating: 3,
        ),
        _Example(
          title: 'allowClear: false',
          hint: 'At least one star stays selected',
          initialRating: 3,
          allowClear: false,
        ),
        _Example(
          title: 'minRating: 2',
          hint: 'Ratings below 2 snap up to 2',
          initialRating: 2,
          minRating: 2,
        ),
        _Example(
          title: 'maxRating: 4',
          hint: 'The fifth star cannot be selected',
          initialRating: 4,
          maxRating: 4,
        ),
      ],
    );
  }
}

class const _Example({
  required final String title,
  required final String hint,
  required final double initialRating,
  final double minRating = 0,
  final double? maxRating,
  final bool allowClear = true,
}) extends StatefulWidget {
  @override
  State<_Example> createState() => _ExampleState();
}

class _ExampleState extends State<_Example> {
  late double _rating = widget.initialRating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: theme.textTheme.labelLarge),
              Text(
                widget.hint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // ▼ The bar.
        RatingBar.icon(
          Icons.star_rounded,
          initialRating: widget.initialRating,
          minRating: widget.minRating,
          maxRating: widget.maxRating,
          allowClear: widget.allowClear,
          itemSize: 24,
          onRatingUpdate: (rating) => setState(() => _rating = rating),
        ),
        SizedBox(
          width: 32,
          child: Text(
            _rating.toStringAsFixed(0),
            textAlign: TextAlign.end,
            style: theme.textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}
