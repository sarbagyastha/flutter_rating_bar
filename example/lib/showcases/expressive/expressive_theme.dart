/// Shows `RatingBarThemeData.expressive(colorScheme)`: one theme that styles
/// every rating widget below it from a `ColorScheme`.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

enum _Palette { primary, tertiary, error }

class const ExpressiveTheme({super.key}) extends StatefulWidget {
  @override
  State<ExpressiveTheme> createState() => _ExpressiveThemeState();
}

class _ExpressiveThemeState extends State<ExpressiveTheme> {
  _Palette _palette = _Palette.tertiary;
  RatingMotionScheme _motion = RatingMotionScheme.expressive;

  @override
  Widget build(BuildContext context) {
    final appScheme = Theme.of(context).colorScheme;

    // A ColorScheme seeded from one of the app's roles.
    final scheme = ColorScheme.fromSeed(
      seedColor: switch (_palette) {
        _Palette.primary => appScheme.primary,
        _Palette.tertiary => appScheme.tertiary,
        _Palette.error => appScheme.error,
      },
      brightness: appScheme.brightness,
    );

    return Column(
      spacing: 16,
      children: [
        // ▼ Everything inside picks up colors and motion from this theme.
        RatingBarTheme(
          data: RatingBarThemeData.expressive(scheme, motionScheme: _motion),
          child: Column(
            spacing: 12,
            children: [
              RatingBar.icon(
                Icons.star_rounded,
                initialRating: 4,
                onRatingUpdate: (_) {},
              ),
              RatingBar.morph(
                rated: MaterialShapes.softBurst,
                initialRating: 3,
                itemSize: 32,
                onRatingUpdate: (_) {},
              ),
              const RatingBarIndicator.shape(
                StarBorder(innerRadiusRatio: 0.45, pointRounding: 0.3),
                rating: 3.6,
                itemSize: 24,
              ),
            ],
          ),
        ),
        SegmentedButton<_Palette>(
          segments: [
            for (final p in _Palette.values)
              ButtonSegment(value: p, label: Text(p.name)),
          ],
          selected: {_palette},
          onSelectionChanged: (s) => setState(() => _palette = s.single),
        ),
        SegmentedButton<RatingMotionScheme>(
          segments: [
            for (final m in RatingMotionScheme.values)
              ButtonSegment(value: m, label: Text(m.name)),
          ],
          selected: {_motion},
          onSelectionChanged: (s) => setState(() => _motion = s.single),
        ),
      ],
    );
  }
}
