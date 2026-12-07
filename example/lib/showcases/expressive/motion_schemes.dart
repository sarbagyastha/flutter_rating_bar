/// Compares the two `RatingMotionScheme`s on the same rating.
library;

import 'dart:math' as math;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/widgets/value_badge.dart';
import 'package:material_ui/material_ui.dart';

class const MotionSchemes({super.key}) extends StatefulWidget {
  @override
  State<MotionSchemes> createState() => _MotionSchemesState();
}

class _MotionSchemesState extends State<MotionSchemes> {
  final _random = math.Random();
  double _rating = 2;

  void _update(double rating) => setState(() => _rating = rating);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      spacing: 16,
      children: [
        for (final scheme in RatingMotionScheme.values)
          Column(
            spacing: 4,
            children: [
              Text(
                'RatingMotionScheme.${scheme.name}',
                style: textTheme.labelLarge,
              ),
              RatingBar.morph(
                rated: MaterialShapes.cookie9Sided,
                motionScheme: scheme,
                rating: _rating,
                itemSize: 40,
                onRatingUpdate: _update,
              ),
            ],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 12,
          children: [
            ValueBadge(value: _rating, fractionDigits: 0),
            FilledButton.tonalIcon(
              onPressed: () => _update(1 + _random.nextInt(5).toDouble()),
              icon: const Icon(Icons.shuffle_rounded),
              label: const Text('Random'),
            ),
          ],
        ),
      ],
    );
  }
}
