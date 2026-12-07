/// Shows `RatingBarIndicator`: a read-only display of any fractional value.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const Indicator({super.key}) extends StatefulWidget {
  @override
  State<Indicator> createState() => _IndicatorState();
}

class _IndicatorState extends State<Indicator> {
  double _value = 3.7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      spacing: 14,
      children: [
        Text(
          _value.toStringAsFixed(2),
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        // ▼ Icon.
        RatingBarIndicator.icon(
          Icons.star_rounded,
          rating: _value,
          color: Colors.amber,
          itemSize: 40,
        ),
        // ▼ Shape.
        RatingBarIndicator.shape(
          const StarBorder(innerRadiusRatio: 0.45, pointRounding: 0.3),
          rating: _value,
          itemSize: 28,
        ),
        // ▼ Any widget, through itemBuilder.
        RatingBarIndicator(
          itemBuilder: (context, index) =>
              const Icon(Icons.favorite_rounded, color: Colors.pink),
          rating: _value,
          itemSize: 24,
        ),
        Slider(
          value: _value,
          max: 5,
          onChanged: (v) => setState(() => _value = v),
        ),
      ],
    );
  }
}
