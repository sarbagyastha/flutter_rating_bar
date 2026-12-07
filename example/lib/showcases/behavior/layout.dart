/// Shows layout options: `direction`, `textDirection`, `itemCount`,
/// `itemSpacing` and `runSpacing`.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const LayoutShowcase({super.key}) extends StatefulWidget {
  @override
  State<LayoutShowcase> createState() => _LayoutShowcaseState();
}

class _LayoutShowcaseState extends State<LayoutShowcase> {
  Axis _direction = Axis.horizontal;
  bool _rtl = false;
  double _count = 5;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      spacing: 16,
      children: [
        // ▼ Items wrap onto new runs when they do not fit.
        RatingBar.icon(
          Icons.star_half_rounded,
          direction: _direction,
          textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
          itemCount: _count.round(),
          initialRating: 3.5,
          allowHalfRating: true,
          itemSize: 32,
          itemSpacing: 4,
          runSpacing: 4,
          onRatingUpdate: (_) {},
        ),
        SegmentedButton<Axis>(
          segments: const [
            ButtonSegment(value: Axis.horizontal, label: Text('Horizontal')),
            ButtonSegment(value: Axis.vertical, label: Text('Vertical')),
          ],
          selected: {_direction},
          onSelectionChanged: (s) => setState(() => _direction = s.single),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Right-to-left'),
          value: _rtl,
          onChanged: (v) => setState(() => _rtl = v),
        ),
        Row(
          children: [
            Text('itemCount', style: textTheme.labelLarge),
            Expanded(
              child: Slider(
                value: _count,
                min: 3,
                max: 12,
                divisions: 9,
                label: '${_count.round()}',
                onChanged: (v) => setState(() => _count = v),
              ),
            ),
            Text('${_count.round()}', style: textTheme.labelLarge),
          ],
        ),
      ],
    );
  }
}
