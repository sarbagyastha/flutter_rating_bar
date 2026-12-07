// Generates the README and pub.dev screenshots from the real gallery.
//
// It is skipped in normal test runs. To regenerate the images:
//
//   cd example
//   flutter test test/screenshots --dart-define=SCREENSHOTS=true
//   ../tool/optimize_screenshots.sh
//
// Real fonts (Roboto and Material Icons from the Flutter SDK cache) are loaded
// so text and icons do not render as test boxes.
@Tags(['screenshots'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/app/app_settings.dart';
import 'package:flutter_rating_bar_example/app/app_theme.dart';
import 'package:flutter_rating_bar_example/gallery/catalog.dart';
import 'package:flutter_rating_bar_example/gallery/gallery_page.dart';
import 'package:flutter_rating_bar_example/gallery/showcase.dart';
import 'package:flutter_rating_bar_example/widgets/brand.dart';
import 'package:flutter_rating_bar_example/widgets/showcase_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _enabled = bool.fromEnvironment('SCREENSHOTS');

/// Where the PNGs are written, relative to `example/`.
const _outDir = '../screenshots';

/// Scenes are 16:10 at this logical size and rendered at 2x.
const _sceneSize = Size(1280, 1600);
const _pixelRatio = 2.0;

final GlobalKey _boundaryKey = GlobalKey();

/// Set by [_Scene] so a scene is captured at its natural height.
final GlobalKey _sceneKey = GlobalKey();

void main() {
  setUpAll(() async {
    if (!_enabled) return;
    await _loadFonts();
    Directory(_outDir).createSync(recursive: true);
  });

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Widget scene, {
    Size size = _sceneSize,
    Brightness brightness = Brightness.light,
    Color? seed,
    Future<void> Function(WidgetTester tester)? interact,
  }) async {
    tester.view
      ..physicalSize = size * _pixelRatio
      ..devicePixelRatio = _pixelRatio;
    addTearDown(tester.view.reset);

    final settings = AppSettings()
      ..themeMode = brightness == Brightness.dark ? .dark : .light;
    if (seed != null) settings.seed = seed;

    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundaryKey,
        child: AppSettingsScope(
          settings: settings,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            themeMode: settings.themeMode,
            theme: buildAppTheme(seed: settings.seed, brightness: .light),
            darkTheme: buildAppTheme(seed: settings.seed, brightness: .dark),
            home: scene,
          ),
        ),
      ),
    );
    await _precacheImages(tester);
    await tester.pumpAndSettle();
    if (interact != null) await interact(tester);

    await _capture(tester, '$_outDir/$name.png');
  }

  group('screenshots', skip: !_enabled, () {
    testWidgets('gallery', (tester) async {
      await shoot(
        tester,
        'gallery',
        const GalleryPage(),
        size: const Size(1440, 900),
      );
    });

    testWidgets('gallery dark', (tester) async {
      await shoot(
        tester,
        'gallery_dark',
        const GalleryPage(),
        size: const Size(1440, 900),
        brightness: Brightness.dark,
        seed: AppSettings.seeds[1].color,
      );
    });

    testWidgets('morph', (tester) async {
      await shoot(
        tester,
        'morph',
        const _Scene(
          headline: 'Shapes that morph as they fill',
          subtitle: 'RatingBar.morph · springs · glow · press bounce',
          titles: ['Shape morphing'],
          columns: 1,
        ),
        interact: _holdDragOnFirstBar,
      );
    });

    testWidgets('motion', (tester) async {
      await shoot(
        tester,
        'motion',
        const _Scene(
          headline: 'Material 3 Expressive motion',
          subtitle:
              'Spring physics, staggered cascades and a glow that '
              'follows every outline',
          titles: ['Motion schemes', 'Glow', 'Expressive indicator'],
        ),
      );
    });

    testWidgets('basics', (tester) async {
      await shoot(
        tester,
        'basics',
        const _Scene(
          headline: 'Any icon, shape or widget',
          subtitle:
              'RatingBar.icon · RatingBar.shape · RatingBar.builder · '
              'RatingItems',
          titles: [
            'Icons',
            'Shapes',
            'Any widget',
            'Full, half and empty images',
          ],
          columns: 2,
        ),
      );
    });

    testWidgets('behavior', (tester) async {
      await shoot(
        tester,
        'behavior',
        const _Scene(
          headline: 'Half stars, any step, your rules',
          subtitle:
              'Fractions, min and max, controlled values, labels and '
              'value-based colors',
          titles: [
            'Half and step ratings',
            'Labels',
            'Colors by value',
            'Limits and clearing',
          ],
          columns: 2,
        ),
      );
    });

    testWidgets('display', (tester) async {
      await shoot(
        tester,
        'display',
        const _Scene(
          headline: 'Indicators and summaries',
          subtitle:
              'Read-only ratings of any fraction and app-store style '
              'breakdowns',
          titles: ['Indicator', 'Summary'],
          columns: 2,
        ),
      );
    });

    testWidgets('demo frames', (tester) async {
      // Frames for the animated README hero, assembled by
      // tool/optimize_screenshots.sh into screenshots/demo.webp.
      final frames = Directory('build/demo_frames');
      if (frames.existsSync()) frames.deleteSync(recursive: true);
      frames.createSync(recursive: true);

      await shoot(
        tester,
        'demo_poster',
        const _Scene(
          headline: 'flutter_rating_bar',
          subtitle: 'Shapes that morph, springs that bounce, any fraction',
          titles: ['Shape morphing'],
          columns: 1,
        ),
        size: const Size(1280, 1000),
        interact: (tester) async {
          final bar = find.byWidgetPredicate((w) => w is RatingBar).first;
          final rect = tester.getRect(bar);
          var frame = 0;
          Future<void> snap() async {
            await _capture(
              tester,
              '${frames.path}/${(frame++).toString().padLeft(4, '0')}.png',
              pixelRatio: 1,
            );
          }

          Offset at(double t) =>
              Offset(rect.left + rect.width * t, rect.center.dy);

          // Rest, sweep right while held, release, sweep back, release.
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 33));
            await snap();
          }
          for (final (from, to) in [(0.02, 0.98), (0.98, 0.5)]) {
            final gesture = await tester.startGesture(at(from));
            for (var i = 0; i <= 30; i++) {
              await gesture.moveTo(at(from + (to - from) * i / 30));
              await tester.pump(const Duration(milliseconds: 33));
              await snap();
            }
            await gesture.up();
            for (var i = 0; i < 24; i++) {
              await tester.pump(const Duration(milliseconds: 33));
              await snap();
            }
          }
        },
      );
      File('$_outDir/demo_poster.png').deleteSync();
    });

    testWidgets('recipes', (tester) async {
      await shoot(
        tester,
        'recipes',
        const _Scene(
          headline: 'Ready-made recipes',
          subtitle:
              'Review forms with validation, product cards and '
              'feedback prompts',
          titles: ['Review form', 'Product card', 'Feedback prompt'],
        ),
        interact: _rateEveryBar,
      );
    });
  });
}

