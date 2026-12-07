/// Shows the callbacks of `RatingBar`: `onRatingStart`, `onRatingUpdate`,
/// `onRatingEnd` and `onHover`, plus `reportWhileDragging` and
/// `hoverPreview`.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const Callbacks({super.key}) extends StatefulWidget {
  @override
  State<Callbacks> createState() => _CallbacksState();
}

class _CallbacksState extends State<Callbacks> {
  final _log = <String>[];
  bool _reportWhileDragging = false;
  bool _hoverPreview = true;
  String? _lastHover;

  void _add(String event) => setState(() {
    _log.insert(0, event);
    if (_log.length > 6) _log.removeLast();
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      spacing: 12,
      children: [
        // ▼ Every callback logs to the list below.
        RatingBar.morph(
          rated: MaterialShapes.clover4Leaf,
          initialRating: 2,
          allowHalfRating: true,
          itemSize: 40,
          reportWhileDragging: _reportWhileDragging,
          hoverPreview: _hoverPreview,
          onRatingStart: () => _add('onRatingStart()'),
          onRatingUpdate: (r) => _add('onRatingUpdate($r)'),
          onRatingEnd: (r) => _add('onRatingEnd($r)'),
          onHover: (r) {
            // onHover fires on every pointer move; log only changes.
            final event = 'onHover($r)';
            if (event == _lastHover) return;
            _lastHover = event;
            _add(event);
          },
        ),
        Container(
          height: 150,
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _log.isEmpty
              ? Center(
                  child: Text(
                    'Tap, drag or hover the bar',
                    style: theme.textTheme.bodySmall,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, line) in _log.indexed)
                      Opacity(
                        opacity: 1 - i * 0.14,
                        child: Text(
                          line,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            fontFamilyFallback: const ['Menlo', 'Consolas'],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('reportWhileDragging'),
          value: _reportWhileDragging,
          onChanged: (v) => setState(() => _reportWhileDragging = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('hoverPreview'),
          value: _hoverPreview,
          onChanged: (v) => setState(() => _hoverPreview = v),
        ),
      ],
    );
  }
}
