/// Shows classic motion: without a `motionScheme`, fills animate with
/// `animationDuration` and `animationCurve` instead of springs.
library;

import 'dart:math' as math;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const ClassicMotion({super.key}) extends StatefulWidget {
  @override
  State<ClassicMotion> createState() => _ClassicMotionState();
}

class _ClassicMotionState extends State<ClassicMotion> {
  static const _curves = <String, Curve>{
    'easeOut': Curves.easeOutCubic,
    'elastic': Curves.elasticOut,
    'bounce': Curves.bounceOut,
  };

  final _random = math.Random(3);
  String _curve = 'easeOut';
  double _rating = 2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // ▼ This app turns on expressive motion through a ThemeData extension
    //   (app_theme.dart). Removing the extension restores classic motion.
    return Theme(
      data: theme.copyWith(extensions: const []),
      child: Column(
        spacing: 16,
        children: [
          RatingBar.icon(
            Icons.star_rounded,
            color: Colors.amber,
            rating: _rating,
            itemSize: 44,
            animationDuration: const Duration(milliseconds: 700),
            animationCurve: _curves[_curve],
            onRatingUpdate: (rating) => setState(() => _rating = rating),
          ),
          FilledButton.tonalIcon(
            onPressed: () =>
                setState(() => _rating = 1 + _random.nextInt(5).toDouble()),
            icon: const Icon(Icons.shuffle_rounded),
            label: const Text('Random'),
          ),
          SegmentedButton<String>(
            segments: [
              for (final name in _curves.keys)
                ButtonSegment(value: name, label: Text(name)),
            ],
            selected: {_curve},
            onSelectionChanged: (s) => setState(() => _curve = s.single),
          ),
        ],
      ),
    );
  }
}
