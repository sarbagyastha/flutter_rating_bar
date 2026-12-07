/// Pairs of `MaterialShapes` used as the `unrated` and `rated` shapes of
/// `RatingBar.morph`.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const MorphPairs({super.key}) extends StatelessWidget {
  static final _pairs = <(String, RoundedPolygon, RoundedPolygon)>[
    ('circle → heart', MaterialShapes.circle, MaterialShapes.heart),
    ('square → cookie', MaterialShapes.square, MaterialShapes.cookie4Sided),
    ('diamond → gem', MaterialShapes.diamond, MaterialShapes.gem),
    ('pentagon → flower', MaterialShapes.pentagon, MaterialShapes.flower),
    ('circle → clover', MaterialShapes.circle, MaterialShapes.clover8Leaf),
    ('puffy → boom', MaterialShapes.puffy, MaterialShapes.softBoom),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      spacing: 12,
      children: [
        for (final (label, unrated, rated) in _pairs)
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              // ▼ One pair: unrated morphs into rated as the item fills.
              RatingBar.morph(
                unrated: unrated,
                rated: rated,
                initialRating: 2,
                itemCount: 3,
                itemSize: 32,
                onRatingUpdate: (_) {},
              ),
            ],
          ),
      ],
    );
  }
}
