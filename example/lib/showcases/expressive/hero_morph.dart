/// Shows `RatingBar.morph`: each item morphs from an unrated to a rated
/// `MaterialShapes` shape as it fills.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const HeroMorph({super.key}) extends StatefulWidget {
  @override
  State<HeroMorph> createState() => _HeroMorphState();
}

class _HeroMorphState extends State<HeroMorph> {
  static final _ratedShapes = <String, RoundedPolygon>{
    'Sunny': MaterialShapes.sunny,
    'Heart': MaterialShapes.heart,
    'Flower': MaterialShapes.flower,
    'Clover': MaterialShapes.clover4Leaf,
    'Cookie': MaterialShapes.cookie7Sided,
    'Burst': MaterialShapes.softBurst,
    'Gem': MaterialShapes.gem,
    'Puffy': MaterialShapes.puffy,
  };

  static final _unratedShapes = <String, RoundedPolygon>{
    'Circle': MaterialShapes.circle,
    'Square': MaterialShapes.square,
    'Diamond': MaterialShapes.diamond,
  };

  double _rating = 3.5;
  String _rated = 'Sunny';
  String _unrated = 'Circle';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      spacing: 24,
      children: [
        // The rating itself, in large type.
        Column(
          children: [
            Text(
              _rating.toStringAsFixed(1),
              style: theme.textTheme.displayLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              'out of 5',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),

        // ▼ The rating bar. Colors and springs come from the
        //   RatingBarThemeData.expressive extension in app_theme.dart.
        RatingBar.morph(
          rated: _ratedShapes[_rated]!,
          unrated: _unratedShapes[_unrated],
          rating: _rating,
          allowHalfRating: true,
          itemSize: 56,
          itemSpacing: 8,
          onRatingUpdate: (rating) => setState(() => _rating = rating),
        ),

        // Rated shape picker; each chip previews its shape.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(key: name, value: shape)
                in _ratedShapes.entries)
              ChoiceChip(
                avatar: RatingBarIndicator.morph(
                  rated: shape,
                  rating: 1,
                  itemCount: 1,
                  itemSize: 18,
                ),
                label: Text(name),
                selected: _rated == name,
                onSelected: (_) => setState(() => _rated = name),
              ),
          ],
        ),

        // Unrated shape picker.
        SegmentedButton<String>(
          segments: [
            for (final name in _unratedShapes.keys)
              ButtonSegment(value: name, label: Text(name)),
          ],
          selected: {_unrated},
          onSelectionChanged: (selection) =>
              setState(() => _unrated = selection.single),
        ),
      ],
    );
  }
}
