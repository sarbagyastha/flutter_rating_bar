import 'package:flutter_rating_bar_example/gallery/catalog.dart';
import 'package:flutter_rating_bar_example/gallery/gallery_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the gallery's router: one browser path per [gallerySections] entry,
/// such as `/basics` or `/recipes`.
///
/// `/` and unknown paths go to the first section.
GoRouter buildGalleryRouter({String? initialLocation}) {
  final home = gallerySections.first.path;
  int indexOf(String? slug) =>
      gallerySections.indexWhere((s) => s.path == '/$slug');

  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) =>
        indexOf(state.pathParameters['section']) < 0 ? home : null,
    routes: [
      GoRoute(
        path: '/:section',
        pageBuilder: (context, state) => NoTransitionPage(
          // One key for every section, so switching sections updates the
          // page in place instead of pushing a new one.
          key: const ValueKey('gallery'),
          child: GalleryPage(
            sectionIndex: indexOf(state.pathParameters['section']),
          ),
        ),
      ),
    ],
  );
}
