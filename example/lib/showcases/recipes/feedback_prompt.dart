/// A feedback prompt: a labeled morphing bar, then a follow-up question that
/// depends on the answer.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const FeedbackPrompt({super.key}) extends StatefulWidget {
  @override
  State<FeedbackPrompt> createState() => _FeedbackPromptState();
}

class _FeedbackPromptState extends State<FeedbackPrompt> {
  static const _labels = ['Awful', 'Poor', 'Okay', 'Good', 'Loved it'];
  static const _praise = ['Fast', 'Friendly', 'Well packed', 'On time'];
  static const _issues = ['Late', 'Damaged', 'Wrong item', 'Rude'];

  double _rating = 0;
  final _tags = <String>{};
  bool _sent = false;

  void _rate(double rating) => setState(() {
    _rating = rating;
    _tags.clear();
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_sent) {
      return Column(
        spacing: 12,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 48,
            color: theme.colorScheme.primary,
          ),
          Text('Thanks for the feedback!', style: theme.textTheme.titleMedium),
          TextButton(
            onPressed: () => setState(() {
              _sent = false;
              _rating = 0;
              _tags.clear();
            }),
            child: const Text('Start over'),
          ),
        ],
      );
    }

    final tags = _rating >= 4 ? _praise : _issues;

    return Column(
      spacing: 12,
      children: [
        Text('How was your delivery?', style: theme.textTheme.titleMedium),
        // ▼ The bar.
        RatingBar.morph(
          rated: MaterialShapes.heart,
          rating: _rating,
          itemSize: 44,
          itemSpacing: 6,
          itemLabelBuilder: (index) => _labels[index],
          onRatingUpdate: _rate,
        ),
        Text(
          _rating == 0 ? ' ' : _labels[_rating.toInt() - 1],
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        // ▼ The follow-up appears once there is a rating.
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          child: _rating == 0
              ? const SizedBox(width: double.infinity)
              : Column(
                  spacing: 12,
                  children: [
                    Text(
                      _rating >= 4 ? 'What went well?' : 'What went wrong?',
                      style: theme.textTheme.bodyMedium,
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in tags)
                          FilterChip(
                            label: Text(tag),
                            selected: _tags.contains(tag),
                            onSelected: (on) => setState(
                              () => on ? _tags.add(tag) : _tags.remove(tag),
                            ),
                          ),
                      ],
                    ),
                    FilledButton(
                      onPressed: () => setState(() => _sent = true),
                      child: const Text('Send feedback'),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