/// Presses the first rating bar on screen and drags to about 70% of its
/// width, leaving the pointer down so the glow and morph are mid-flight.
Future<void> _holdDragOnFirstBar(WidgetTester tester) async {
  final bar = find.byWidgetPredicate((w) => w is RatingBar).first;
  final rect = tester.getRect(bar);
  final gesture = await tester.startGesture(
    rect.centerLeft + const Offset(8, 0),
  );
  for (var t = 0.0; t <= 0.7; t += 0.05) {
    await gesture.moveTo(Offset(rect.left + rect.width * t, rect.center.dy));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pump(const Duration(milliseconds: 600));
  addTearDown(gesture.up);
}

/// Writes the scene (or, without one, the whole app) to [path] as a PNG.
Future<void> _capture(
  WidgetTester tester,
  String path, {
  double pixelRatio = _pixelRatio,
}) async {
  await tester.runAsync(() async {
    final key = _sceneKey.currentContext != null ? _sceneKey : _boundaryKey;
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Taps about 80% along every interactive bar, so none is left empty.
Future<void> _rateEveryBar(WidgetTester tester) async {
  final bars = find.byWidgetPredicate((w) => w is RatingBar);
  for (var i = 0; i < bars.evaluate().length; i++) {
    final rect = tester.getRect(bars.at(i));
    await tester.tapAt(Offset(rect.left + rect.width * 0.75, rect.center.dy));
    await tester.pumpAndSettle();
  }
}

/// A poster-like frame: a branded header and a few showcase cards.
class const _Scene({
  required final String headline,
  required final String subtitle,
  required final List<String> titles,
  final int columns = 3,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showcases = [for (final t in titles) _showcase(t)];

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Align(
        alignment: Alignment.topCenter,
        child: RepaintBoundary(
          key: _sceneKey,
          child: ColoredBox(
            color: theme.colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 36, 40, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandLogo(size: 56),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              headline,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _Grid(columns: columns, showcases: showcases),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _Grid({
  required final int columns,
  required final List<Showcase> showcases,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const gap = 16.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var column = 0; column < columns; column++) ...[
          if (column > 0) const SizedBox(width: gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = column; i < showcases.length; i += columns) ...[
                  ShowcaseCard(showcase: showcases[i]),
                  const SizedBox(height: gap),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

Showcase _showcase(String title) =>
    [for (final section in gallerySections) ...section.showcases]
        .firstWhere((s) => s.title == title);

/// Decodes every image on screen so the capture does not miss them.
Future<void> _precacheImages(WidgetTester tester) async {
  await tester.pump();
  final images = tester.widgetList<Image>(find.byType(Image)).toList();
  final context = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    for (final image in images) {
      await precacheImage(image.image, context);
    }
  });
  await tester.pump();
}

Future<void> _loadFonts() async {
  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final fonts = '$flutterRoot/bin/cache/artifacts/material_fonts';

  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final bytes = File(path).readAsBytesSync();
      loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await load('Roboto', [
    for (final w in ['Light', 'Regular', 'Medium', 'Bold', 'Black'])
      '$fonts/Roboto-$w.ttf',
  ]);
  await load('MaterialIcons', ['$fonts/MaterialIcons-Regular.otf']);
  const mono = '/System/Library/Fonts/Supplemental/Andale Mono.ttf';
  if (File(mono).existsSync()) {
    await load('monospace', [mono]);
    await load('Menlo', [mono]);
  }
}
