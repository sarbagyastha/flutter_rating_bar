import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar/src/internal/rating_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        ColorScheme,
        Colors,
        Icons,
        LinearProgressIndicator,
        MaterialShapeBorder,
        Theme,
        ThemeData,
        Tooltip;

import 'helpers.dart';

const _frame = Duration(milliseconds: 16);

/// Hosts [child] under a Material [Theme] with [scheme].
Widget themed(
  Widget child, {
  ColorScheme? scheme,
  Iterable<RatingBarThemeData> extensions = const [],
  bool disableAnimations = false,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: disableAnimations),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Theme(
      data: ThemeData(
        colorScheme: scheme ?? ColorScheme.fromSeed(seedColor: Colors.teal),
        extensions: extensions,
      ),
      child: Center(child: child),
    ),
  ),
);

/// Records [read] on every frame for [duration].
Future<List<double>> record(
  WidgetTester tester,
  double Function() read, {
  Duration duration = const Duration(milliseconds: 1200),
}) async {
  final values = <double>[];
  for (var t = Duration.zero; t < duration; t += _frame) {
    await tester.pump(_frame);
    values.add(read());
  }
  return values;
}

/// The paths drawn by item [index], with the paints they were drawn with.
List<(Path, Paint)> drawnPaths(WidgetTester tester, int index) {
  final calls = <(Path, Paint)>[];
  expect(
    tester.renderObject(items.at(index)),
    paints..everything((method, arguments) {
      if (method == #drawPath) {
        calls.add((arguments[0] as Path, arguments[1] as Paint));
      }
      return true;
    }),
  );
  return calls;
}

RenderRatingItem item(WidgetTester tester, int index) =>
    renderItems(tester)[index];

