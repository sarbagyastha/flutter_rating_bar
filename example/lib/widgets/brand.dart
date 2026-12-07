import 'package:flutter_rating_bar_example/widgets/fade_switcher.dart';
import 'package:material_ui/material_ui.dart';

/// The package logo, from `assets/brand/frb-logo.png`, as a rounded tile.
class const BrandLogo({final double size = 32, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: .circular(size * 0.28),
      child: Image.asset(
        'assets/brand/frb-logo.png',
        width: size,
        height: size,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
        semanticLabel: 'flutter_rating_bar logo',
      ),
    );
  }
}

/// The package banner, in its light or dark variant to match the theme.
class const BrandBanner({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == .dark;

    return DecoratedBox(
      position: .foreground,
      decoration: BoxDecoration(
        borderRadius: .circular(28),
        border: .all(color: theme.colorScheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: .circular(28),
        child: AspectRatio(
          aspectRatio: 4, // The banners are 1600 × 400.
          child: FadeSwitcher(
            value: dark,
            duration: const Duration(milliseconds: 300),
            child: Image.asset(
              dark
                  ? 'assets/brand/frb-banner-dark.png'
                  : 'assets/brand/frb-banner-light.png',
              fit: BoxFit.cover,
              semanticLabel:
                  'flutter_rating_bar: Customizable Ratings. Any Fraction. '
                  'Every Platform.',
            ),
          ),
        ),
      ),
    );
  }
}
