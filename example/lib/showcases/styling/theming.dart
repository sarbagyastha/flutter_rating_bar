/// Shows `RatingBarTheme`: defaults for every rating widget in a subtree.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const Theming({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // ▼ Widget parameters still win; anything left unset comes from here,
    //   then from the ThemeData extension (see app_theme.dart).
    return RatingBarTheme(
      data: RatingBarThemeData(
        ratedColor: colorScheme.tertiary,
        unratedColor: colorScheme.tertiaryContainer,
        itemSize: 28,
        itemSpacing: 6,
      ),
      child: Column(
        spacing: 16,
        children: [
          RatingBar.icon(
            Icons.bolt_rounded,
            initialRating: 3,
            onRatingUpdate: (_) {},
          ),
          RatingBar.shape(
            const StarBorder(innerRadiusRatio: 0.45, pointRounding: 0.3),
            initialRating: 4,
            onRatingUpdate: (_) {},
          ),
          const RatingBarIndicator.icon(Icons.circle, rating: 2.5),
        ],
      ),
    );
  }
}
