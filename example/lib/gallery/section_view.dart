import 'dart:math' as math;

import 'package:flutter_rating_bar_example/gallery/showcase.dart';
import 'package:flutter_rating_bar_example/widgets/showcase_card.dart';
import 'package:material_ui/material_ui.dart';

/// One section of the gallery: a header followed by its showcase cards in a
/// responsive masonry layout (one column on phones, up to three on desktop).
class const SectionView({
  required final GallerySection section,

  /// Optional widget shown above the section header.
  final Widget? leading,
  super.key,
}) extends StatelessWidget {
  static const _maxWidth = 1400.0;
  static const _gap = 16.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, _maxWidth);
        final padding = width < 600 ? 16.0 : 24.0;
        final contentWidth = width - padding * 2;
        final columns = contentWidth >= 1100
            ? 3
            : contentWidth >= 680
            ? 2
            : 1;

        final wide = [
          for (final s in section.showcases)
            if (s.wide) s,
        ];
        final regular = [
          for (final s in section.showcases)
            if (!s.wide) s,
        ];

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: padding),
          child: Center(
            child: SizedBox(
              width: width,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (leading case final leading?) ...[
                      leading,
                      const SizedBox(height: 32),
                    ],
                    _SectionHeader(section: section),
                    const SizedBox(height: 24),
                    for (final showcase in wide) ...[
                      ShowcaseCard(showcase: showcase),
                      const SizedBox(height: _gap),
                    ],
                    _Masonry(
                      columns: columns,
                      gap: _gap,
                      children: [
                        for (final showcase in regular)
                          ShowcaseCard(showcase: showcase),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class const _SectionHeader({required final GallerySection section})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.headline,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            section.description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Distributes [children] over [columns] columns, in reading order.
class const _Masonry({
  required final int columns,
  required final double gap,
  required final List<Widget> children,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var column = 0; column < columns; column++) ...[
          if (column > 0) SizedBox(width: gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = column; i < children.length; i += columns) ...[
                  children[i],
                  SizedBox(height: gap),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
