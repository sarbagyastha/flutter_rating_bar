import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show AlertDialog, Icons, MaterialApp, Scaffold, TextButton, showDialog;

import 'helpers.dart';

/// The fill every item paints, after the fill mode and any springs.
List<double> painted(WidgetTester tester) => [
  for (final item in renderItems(tester)) item.fill,
];

const _star = StarBorder(innerRadiusRatio: 0.45, pointRounding: 0.2);

void main() {
  group('fillMode', () {
    testWidgets('single fills only the tapped item', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            fillMode: RatingFillMode.single,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 2);
      expect(updates, [3]);
      expect(painted(tester), [0, 0, 1, 0, 0]);

      await tapItem(tester, 4);
      expect(painted(tester), [0, 0, 0, 0, 1]);
    });

    testWidgets('single shows a fraction on its item only', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBar.icon(
            Icons.star,
            rating: 2.5,
            fillMode: RatingFillMode.single,
          ),
        ),
      );
      expect(painted(tester), [0, 0, 0.5, 0, 0]);
    });

    testWidgets('single also drives the expressive springs', (tester) async {
      await tester.pumpWidget(
        host(
          RatingBar.shape(
            _star,
            fillMode: RatingFillMode.single,
            motionScheme: RatingMotionScheme.expressive,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      await tapItem(tester, 3);
      await tester.pumpAndSettle();
      expect(painted(tester), [0, 0, 0, 1, 0]);
    });

    testWidgets('switching the mode retargets the springs', (tester) async {
      Widget bar(RatingFillMode mode) => host(
        RatingBar.shape(
          _star,
          rating: 3,
          fillMode: mode,
          motionScheme: RatingMotionScheme.expressive,
        ),
      );
      await tester.pumpWidget(bar(RatingFillMode.cumulative));
      await tester.pumpAndSettle();
      expect(painted(tester), [1, 1, 1, 0, 0]);

      await tester.pumpWidget(bar(RatingFillMode.single));
      await tester.pumpAndSettle();
      expect(painted(tester), [0, 0, 1, 0, 0]);
    });

    testWidgets('comes from the theme', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBarTheme(
            data: RatingBarThemeData(fillMode: RatingFillMode.single),
            child: RatingBar.icon(Icons.star, rating: 2),
          ),
        ),
      );
      expect(painted(tester), [0, 1, 0, 0, 0]);
    });

    testWidgets('keeps the value and its semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const RatingBar.icon(
            Icons.star,
            rating: 4,
            fillMode: RatingFillMode.single,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(RatingBar)),
        matchesSemantics(value: '4 of 5', isReadOnly: true),
      );
      handle.dispose();
    });
  });

  group('RatingUnratedStyle.hidden', () {
    testWidgets('glyph items paint only the rated part', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBar.shape(
            _star,
            rating: 2.5,
            unratedStyle: RatingUnratedStyle.hidden,
          ),
        ),
      );
      final rendered = renderItems(tester);
      expect(rendered[0], paints..path());
      // Half rated: one clipped draw instead of two.
      expect(rendered[2], paintsExactlyCountTimes(#drawPath, 1));
      expect(rendered[3], paintsNothing);
      expect(rendered[4], paintsNothing);
    });

    testWidgets('builder items paint only the rated part', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBar.builder(
            itemBuilder: box,
            rating: 2,
            unratedStyle: RatingUnratedStyle.hidden,
          ),
        ),
      );
      final rendered = renderItems(tester);
      expect(rendered[1], paints..rect());
      expect(rendered[2], paintsNothing);
    });

    testWidgets('hidden items keep their space and take taps', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.icon(
            Icons.star,
            itemSize: 20,
            unratedStyle: RatingUnratedStyle.hidden,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      expect(tester.getSize(find.byType(RatingBar)), const Size(100, 20));
      await tapItem(tester, 4);
      expect(updates, [5]);
    });

    testWidgets('a separate empty widget is still shown', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBar.builder(
            itemBuilder: box,
            emptyItemBuilder: box,
            rating: 1,
            unratedStyle: RatingUnratedStyle.hidden,
          ),
        ),
      );
      expect(renderItems(tester)[3], paints..rect());
    });
  });

  group('itemExtent', () {
    testWidgets('size items that are not square', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBar.builder(
            itemBuilder: box,
            itemSize: 40,
            itemExtent: Size(30, 12),
          ),
        ),
      );
      expect(tester.getSize(items.first), const Size(30, 12));
      expect(tester.getSize(find.byType(RatingBar)), const Size(150, 12));
    });

    testWidgets('an explicit itemSize wins over a themed itemExtent', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const RatingBarTheme(
            data: RatingBarThemeData(itemExtent: Size(16, 8)),
            child: RatingBar.builder(itemBuilder: box, itemSize: 24),
          ),
        ),
      );
      expect(tester.getSize(items.first), const Size.square(24));
    });

    testWidgets('wins over itemSize on the same bar', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBar.builder(
            itemBuilder: box,
            itemSize: 24,
            itemExtent: Size(50, 20),
          ),
        ),
      );
      expect(tester.getSize(items.first), const Size(50, 20));
    });

    testWidgets('come from the theme', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBarTheme(
            data: RatingBarThemeData(itemExtent: Size(16, 8)),
            child: RatingBar.builder(itemBuilder: box),
          ),
        ),
      );
      expect(tester.getSize(items.first), const Size(16, 8));
    });

    testWidgets('taps use the fraction of the item width', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            itemExtent: const Size(60, 10),
            allowHalfRating: true,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 1, fraction: 0.25);
      await tapItem(tester, 3, fraction: 0.75);
      expect(updates, [1.5, 4]);
    });

    testWidgets('shapes stay square inside a wide item', (tester) async {
      await tester.pumpWidget(
        host(const RatingBar.shape(_star, rating: 5, itemExtent: Size(60, 20))),
      );
      final bounds = tester.getRect(items.first);
      // The star fits the 20x20 square centered in the 60x20 item.
      expect(
        renderItems(tester).first,
        paints..path(
          includes: [bounds.size.center(Offset.zero)],
          excludes: const [Offset(2, 10), Offset(58, 10)],
        ),
      );
    });
  });

  // Issue #108: a bar inside a dialog must render and respond like anywhere
  // else, including while the dialog route animates in.
  group('RatingBar in a dialog', () {
    Widget app(ValueChanged<double> onRatingUpdate) => MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => AlertDialog(
                content: RatingBar.icon(
                  Icons.star,
                  glowStyle: const RatingGlow(),
                  onRatingUpdate: onRatingUpdate,
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    testWidgets('stays unrated while the dialog animates in', (tester) async {
      await tester.pumpWidget(app((_) {}));
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(painted(tester), [0, 0, 0, 0, 0]);
      // Unrated items paint a single unrated glyph and no glow on top.
      for (final item in renderItems(tester)) {
        expect(item, paintsExactlyCountTimes(#drawParagraph, 1));
      }
      await tester.pumpAndSettle();
      expect(painted(tester), [0, 0, 0, 0, 0]);
    });

    testWidgets('takes taps once open', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(app(updates.add));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tapItem(tester, 3);
      await tester.pumpAndSettle();
      expect(updates, [4]);
      expect(painted(tester), [1, 1, 1, 1, 0]);
    });
  });
}
