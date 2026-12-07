/// Tunes the expressive motion of a single bar: `spatialSpring`,
/// `effectsSpring`, `pressBounce` and `staggerDelay`.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Expressive spring pairs. `spatial` drives the shape morph and the press
/// bounce (may overshoot); `effects` drives the fill and color (never
/// overshoots).
enum _Speed(final SpringDescription spatial, final SpringDescription effects) {
  fast(Springs.expressiveFastSpatial, Springs.expressiveFastEffects),
  normal(Springs.expressiveDefaultSpatial, Springs.expressiveDefaultEffects),
  slow(Springs.expressiveSlowSpatial, Springs.expressiveSlowEffects),
}

class const SpringsLab({super.key}) extends StatefulWidget {
  @override
  State<SpringsLab> createState() => _SpringsLabState();
}

class _SpringsLabState extends State<SpringsLab> {
  _Speed _speed = _Speed.normal;
  bool _pressBounce = true;
  double _staggerMs = 60;
  double _rating = 3;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      spacing: 16,
      children: [
        // ▼ The bar under test.
        RatingBar.morph(
          rated: MaterialShapes.flower,
          rating: _rating,
          itemSize: 44,
          spatialSpring: _speed.spatial,
          effectsSpring: _speed.effects,
          pressBounce: _pressBounce,
          staggerDelay: Duration(milliseconds: _staggerMs.round()),
          onRatingUpdate: (rating) => setState(() => _rating = rating),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _rating = 0),
              child: const Text('Clear'),
            ),
            FilledButton(
              onPressed: () => setState(() => _rating = 5),
              child: const Text('Fill all'),
            ),
          ],
        ),
        SegmentedButton<_Speed>(
          segments: const [
            ButtonSegment(value: _Speed.fast, label: Text('Fast')),
            ButtonSegment(value: _Speed.normal, label: Text('Default')),
            ButtonSegment(value: _Speed.slow, label: Text('Slow')),
          ],
          selected: {_speed},
          onSelectionChanged: (s) => setState(() => _speed = s.single),
        ),
        Row(
          children: [
            Text('Stagger', style: textTheme.labelLarge),
            Expanded(
              child: Slider(
                value: _staggerMs,
                max: 150,
                divisions: 15,
                label: '${_staggerMs.round()} ms',
                onChanged: (v) => setState(() => _staggerMs = v),
              ),
            ),
            SizedBox(
              width: 56,
              child: Text(
                '${_staggerMs.round()} ms',
                style: textTheme.labelMedium,
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Press bounce'),
          value: _pressBounce,
          onChanged: (v) => setState(() => _pressBounce = v),
        ),
      ],
    );
  }
}
