/// Shows `RatingBarIndicator.morph`: a read-only display of any fractional
/// rating, with springs that cascade between values.
library;

import 'dart:math' as math;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const ExpressiveIndicator({super.key}) extends StatefulWidget {
  @override
  State<ExpressiveIndicator> createState() => _ExpressiveIndicatorState();
}

class _ExpressiveIndicatorState extends State<ExpressiveIndicator> {
  final _random = math.Random(7);
  double _value = 3.7;

  void _shuffle() =>
      setState(() => _value = (_random.nextDouble() * 50).roundToDouble() / 10);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      spacing: 16,
      children: [
        Text(
          _value.toStringAsFixed(1),
          style: theme.textTheme.displaySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        // ▼ Partly rated items take the in-between shape and color.
        RatingBarIndicator.morph(
          rated: MaterialShapes.heart,
          rating: _value,
          itemSize: 40,
        ),
        // ▼ The same value on ten smaller items.
        RatingBarIndicator.morph(
          rated: MaterialShapes.sunny,
          unrated: MaterialShapes.circle,
          rating: _value * 2,
          itemCount: 10,
          itemSize: 20,
          itemSpacing: 4,
          color: theme.colorScheme.tertiary,
        ),
        FilledButton.tonalIcon(
          onPressed: _shuffle,
          icon: const Icon(Icons.shuffle_rounded),
          label: const Text('Shuffle'),
        ),
      ],
    );
  }
}
