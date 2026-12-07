import 'package:flutter_rating_bar_example/app/app_settings.dart';
import 'package:flutter_rating_bar_example/app/app_theme.dart';
import 'package:flutter_rating_bar_example/gallery/gallery_page.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: owns [AppSettings] and rebuilds the themes when they
/// change.
class const GalleryApp({super.key}) extends StatefulWidget {
  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  final _settings = AppSettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      settings: _settings,
      child: ListenableBuilder(
        listenable: _settings,
        builder: (context, _) => MaterialApp(
          title: 'Flutter Rating Bar',
          debugShowCheckedModeBanner: false,
          themeMode: _settings.themeMode,
          theme: buildAppTheme(
            seed: _settings.seed,
            brightness: Brightness.light,
          ),
          darkTheme: buildAppTheme(
            seed: _settings.seed,
            brightness: Brightness.dark,
          ),
          home: const GalleryPage(),
        ),
      ),
    );
  }
}
