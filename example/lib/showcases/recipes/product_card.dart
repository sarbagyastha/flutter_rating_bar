/// A product tile with a compact `RatingBarIndicator` that opens a
/// `RatingSummary` in a bottom sheet.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const ProductCard({super.key}) extends StatelessWidget {
  static const _counts = {5: 2104, 4: 512, 3: 160, 2: 48, 1: 83};

  void _showReviews(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: RatingSummary(counts: _counts),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Card.outlined(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showReviews(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image placeholder.
              Container(
                height: 140,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primaryContainer,
                      colorScheme.tertiaryContainer,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.headphones_rounded,
                    size: 72,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(
                      'Aurora Wireless Headphones',
                      style: theme.textTheme.titleMedium,
                    ),
                    // ▼ A small indicator and the review count.
                    Row(
                      spacing: 6,
                      children: [
                        const RatingBarIndicator.icon(
                          Icons.star_rounded,
                          rating: 4.6,
                          itemSize: 18,
                          color: Colors.amber,
                        ),
                        Text('4.6', style: theme.textTheme.labelLarge),
                        Text(
                          '(2,907)',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          r'$129',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => _showReviews(context),
                          child: const Text('See reviews'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
