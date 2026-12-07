import 'package:flutter_rating_bar_example/gallery/catalog.dart';
import 'package:flutter_rating_bar_example/gallery/section_view.dart';
import 'package:flutter_rating_bar_example/widgets/brand.dart';
import 'package:flutter_rating_bar_example/widgets/theme_controls.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The adaptive shell: a navigation rail on wide windows and a navigation bar
/// on narrow ones, with one destination per [gallerySections] entry.
///
/// Each section has its own browser path (see `buildGalleryRouter`); picking a
/// destination navigates to it.
class const GalleryPage({
  super.key,

  /// Index of the section to show, in [gallerySections].
  final int sectionIndex = 0,
}) extends StatelessWidget {
  /// Windows at least this wide use a navigation rail.
  static const railBreakpoint = 840.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= railBreakpoint;
    final index = sectionIndex;
    final section = gallerySections[index];
    void select(int index) =>
        GoRouter.maybeOf(context)?.go(gallerySections[index].path);
    final body = SectionView(
      key: ValueKey(section.label),
      section: section,
      // The package banner greets users on the first section only.
      leading: index == 0 ? const BrandBanner() : null,
    );

    return Title(
      title: '${section.label} · Flutter Rating Bar',
      color: ColorScheme.of(context).primary,
      child: Scaffold(
        appBar: AppBar(
          title: const _AppTitle(),
          actions: const [ThemeControls(), SizedBox(width: 8)],
        ),
        body: useRail
            ? Row(
                children: [
                  NavigationRail(
                    extended: width >= 1240,
                    minExtendedWidth: 200,
                    selectedIndex: index,
                    onDestinationSelected: select,
                    labelType: width >= 1240 ? .none : .all,
                    groupAlignment: -0.9,
                    destinations: [
                      for (final s in gallerySections)
                        NavigationRailDestination(
                          icon: Icon(s.icon),
                          selectedIcon: Icon(s.selectedIcon),
                          label: Text(s.label),
                        ),
                    ],
                  ),
                  Expanded(child: body),
                ],
              )
            : body,
        bottomNavigationBar: useRail
            ? null
            : NavigationBar(
                selectedIndex: index,
                onDestinationSelected: select,
                labelBehavior: .onlyShowSelected,
                destinations: [
                  for (final s in gallerySections)
                    NavigationDestination(
                      icon: Icon(s.icon),
                      selectedIcon: Icon(s.selectedIcon),
                      label: s.label,
                    ),
                ],
              ),
      ),
    );
  }
}

class const _AppTitle() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: .min,
      children: [
        BrandLogo(),
        SizedBox(width: 12),
        Flexible(child: Text('Flutter Rating Bar', overflow: .ellipsis)),
      ],
    );
  }
}