void main() {
  group('Opt-in', () {
    testWidgets('bars without a motion scheme keep 4.x behavior', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(RatingBar.icon(Icons.star, onRatingUpdate: (_) {})),
      );
      final first = item(tester, 0);
      expect(first.fillAnimation, isNull);
      expect(first.morphAnimation, isNull);
      expect(first.scaleAnimation, isNull);
      expect(first.glyphColor, isNull, reason: 'Amber is the paint default.');
    });

    testWidgets('morph bars default to the expressive scheme', (tester) async {
      await tester.pumpWidget(
        themed(
          RatingBar.morph(rated: MaterialShapes.sunny, onRatingUpdate: (_) {}),
        ),
      );
      final first = item(tester, 0);
      expect(first.glyph, isA<MorphGlyph>());
      expect(first.fillAnimation, isNotNull);
      expect(first.morphAnimation, isNotNull);
      expect(first.scaleAnimation, isNotNull);
    });
  });

  group('Morph', () {
    testWidgets('resting items paint the unrated or rated outline', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RatingBar.morph(
            rated: MaterialShapes.sunny,
            unrated: MaterialShapes.square,
            rating: 1,
            itemSize: 40,
          ),
        ),
      );
      final rect = Offset.zero & const Size.square(40);
      Rect outline(RoundedPolygon shape) =>
          MaterialShapeBorder(shape: shape).getOuterPath(rect).getBounds();

      final (rated, _) = drawnPaths(tester, 0).single;
      final (unrated, _) = drawnPaths(tester, 4).single;
      expect(rated.getBounds(), outline(MaterialShapes.sunny));
      expect(unrated.getBounds(), outline(MaterialShapes.square));
      expect(rated.getBounds(), isNot(unrated.getBounds()));
    });

    testWidgets('partly rated items morph halfway with a blended color', (
      tester,
    ) async {
      final scheme = ColorScheme.fromSeed(seedColor: Colors.teal);
      await tester.pumpWidget(
        themed(
          scheme: scheme,
          RatingBar.morph(rated: MaterialShapes.sunny, rating: 2.5),
        ),
      );
      final half = item(tester, 2);
      expect(half.morphAnimation!.value, closeTo(0.5, 1e-9));
      final (_, paint) = drawnPaths(tester, 2).single;
      final expected = Color.lerp(
        scheme.surfaceContainerHighest,
        scheme.primary,
        0.5,
      )!;
      expect(paint.color, isSameColorAs(expected, threshold: 0.01));
      expect(tester.renderObject(items.at(2)), isNot(paints..clipRect()));
    });
  });

  group('Springs', () {
    Future<List<double>> tapAndRecordMorph(
      WidgetTester tester,
      RatingMotionScheme scheme,
    ) async {
      await tester.pumpWidget(
        themed(
          RatingBar.morph(
            rated: MaterialShapes.sunny,
            motionScheme: scheme,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      await tapItem(tester, 3);
      final morph = item(tester, 3).morphAnimation!;
      final values = await record(tester, () => morph.value);
      expect(values.last, 1, reason: 'Springs snap to their end.');
      return values;
    }

    testWidgets('the expressive shape spring overshoots', (tester) async {
      final values = await tapAndRecordMorph(
        tester,
        RatingMotionScheme.expressive,
      );
      expect(values.reduce((a, b) => a > b ? a : b), greaterThan(1.05));
    });

    testWidgets('the standard shape spring barely overshoots', (tester) async {
      final values = await tapAndRecordMorph(
        tester,
        RatingMotionScheme.standard,
      );
      expect(values.reduce((a, b) => a > b ? a : b), lessThan(1.01));
    });

    testWidgets('the fill spring never leaves [0, 1]', (tester) async {
      await tester.pumpWidget(
        themed(
          RatingBar.icon(
            Icons.star,
            motionScheme: RatingMotionScheme.expressive,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      await tapItem(tester, 4);
      final fill = item(tester, 4).fillAnimation!;
      final values = await record(tester, () => fill.value);
      expect(values, everyElement(inInclusiveRange(0, 1)));
      expect(values.last, 1);
    });

    testWidgets('an interrupted spring changes direction without a jump', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RatingBar.morph(rated: MaterialShapes.sunny, onRatingUpdate: (_) {}),
        ),
      );
      await tapItem(tester, 3);
      final morph = item(tester, 3).morphAnimation!;
      final values = await record(
        tester,
        () => morph.value,
        duration: const Duration(milliseconds: 64),
      );
      await tapItem(tester, 1);
      values
        ..add(morph.value)
        ..addAll(await record(tester, () => morph.value));
      for (var i = 1; i < values.length; i++) {
        expect((values[i] - values[i - 1]).abs(), lessThan(0.25));
      }
      expect(values.last, 0);
    });
  });

  group('Cascade', () {
    Future<List<int>> startFrames(WidgetTester tester, Duration stagger) async {
      Widget indicator(double rating) => themed(
        RatingBar.icon(
          Icons.star,
          rating: rating,
          motionScheme: RatingMotionScheme.expressive,
          staggerDelay: stagger,
        ),
      );
      await tester.pumpWidget(indicator(0));
      await tester.pumpWidget(indicator(5));
      final starts = List<int?>.filled(5, null);
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 10));
        for (var i = 0; i < 5; i++) {
          if (starts[i] == null && item(tester, i).fill > 0) starts[i] = frame;
        }
      }
      return starts.cast<int>();
    }

    testWidgets('items start one after another in the rating direction', (
      tester,
    ) async {
      final starts = await startFrames(
        tester,
        const Duration(milliseconds: 30),
      );
      for (var i = 1; i < 5; i++) {
        expect(starts[i], greaterThan(starts[i - 1]));
      }
      // About 30ms (3 frames) apart.
      expect(starts[4] - starts[0], inInclusiveRange(10, 14));
    });

    testWidgets('a zero stagger starts items together', (tester) async {
      final starts = await startFrames(tester, Duration.zero);
      expect(starts.toSet(), hasLength(1));
    });
  });

  group('Press bounce', () {
    testWidgets('the pressed item squashes and springs back past 1', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RatingBar.icon(
            Icons.star,
            motionScheme: RatingMotionScheme.expressive,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      final scale = item(tester, 2).scaleAnimation!;
      final gesture = await tester.startGesture(itemPoint(tester, 2));
      await tester.pump(const Duration(milliseconds: 150));
      final squashed = await record(
        tester,
        () => scale.value,
        duration: const Duration(milliseconds: 300),
      );
      expect(squashed.last, closeTo(0.85, 0.01));
      await gesture.up();
      final released = await record(tester, () => scale.value);
      expect(released.reduce((a, b) => a > b ? a : b), greaterThan(1));
      expect(released.last, 1);
    });

    testWidgets('pressBounce: false and read-only bars do not bounce', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RatingBar.icon(
            Icons.star,
            motionScheme: RatingMotionScheme.expressive,
            pressBounce: false,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(item(tester, 0).scaleAnimation, isNull);

      await tester.pumpWidget(
        themed(
          const RatingBar.icon(
            Icons.star,
            motionScheme: RatingMotionScheme.expressive,
          ),
        ),
      );
      expect(item(tester, 0).scaleAnimation, isNull);
    });
  });

  group('Colors and theme', () {
    testWidgets('expressive mode takes defaults from the ColorScheme', (
      tester,
    ) async {
      final scheme = ColorScheme.fromSeed(seedColor: Colors.deepPurple);
      await tester.pumpWidget(
        themed(
          scheme: scheme,
          RatingBar.icon(
            Icons.star,
            motionScheme: RatingMotionScheme.standard,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(item(tester, 0).glyphColor, scheme.primary);
      expect(item(tester, 0).unratedColor, scheme.surfaceContainerHighest);
    });

    testWidgets('explicit colors win over the ColorScheme', (tester) async {
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        themed(
          RatingBar.icon(
            Icons.star,
            color: red,
            motionScheme: RatingMotionScheme.standard,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(item(tester, 0).glyphColor, red);
    });

    testWidgets('a ThemeData extension turns on expressive mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          extensions: const [
            RatingBarThemeData(
              motionScheme: RatingMotionScheme.standard,
              itemSize: 30,
            ),
          ],
          RatingBar.icon(Icons.star, onRatingUpdate: (_) {}),
        ),
      );
      expect(item(tester, 0).fillAnimation, isNotNull);
      expect(item(tester, 0).itemSize, const Size.square(30));
    });

    testWidgets('RatingBarTheme wins over the ThemeData extension', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          extensions: const [RatingBarThemeData(itemSize: 30, itemSpacing: 7)],
          RatingBarTheme(
            data: const RatingBarThemeData(itemSize: 20),
            child: RatingBar.icon(Icons.star, onRatingUpdate: (_) {}),
          ),
        ),
      );
      expect(item(tester, 0).itemSize, const Size.square(20));
      expect(tester.widget<Wrap>(find.byType(Wrap)).spacing, 7);
    });

    testWidgets('widget motion parameters win over the theme', (tester) async {
      await tester.pumpWidget(
        themed(
          extensions: const [
            RatingBarThemeData(motionScheme: RatingMotionScheme.expressive),
          ],
          RatingBar.icon(
            Icons.star,
            pressBounce: false,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(item(tester, 0).fillAnimation, isNotNull);
      expect(item(tester, 0).scaleAnimation, isNull);
    });

    test('RatingBarThemeData.expressive uses the scheme', () {
      final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
      final theme = RatingBarThemeData.expressive(scheme);
      expect(theme.motionScheme, RatingMotionScheme.expressive);
      expect(theme.ratedColor, scheme.primary);
      expect(theme.unratedColor, scheme.surfaceContainerHighest);
      expect(theme.focusColor, scheme.secondary);
      expect(theme.glowStyle?.color, scheme.primary);
      expect(theme, RatingBarThemeData.expressive(scheme));
      expect(
        theme.copyWith(spatialSpring: Springs.standardFastSpatial),
        isNot(theme),
      );
    });

    test('RatingMotionScheme maps to the fast Springs tokens', () {
      expect(
        RatingMotionScheme.standard.spatial,
        same(Springs.standardFastSpatial),
      );
      expect(
        RatingMotionScheme.expressive.effects,
        same(Springs.expressiveFastEffects),
      );
    });
  });

  testWidgets('reduced motion jumps straight to the end', (tester) async {
    await tester.pumpWidget(
      themed(
        disableAnimations: true,
        RatingBar.morph(rated: MaterialShapes.sunny, onRatingUpdate: (_) {}),
      ),
    );
    await tapItem(tester, 3);
    expect(item(tester, 3).morphAnimation!.value, 1);
    expect(item(tester, 3).fillAnimation!.value, 1);
    expect(item(tester, 3).scaleAnimation!.value, 1);
  });

  group('Glow', () {
    Future<TestGesture> dragTo(WidgetTester tester, int index) async {
      final gesture = await tester.startGesture(itemPoint(tester, 0));
      await gesture.moveTo(itemPoint(tester, index, fraction: 0.6));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      return gesture;
    }

    testWidgets('only rated items glow, in proportion to their fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RatingBar.shape(
            const StarBorder(),
            allowHalfRating: true,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      final gesture = await dragTo(tester, 2);
      expect(item(tester, 2).fill, 0.5);

      final full = drawnPaths(tester, 0);
      final half = drawnPaths(tester, 2);
      final unrated = drawnPaths(tester, 4);
      expect(full, hasLength(2), reason: 'Glow, then the glyph.');
      expect(half, hasLength(1 + 2), reason: 'Glow, then a split glyph.');
      expect(unrated, hasLength(1), reason: 'No glow.');
      expect(full.first.$2.maskFilter, isNotNull);
      expect(half.first.$2.color.a, closeTo(full.first.$2.color.a / 2, 0.01));
      await gesture.up();
    });

    testWidgets('the glow follows the shape outline', (tester) async {
      await tester.pumpWidget(
        themed(
          RatingBar.shape(
            const StarBorder(),
            itemSize: 40,
            initialRating: 1,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      final gesture = await dragTo(tester, 0);
      final (glow, _) = drawnPaths(tester, 0).first;
      final outline = const StarBorder()
          .getOuterPath(Offset.zero & const Size.square(40))
          .getBounds();
      // Drawn through a transform that spreads it by the glow radius.
      expect(glow.getBounds(), outline);
      await gesture.up();
    });

    testWidgets('the glow fades in and out', (tester) async {
      await tester.pumpWidget(
        themed(RatingBar.icon(Icons.star, onRatingUpdate: (_) {})),
      );
      final gesture = await tester.startGesture(itemPoint(tester, 0));
      await gesture.moveTo(itemPoint(tester, 2));
      await tester.pump();
      final glow = item(tester, 0).glowAnimation!;
      final fadeIn = await record(
        tester,
        () => glow.value,
        duration: const Duration(milliseconds: 300),
      );
      expect(fadeIn.where((v) => v > 0 && v < 1), isNotEmpty);
      expect(fadeIn.last, 1);
      await gesture.up();
      final fadeOut = await record(
        tester,
        () => glow.value,
        duration: const Duration(milliseconds: 300),
      );
      expect(fadeOut.where((v) => v > 0 && v < 1), isNotEmpty);
      expect(fadeOut.last, 0);
    });

    testWidgets('builder items glow with a blurred silhouette layer', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RatingBar.builder(
            itemBuilder: box,
            initialRating: 3,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      bool hasBlur() => tester.layers.whereType<ImageFilterLayer>().isNotEmpty;
      expect(hasBlur(), isFalse);
      final gesture = await dragTo(tester, 2);
      expect(hasBlur(), isTrue);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(hasBlur(), isFalse);
    });

    testWidgets('showOn picks the triggers', (tester) async {
      await tester.pumpWidget(
        themed(
          RatingBar.icon(
            Icons.star,
            initialRating: 2,
            glowStyle: const RatingGlow(showOn: {RatingGlowTrigger.hover}),
            onRatingUpdate: (_) {},
          ),
        ),
      );
      final glow = item(tester, 0).glowAnimation!;
      final drag = await dragTo(tester, 3);
      expect(glow.value, 0);
      await drag.up();
      await tester.pumpAndSettle();

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(itemPoint(tester, 1));
      await tester.pumpAndSettle();
      expect(glow.value, 1);
      await mouse.moveTo(const Offset(-100, -100));
      await tester.pumpAndSettle();
      expect(glow.value, 0);
      await mouse.removePointer();
    });

    testWidgets('ratedColorBuilder colors the glow', (tester) async {
      const green = Color(0xFF00C853);
      await tester.pumpWidget(
        themed(
          RatingBar.shape(
            const StarBorder(),
            ratedColorBuilder: (_) => green,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      final gesture = await dragTo(tester, 1);
      final (_, paint) = drawnPaths(tester, 0).first;
      expect(paint.color.withValues(alpha: 1).toARGB32(), green.toARGB32());
      expect(paint.color.a, closeTo(0.2, 0.01));
      await gesture.up();
    });
  });

  group('material_ui components', () {
    testWidgets('item labels use the Material Tooltip', (tester) async {
      await tester.pumpWidget(
        hostWithOverlay(
          RatingBar.icon(
            Icons.star,
            itemLabelBuilder: (index) => 'Label $index',
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(find.byType(Tooltip), findsNWidgets(5));
      expect(
        tester.widget<Tooltip>(find.byType(Tooltip).first).message,
        'Label 0',
      );
    });

    testWidgets('the summary histogram uses LinearProgressIndicator', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(const RatingSummary(counts: {5: 4, 4: 2, 1: 1})),
      );
      await tester.pumpAndSettle();
      final bars = tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .toList();
      expect(bars, hasLength(5));
      expect(bars.first.value, 1);
      expect(bars.last.value, closeTo(0.25, 1e-9));
    });
  });
}
