import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/settings.dart';
import 'package:flutter_rating_bar_example/widgets/demo_card.dart';
import 'package:material_ui/material_ui.dart';

/// `RatingBar.builder` with any widget, a minimum rating and live updates.
class const BuilderDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<BuilderDemo> createState() => _BuilderDemoState();
}

class _BuilderDemoState extends State<BuilderDemo> {
  double _rating = 3;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'Builder',
      description:
          'Any widget per item, minRating: 1, reportWhileDragging. '
          'Drag across the items.',
      footer: ValueChip(label: 'Rating: $_rating'),
      child: RatingBar.builder(
        initialRating: _rating,
        minRating: 1,
        itemCount: settings.itemCount,
        itemSize: settings.itemSize,
        direction: settings.direction,
        allowHalfRating: settings.allowHalfRating,
        unratedStyle: settings.unratedStyle,
        reportWhileDragging: true,
        itemBuilder: (context, _) => Icon(settings.icon, color: Colors.amber),
        onRatingUpdate: (rating) => setState(() => _rating = rating),
      ),
    );
  }
}

/// `RatingBar` with three image widgets: full, half and empty.
class const ItemsDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<ItemsDemo> createState() => _ItemsDemoState();
}

class _ItemsDemoState extends State<ItemsDemo> {
  double _rating = 2.5;

  static Widget _heart(String name) =>
      Image.asset('assets/$name.png', color: Colors.pinkAccent);

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'RatingItems',
      description:
          'Separate widgets for full, half and empty items, painted as '
          'given. The half item is mirrored in RTL.',
      footer: ValueChip(label: 'Rating: $_rating'),
      child: RatingBar(
        initialRating: _rating,
        itemCount: settings.itemCount,
        itemSize: settings.itemSize,
        direction: settings.direction,
        allowHalfRating: settings.allowHalfRating,
        glowStyle: const RatingGlow(color: Colors.pinkAccent),
        items: RatingItems(
          full: _heart('heart'),
          half: _heart('heart_half'),
          empty: _heart('heart_border'),
        ),
        onRatingUpdate: (rating) => setState(() => _rating = rating),
      ),
    );
  }
}

/// A different widget per index, kept in color with the grayscale style.
class const EmojiDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<EmojiDemo> createState() => _EmojiDemoState();
}

class _EmojiDemoState extends State<EmojiDemo> {
  double _rating = 3;

  static Widget _face(int index) => Text(switch (index) {
    0 => '😡',
    1 => '🙁',
    2 => '😐',
    3 => '🙂',
    _ => '😍',
  }, style: const TextStyle(fontSize: 40));

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'Emoji per index',
      description:
          'A switch expression picks a face per item. The grayscale '
          'unrated style keeps multi-color items readable.',
      footer: ValueChip(label: 'Rating: $_rating'),
      child: RatingBar.builder(
        initialRating: _rating,
        itemSize: settings.itemSize,
        direction: settings.direction,
        unratedStyle: RatingUnratedStyle.grayscale,
        itemBuilder: (context, index) => _face(index),
        onRatingUpdate: (rating) => setState(() => _rating = rating),
      ),
    );
  }
}

/// `RatingBar.shape` with a configurable `StarBorder`.
class const ShapeDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<ShapeDemo> createState() => _ShapeDemoState();
}

class _ShapeDemoState extends State<ShapeDemo> {
  double _points = 5;
  double _rounding = 0.2;
  double _rating = 3.5;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'Shapes',
      description:
          'RatingBar.shape paints any ShapeBorder, vector-crisp with no '
          'fonts or assets.',
      footer: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 72, child: Text('Points')),
              Expanded(
                child: Slider(
                  value: _points,
                  min: 3,
                  max: 8,
                  divisions: 5,
                  label: '${_points.round()}',
                  onChanged: (value) => setState(() => _points = value),
                ),
              ),
            ],
          ),
          Row(
            children: [
              const SizedBox(width: 72, child: Text('Rounding')),
              Expanded(
                child: Slider(
                  value: _rounding,
                  onChanged: (value) => setState(() => _rounding = value),
                ),
              ),
            ],
          ),
        ],
      ),
      child: RatingBar.shape(
        StarBorder(
          points: _points.roundToDouble(),
          innerRadiusRatio: 0.45,
          pointRounding: _rounding,
        ),
        color: Theme.of(context).colorScheme.primary,
        initialRating: _rating,
        itemCount: settings.itemCount,
        itemSize: settings.itemSize,
        direction: settings.direction,
        allowHalfRating: settings.allowHalfRating,
        unratedStyle: settings.unratedStyle,
        onRatingUpdate: (rating) => setState(() => _rating = rating),
      ),
    );
  }
}
