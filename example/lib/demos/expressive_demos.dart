import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/settings.dart';
import 'package:flutter_rating_bar_example/widgets/demo_card.dart';
import 'package:material_ui/material_ui.dart';

const _shapes = <String, RoundedPolygon Function()>{
  'Sunny': _sunny,
  'Heart': _heart,
  'Cookie': _cookie,
  'Flower': _flower,
};

RoundedPolygon _sunny() => MaterialShapes.sunny;
RoundedPolygon _heart() => MaterialShapes.heart;
RoundedPolygon _cookie() => MaterialShapes.cookie9Sided;
RoundedPolygon _flower() => MaterialShapes.flower;

/// Picks a [RatingMotionScheme] with a segmented button.
class const _SchemePicker({
  required final RatingMotionScheme value,
  required final ValueChanged<RatingMotionScheme> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SegmentedButton<RatingMotionScheme>(
    segments: const [
      ButtonSegment(
        value: RatingMotionScheme.standard,
        label: Text('Standard'),
      ),
      ButtonSegment(
        value: RatingMotionScheme.expressive,
        label: Text('Expressive'),
      ),
    ],
    selected: {value},
    onSelectionChanged: (selection) => onChanged(selection.single),
  );
}

/// `RatingBar.morph`: Material 3 Expressive shapes that morph as they fill.
class const MorphDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<MorphDemo> createState() => _MorphDemoState();
}

class _MorphDemoState extends State<MorphDemo> {
  double _rating = 3;
  String _shape = 'Sunny';
  RatingMotionScheme _scheme = RatingMotionScheme.expressive;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'M3 Expressive: shape morph',
      description:
          'RatingBar.morph morphs MaterialShapes from a circle to the rated '
          'shape on a spring. Tap, drag or use the arrow keys; press and '
          'hold to see the bounce.',
      footer: Column(
        children: [
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final name in _shapes.keys)
                ChoiceChip(
                  label: Text(name),
                  selected: _shape == name,
                  onSelected: (_) => setState(() => _shape = name),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _SchemePicker(
            value: _scheme,
            onChanged: (value) => setState(() => _scheme = value),
          ),
          const SizedBox(height: 12),
          ValueChip(label: 'Rating: $_rating'),
        ],
      ),
      child: RatingBar.morph(
        rated: _shapes[_shape]!(),
        motionScheme: _scheme,
        initialRating: _rating,
        itemCount: settings.itemCount,
        itemSize: settings.itemSize,
        itemSpacing: 4,
        direction: settings.direction,
        allowHalfRating: settings.allowHalfRating,
        onRatingUpdate: (rating) => setState(() => _rating = rating),
      ),
    );
  }
}

/// The same icon bar with the standard and the expressive motion scheme.
class const MotionSchemeDemo({required final DemoSettings settings, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget bar(RatingMotionScheme scheme) => Column(
      children: [
        Text(scheme.name, style: textTheme.labelLarge),
        const SizedBox(height: 4),
        RatingBar.icon(
          settings.icon,
          motionScheme: scheme,
          initialRating: 2,
          itemCount: settings.itemCount,
          itemSize: settings.itemSize * 0.8,
          direction: settings.direction,
          allowHalfRating: settings.allowHalfRating,
          glowStyle: const RatingGlow(
            showOn: {
              RatingGlowTrigger.drag,
              RatingGlowTrigger.press,
              RatingGlowTrigger.hover,
            },
          ),
          onRatingUpdate: (_) {},
        ),
      ],
    );

    return DemoCard(
      title: 'M3 Expressive: motion schemes',
      description:
          'Springs from material_ui drive the fill, the press bounce and '
          'the glow, and items cascade 30ms apart. Jump from 1 to 5 to '
          'compare.',
      child: Column(
        children: [
          bar(RatingMotionScheme.standard),
          const SizedBox(height: 16),
          bar(RatingMotionScheme.expressive),
        ],
      ),
    );
  }
}

/// A morphing indicator and `RatingBarThemeData.expressive`.
class const ExpressiveThemeDemo({super.key}) extends StatefulWidget {
  @override
  State<ExpressiveThemeDemo> createState() => _ExpressiveThemeDemoState();
}

class _ExpressiveThemeDemoState extends State<ExpressiveThemeDemo> {
  double _rating = 3.5;
  bool _expressive = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DemoCard(
      title: 'M3 Expressive: theme',
      description:
          'RatingBarThemeData.expressive(colorScheme) gives every bar below '
          'ColorScheme colors and springs. A partly rated item takes the '
          'in-between shape.',
      footer: Column(
        children: [
          Slider(
            value: _rating,
            max: 5,
            divisions: 20,
            label: _rating.toStringAsFixed(2),
            onChanged: (value) => setState(() => _rating = value),
          ),
          SwitchListTile(
            title: const Text('Expressive theme'),
            value: _expressive,
            onChanged: (value) => setState(() => _expressive = value),
          ),
        ],
      ),
      child: RatingBarTheme(
        data: _expressive
            ? RatingBarThemeData.expressive(scheme)
            : const RatingBarThemeData(),
        child: Column(
          children: [
            RatingBarIndicator.morph(
              rated: MaterialShapes.heart,
              unrated: MaterialShapes.cookie9Sided,
              rating: _rating,
              itemSize: 36,
              itemSpacing: 4,
            ),
            const SizedBox(height: 12),
            RatingBarIndicator.icon(
              Icons.star_rounded,
              rating: _rating,
              itemSize: 36,
            ),
          ],
        ),
      ),
    );
  }
}
