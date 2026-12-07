import 'package:flutter_rating_bar_example/app/gallery_app.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

/// Entry point of the flutter_rating_bar gallery.
///
/// Looking for a specific feature? Every card in the app shows the path of
/// its source file, and `lib/gallery/catalog.dart` lists them all.
void main() {
  // Clean browser paths such as /basics instead of /#/basics.
  usePathUrlStrategy();
  runApp(const GalleryApp());
}
