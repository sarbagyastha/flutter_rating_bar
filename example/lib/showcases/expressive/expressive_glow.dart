/// Shows `RatingGlow`: a glow behind the rated items while the user
/// interacts, following each shape's outline.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const ExpressiveGlow({super.key}) extends StatefulWidget {
  @override
  State<ExpressiveGlow> createState() => _ExpressiveGlowState();
}

class _ExpressiveGlowState extends State<ExpressiveGlow> {
  Set<RatingGlowTrigger> _triggers = {
    RatingGlowTrigger.drag,
    RatingGlowTrigger.press,
    RatingGlowTrigger.hover,
  };
  double _blur = 14;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      spacing: 16,
      children: [
        // ▼ The glow color defaults to the rated color.
        RatingBar.morph(
          rated: MaterialShapes.softBurst,
          initialRating: 3,
          itemSize: 48,
          itemSpacing: 6,
          glowStyle: RatingGlow(
            radius: 4,
            blurRadius: _blur,
            opacity: 0.4,
            showOn: _triggers,
          ),
          onRatingUpdate: (_) {},
        ),
        Text('Glow while…', style: textTheme.labelLarge),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final trigger in RatingGlowTrigger.values)
              FilterChip(
                label: Text(trigger.name),
                selected: _triggers.contains(trigger),
                onSelected: (on) => setState(
                  () => _triggers = on
                      ? {..._triggers, trigger}
                      : ({..._triggers}..remove(trigger)),
                ),
              ),
          ],
        ),
        Row(
          children: [
            Text('Blur', style: textTheme.labelLarge),
            Expanded(
              child: Slider(
                value: _blur,
                max: 30,
                onChanged: (v) => setState(() => _blur = v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
