import 'package:material_ui/material_ui.dart';

/// One card in the gallery: a single feature, in a single file.
class const Showcase({
  /// The card title.
  required final String title,

  /// One sentence about what the demo shows.
  required final String description,

  /// Path of the demo's source file, relative to `lib/`.
  ///
  /// Shown on the card and loaded by the "View code" sheet.
  required final String sourcePath,

  /// Builds the live demo, usually a constructor tear-off such as
  /// `HeroMorph.new`.
  required final Widget Function() builder,

  /// Whether the card spans the full width of the section.
  final bool wide = false,
});

/// A destination in the navigation: a group of related showcases.
class const GallerySection({
  required final String label,
  required final IconData icon,
  required final IconData selectedIcon,
  required final String headline,
  required final String description,
  required final List<Showcase> showcases,
}) {
  /// The section's browser path, such as `/basics`.
  ///
  /// The README links its screenshots here, so keep these stable.
  String get path => '/${label.toLowerCase()}';
}
