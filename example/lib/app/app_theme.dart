import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the gallery theme from a seed color.
///
/// The interesting line is the `extensions` entry: registering
/// [RatingBarThemeData.expressive] once turns on Material 3 Expressive
/// motion (springs, press bounce, staggered cascade) and `ColorScheme`
/// colors for every rating widget in the app.
ThemeData buildAppTheme({required Color seed, required Brightness brightness}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
  );

  return ThemeData(
    colorScheme: colorScheme,
    extensions: [RatingBarThemeData.expressive(colorScheme)],
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    chipTheme: const ChipThemeData(showCheckmark: false),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(visualDensity: VisualDensity.compact),
    ),
  );
}
