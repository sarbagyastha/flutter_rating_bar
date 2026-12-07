import 'dart:math' as math;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/settings.dart';
import 'package:flutter_rating_bar_example/widgets/demo_card.dart';
import 'package:material_ui/material_ui.dart';

/// `RatingBarIndicator` driven by a slider, with any fraction.
class const IndicatorDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<IndicatorDemo> createState() => _IndicatorDemoState();
}

class _IndicatorDemoState extends State<IndicatorDemo> {
  double _rating = 3.3;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'Indicator',
      description: 'RatingBarIndicator displays any fraction, animated.',
      footer: Column(
        children: [
          Slider(
            value: _rating.clamp(0, settings.itemCount).toDouble(),
            max: settings.itemCount.toDouble(),
            onChanged: (value) => setState(() => _rating = value),
          ),
          ValueChip(label: 'Rating: ${_rating.toStringAsFixed(2)}'),
        ],
      ),
      child: RatingBarIndicator.icon(
        settings.icon,
        rating: _rating,
        itemCount: settings.itemCount,
        itemSize: settings.itemSize,
        direction: settings.direction,
        unratedStyle: settings.unratedStyle,
        semanticLabel: 'Indicator demo',
      ),
    );
  }
}

/// A long indicator that scrolls.
class const ScrollableIndicatorDemo({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const DemoCard(
    title: 'Scrollable indicator',
    description: '20 items with BouncingScrollPhysics.',
    footer: ValueChip(label: 'Rating: 8.2 of 20'),
    child: RatingBarIndicator.icon(
      Icons.star_rounded,
      rating: 8.2,
      itemCount: 20,
      itemSize: 32,
      physics: BouncingScrollPhysics(),
    ),
  );
}

/// An app-store-style `RatingSummary`.
class const SummaryDemo({super.key}) extends StatefulWidget {
  @override
  State<SummaryDemo> createState() => _SummaryDemoState();
}

class _SummaryDemoState extends State<SummaryDemo> {
  final _random = math.Random();
  Map<int, int> _counts = const {5: 812, 4: 240, 3: 80, 2: 30, 1: 42};

  void _randomize() => setState(
    () => _counts = {
      for (var stars = 1; stars <= 5; stars++)
        stars: _random.nextInt(1000 * stars),
    },
  );

  @override
  Widget build(BuildContext context) => DemoCard(
    title: 'Summary',
    description: 'RatingSummary shows the average and a histogram.',
    footer: OutlinedButton.icon(
      onPressed: _randomize,
      icon: const Icon(Icons.shuffle_rounded),
      label: const Text('Randomize'),
    ),
    child: RatingSummary(counts: _counts),
  );
}
