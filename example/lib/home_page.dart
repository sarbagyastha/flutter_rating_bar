import 'package:flutter_rating_bar_example/demos/display_demos.dart';
import 'package:flutter_rating_bar_example/demos/expressive_demos.dart';
import 'package:flutter_rating_bar_example/demos/input_demos.dart';
import 'package:flutter_rating_bar_example/demos/more_demos.dart';
import 'package:flutter_rating_bar_example/settings.dart';
import 'package:material_ui/material_ui.dart';

class const HomePage({
  required final ValueChanged<Brightness> onToggleTheme,
  super.key,
}) extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DemoSettings _settings = const DemoSettings();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final settings = _settings;
    final demos = <Widget>[
      MorphDemo(settings: settings),
      MotionSchemeDemo(settings: settings),
      const ExpressiveThemeDemo(),
      BuilderDemo(settings: settings),
      ItemsDemo(settings: settings),
      EmojiDemo(settings: settings),
      ShapeDemo(settings: settings),
      ControlledDemo(settings: settings),
      KeyboardHoverDemo(settings: settings),
      StepAnimationDemo(settings: settings),
      LabelledDemo(settings: settings),
      ReadOnlyDemo(settings: settings),
      IndicatorDemo(settings: settings),
      const ScrollableIndicatorDemo(),
      const FormDemo(),
      const SummaryDemo(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Rating Bar'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(
              brightness == Brightness.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: () => widget.onToggleTheme(brightness),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => showSettingsSheet(
              context,
              settings: _settings,
              onChanged: (value) => setState(() => _settings = value),
            ),
          ),
        ],
      ),
      body: Directionality(
        textDirection: settings.textDirection,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const gap = 16.0;
            final available = constraints.maxWidth - gap * 2;
            final columns = (available / 440).floor().clamp(1, 3);
            final width = (available - gap * (columns - 1)) / columns;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(gap),
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final demo in demos) SizedBox(width: width, child: demo),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
