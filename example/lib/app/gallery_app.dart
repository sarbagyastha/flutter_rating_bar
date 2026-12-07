import 'package:flutter_rating_bar_example/app/app_settings.dart';
import 'package:flutter_rating_bar_example/app/app_theme.dart';
import 'package:flutter_rating_bar_example/app/gallery_router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: owns [AppSettings] and the router, and rebuilds the
/// themes when the settings change.
class const GalleryApp({
  super.key,

  /// The path to open at start, such as `/basics`. Defaults to the browser's
  /// URL on the web, and to the first section elsewhere.
  final String? initialLocation,
}) extends StatefulWidget {
  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  final _settings = AppSettings();
  late final GoRouter _router = buildGalleryRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      settings: _settings,
      child: ListenableBuilder(
        listenable: _settings,
        builder: (context, _) => MaterialApp.router(
          title: 'Flutter Rating Bar',
          debugShowCheckedModeBanner: false,
          themeMode: _settings.themeMode,
          theme: buildAppTheme(seed: _settings.seed, brightness: .light),
          darkTheme: buildAppTheme(seed: _settings.seed, brightness: .dark),
          routerConfig: _router,
        ),
      ),
    );
  }
}
