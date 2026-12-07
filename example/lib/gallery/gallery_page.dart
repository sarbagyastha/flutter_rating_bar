import 'package:flutter_rating_bar_example/gallery/catalog.dart';
import 'package:flutter_rating_bar_example/gallery/section_view.dart';
import 'package:flutter_rating_bar_example/widgets/theme_controls.dart';
import 'package:material_ui/material_ui.dart';

/// The adaptive shell: a navigation rail on wide windows and a navigation bar
/// on narrow ones, with one destination per [gallerySections] entry.
class const GalleryPage({super.key}) extends StatefulWidget {
  /// Windows at least this wide use a navigation rail.
  static const railBreakpoint = 840.0;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= GalleryPage.railBreakpoint;
    final section = gallerySections[_index];
    final body = SectionView(key: ValueKey(section.label), section: section);

    return Scaffold(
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
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  labelType: width >= 1240
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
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
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
              destinations: [
                for (final s in gallerySections)
                  NavigationDestination(
                    icon: Icon(s.icon),
                    selectedIcon: Icon(s.selectedIcon),
                    label: s.label,
                  ),
              ],
            ),
    );
  }
}

class const _AppTitle() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: ShapeDecoration(
            color: colorScheme.primaryContainer,
            shape: const StarBorder(
              innerRadiusRatio: 0.6,
              pointRounding: 0.5,
              points: 8,
            ),
          ),
          child: Icon(
            Icons.star_rounded,
            size: 18,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        const Flexible(
          child: Text('Flutter Rating Bar', overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
