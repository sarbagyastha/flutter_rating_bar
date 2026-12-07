/// Shows `RatingUnratedStyle`: how the unrated part of an item is drawn.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const UnratedStyles({super.key}) extends StatefulWidget {
  @override
  State<UnratedStyles> createState() => _UnratedStylesState();
}

class _UnratedStylesState extends State<UnratedStyles> {
  static const _emoji = ['🍕', '🍔', '🌮', '🍣', '🍰'];

  RatingUnratedStyle _style = RatingUnratedStyle.grayscale;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 20,
      children: [
        // ▼ Multi-color items: grayscale keeps their shading.
        RatingBar.builder(
          itemBuilder: (context, index) => FittedBox(
            child: Text(_emoji[index], style: const TextStyle(fontSize: 64)),
          ),
          unratedStyle: _style,
          unratedOpacity: 0.3,
          initialRating: 3,
          itemSize: 44,
          itemSpacing: 4,
          onRatingUpdate: (_) {},
        ),
        // ▼ Single-color items work with every style too.
        RatingBar.icon(
          Icons.local_fire_department_rounded,
          color: Colors.deepOrange,
          unratedStyle: _style,
          unratedOpacity: 0.3,
          initialRating: 3,
          itemSize: 40,
          onRatingUpdate: (_) {},
        ),
        SegmentedButton<RatingUnratedStyle>(
          segments: [
            for (final style in RatingUnratedStyle.values)
              ButtonSegment(value: style, label: Text(style.name)),
          ],
          selected: {_style},
          onSelectionChanged: (s) => setState(() => _style = s.single),
        ),
      ],
    );
  }
}
