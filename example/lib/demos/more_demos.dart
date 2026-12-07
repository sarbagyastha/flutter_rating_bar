import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/settings.dart';
import 'package:flutter_rating_bar_example/widgets/demo_card.dart';
import 'package:material_ui/material_ui.dart';

/// A bar controlled by its parent through `rating`.
class const ControlledDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<ControlledDemo> createState() => _ControlledDemoState();
}

class _ControlledDemoState extends State<ControlledDemo> {
  double _rating = 2;

  double get _step => widget.settings.allowHalfRating ? 0.5 : 1;

  void _set(double value) => setState(
    () => _rating = value.clamp(0, widget.settings.itemCount).toDouble(),
  );

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'Controlled',
      description:
          'The parent owns the value through `rating`; the buttons and the '
          'bar both update it.',
      footer: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            tooltip: 'Decrease',
            icon: const Icon(Icons.remove_rounded),
            onPressed: () => _set(_rating - _step),
          ),
          const SizedBox(width: 8),
          ValueChip(label: '$_rating'),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Increase',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _set(_rating + _step),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: () => _set(0), child: const Text('Reset')),
        ],
      ),
      child: RatingBar.icon(
        settings.icon,
        rating: _rating,
        itemCount: settings.itemCount,
        itemSize: settings.itemSize,
        direction: settings.direction,
        allowHalfRating: settings.allowHalfRating,
        unratedStyle: settings.unratedStyle,
        onRatingUpdate: _set,
      ),
    );
  }
}

/// Keyboard focus, arrow keys and mouse hover preview.
class const KeyboardHoverDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<KeyboardHoverDemo> createState() => _KeyboardHoverDemoState();
}

class _KeyboardHoverDemoState extends State<KeyboardHoverDemo> {
  double _rating = 0;
  double? _hover;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'Keyboard & hover',
      description:
          'Press Tab to focus, then use the arrow keys, Home and End. '
          'With a mouse, hovering previews the rating.',
      footer: ValueChip(
        label: _hover == null ? 'Rating: $_rating' : 'Hovering: $_hover',
      ),
      child: RatingBar.icon(
        settings.icon,
        initialRating: _rating,
        itemCount: settings.itemCount,
        itemSize: settings.itemSize,
        direction: settings.direction,
        allowHalfRating: settings.allowHalfRating,
        unratedStyle: settings.unratedStyle,
        onHover: (value) => setState(() => _hover = value),
        onRatingUpdate: (rating) => setState(() => _rating = rating),
      ),
    );
  }
}

/// Arbitrary step sizes and the fill animation.
class const StepAnimationDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<StepAnimationDemo> createState() => _StepAnimationDemoState();
}

class _StepAnimationDemoState extends State<StepAnimationDemo> {
  double _step = 0.25;
  bool _animate = true;
  double _rating = 2.75;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return DemoCard(
      title: 'Step size & animation',
      description: 'stepSize snaps taps, drags and keys to any increment.',
      footer: Column(
        children: [
          SegmentedButton<double>(
            segments: const [
              ButtonSegment(value: 0.1, label: Text('0.1')),
              ButtonSegment(value: 0.25, label: Text('0.25')),
              ButtonSegment(value: 0.5, label: Text('0.5')),
              ButtonSegment(value: 1, label: Text('1')),
            ],
            selected: {_step},
            onSelectionChanged: (value) => setState(() => _step = value.single),
          ),
          SwitchListTile(
            dense: true,
            title: const Text('Animate'),
            value: _animate,
            onChanged: (value) => setState(() => _animate = value),
          ),
          ValueChip(label: 'Rating: $_rating'),
        ],
      ),
      child: RatingBar.icon(
        settings.icon,
        initialRating: _rating,
        stepSize: _step,
        itemCount: settings.itemCount,
        itemSize: settings.itemSize,
        direction: settings.direction,
        unratedStyle: settings.unratedStyle,
        animationDuration: _animate
            ? const Duration(milliseconds: 400)
            : Duration.zero,
        animationCurve: Curves.easeOutBack,
        onRatingUpdate: (rating) => setState(() => _rating = rating),
      ),
    );
  }
}

/// Item labels, haptics and value-based colors.
class const LabelledDemo({required final DemoSettings settings, super.key})
    extends StatefulWidget {
  @override
  State<LabelledDemo> createState() => _LabelledDemoState();
}

class _LabelledDemoState extends State<LabelledDemo> {
  static const _labels = ['Terrible', 'Bad', 'Okay', 'Good', 'Excellent'];
  double _rating = 4;

  static Color _colorFor(double rating) => switch (rating) {
    <= 1 => Colors.red,
    <= 2 => Colors.deepOrange,
    <= 3 => Colors.amber,
    <= 4 => Colors.lightGreen,
    _ => Colors.green,
  };

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final label = _rating == 0 ? 'Not rated' : _labels[_rating.ceil() - 1];
    return DemoCard(
      title: 'Labels, haptics & colors',
      description:
          'itemLabelBuilder feeds tooltips, semantics and announcements. '
          'ratedColorBuilder changes color with the value.',
      footer: Text(
        label,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: _rating == 0 ? null : _colorFor(_rating)),
      ),
      child: RatingBar.icon(
        settings.icon,
        initialRating: _rating,
        itemSize: settings.itemSize,
        direction: settings.direction,
        unratedStyle: settings.unratedStyle,
        enableFeedback: true,
        itemLabelBuilder: (index) => _labels[index],
        ratedColorBuilder: _colorFor,
        onRatingUpdate: (rating) => setState(() => _rating = rating),
      ),
    );
  }
}

/// A read-only bar: no `onRatingUpdate`.
class const ReadOnlyDemo({required final DemoSettings settings, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => DemoCard(
    title: 'Read-only',
    description:
        'Leave onRatingUpdate null to disable input. Use '
        'RatingBarIndicator for arbitrary fractions.',
    child: RatingBar.icon(
      settings.icon,
      initialRating: 3.5,
      allowHalfRating: true,
      itemCount: settings.itemCount,
      itemSize: settings.itemSize,
      direction: settings.direction,
      unratedStyle: settings.unratedStyle,
    ),
  );
}

/// `RatingFormField` with validation.
class const FormDemo({super.key}) extends StatefulWidget {
  @override
  State<FormDemo> createState() => _FormDemoState();
}

class _FormDemoState extends State<FormDemo> {
  final _formKey = GlobalKey<FormState>();
  double? _submitted;

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Thanks for rating $_submitted!')));
  }

  @override
  Widget build(BuildContext context) => DemoCard(
    title: 'Form field',
    description: 'RatingFormField validates and saves with the Form.',
    child: Form(
      key: _formKey,
      child: Column(
        children: [
          RatingFormField(
            itemSize: 36,
            validator: (value) =>
                (value ?? 0) < 2 ? 'Please rate at least 2 stars' : null,
            onSaved: (value) => _submitted = value,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => _formKey.currentState!.reset(),
                child: const Text('Reset'),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _submit, child: const Text('Submit')),
            ],
          ),
        ],
      ),
    ),
  );
}
