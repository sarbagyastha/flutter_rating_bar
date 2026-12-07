// Exercises the deprecated 4.x API on purpose.
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('Read-only RatingBar', () {
    testWidgets('shows fractional ratings', (tester) async {
      await tester.pumpWidget(
        host(const RatingBar.builder(itemBuilder: box, rating: 3.3)),
      );
      final itemFills = fills(tester);
      expect(itemFills.take(3), [1, 1, 1]);
      expect(itemFills[3], closeTo(0.3, 1e-9));
      expect(itemFills[4], 0);
    });

    testWidgets('calls itemBuilder once per item', (tester) async {
      var builds = 0;
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            rating: 2.5,
            itemBuilder: (context, index) {
              builds++;
              return box(context, index);
            },
          ),
        ),
      );
      expect(builds, 5);
    });

    testWidgets('animates rating changes', (tester) async {
      Widget indicator(double rating) => host(
        RatingBar.icon(
          const IconData(0xe838),
          rating: rating,
          animationDuration: const Duration(milliseconds: 200),
        ),
      );
      await tester.pumpWidget(indicator(1));
      await tester.pumpWidget(indicator(4));
      await tester.pump(const Duration(milliseconds: 100));
      expect(shownRating(tester), inExclusiveRange(1, 4));
      await tester.pumpAndSettle();
      expect(shownRating(tester), 4);
    });

    testWidgets('right-to-left reverses the items', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBar.shape(StarBorder(), rating: 1),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getRect(items.at(0)).left,
        greaterThan(tester.getRect(items.at(1)).left),
      );
      expect(renderItems(tester).first.textDirection, TextDirection.rtl);
    });

    testWidgets('exposes the value to semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const RatingBar.icon(
            IconData(0xe838),
            rating: 3.5,
            semanticLabel: 'Average rating',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Average rating'), findsOneWidget);
      expect(tester.getSemantics(find.byType(RatingBar)).value, '3.5 of 5');
      handle.dispose();
    });

    testWidgets('is announced as read-only, not as a disabled slider', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const RatingBar.icon(IconData(0xe838), rating: 3.5)),
      );
      expect(
        tester.getSemantics(find.byType(RatingBar)),
        isSemantics(
          value: '3.5 of 5',
          isReadOnly: true,
          isSlider: false,
          hasEnabledState: false,
          hasIncreaseAction: false,
          hasDecreaseAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('has no glow, gestures or focus', (tester) async {
      await tester.pumpWidget(
        host(const RatingBar.builder(itemBuilder: box, rating: 3.7)),
      );
      expect(renderItems(tester).every((i) => i.glowAnimation == null), isTrue);
      Finder inBar(Type type) => find.descendant(
        of: find.byType(RatingBar),
        matching: find.byType(type),
      );
      expect(inBar(GestureDetector), findsNothing);
      expect(inBar(Focus), findsNothing);
      expect(inBar(MouseRegion), findsNothing);
    });
  });

  group('RatingBarIndicator (deprecated)', () {
    testWidgets('wraps a read-only RatingBar in a scroll view', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const RatingBarIndicator.shape(
            StarBorder(),
            rating: 3.3,
            semanticLabel: 'Average rating',
          ),
        ),
      );
      final bar = tester.widget<RatingBar>(find.byType(RatingBar));
      expect(bar.rating, 3.3);
      expect(bar.onRatingUpdate, isNull);
      expect(bar.semanticLabel, 'Average rating');
      expect(
        find.ancestor(
          of: find.byType(RatingBar),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
      expect(fills(tester)[3], closeTo(0.3, 1e-9));
      handle.dispose();
    });

    testWidgets('maps the default constructor to RatingBar.builder', (
      tester,
    ) async {
      var builds = 0;
      await tester.pumpWidget(
        host(
          RatingBarIndicator(
            rating: 2,
            itemBuilder: (context, index) {
              builds++;
              return box(context, index);
            },
          ),
        ),
      );
      expect(builds, 5);
      expect(fills(tester), [1, 1, 0, 0, 0]);
    });
  });

  group('RatingFormField', () {
    testWidgets('validates and saves', (tester) async {
      final formKey = GlobalKey<FormState>();
      double? saved;
      await tester.pumpWidget(
        host(
          Form(
            key: formKey,
            child: RatingFormField(
              validator: (value) => (value ?? 0) < 2 ? 'Rate at least 2' : null,
              onSaved: (value) => saved = value,
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Rate at least 2'), findsOneWidget);

      await tapItem(tester, 2);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Rate at least 2'), findsNothing);

      formKey.currentState!.save();
      expect(saved, 3);
    });

    testWidgets('reset restores the initial value', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        host(
          Form(
            key: formKey,
            child: RatingFormField(icon: const IconData(0xe838)),
          ),
        ),
      );
      await tapItem(tester, 3);
      expect(shownRating(tester), 4);
      formKey.currentState!.reset();
      await tester.pump();
      await tester.pump();
      expect(shownRating(tester), 0);
    });
  });

  group('RatingSummary', () {
    testWidgets('computes the average and total', (tester) async {
      const summary = RatingSummary(counts: {5: 3, 4: 1});
      expect(summary.total, 4);
      expect(summary.computedAverage, 4.75);
      await tester.pumpWidget(host(summary));
      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('4 ratings'), findsOneWidget);
    });

    testWidgets('handles empty counts', (tester) async {
      await tester.pumpWidget(host(const RatingSummary(counts: {})));
      expect(find.text('0.0'), findsOneWidget);
      expect(find.text('0 ratings'), findsOneWidget);
    });

    testWidgets('groups digits and labels rows', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const RatingSummary(counts: {5: 1000, 1: 234})),
      );
      expect(find.text('1,234 ratings'), findsOneWidget);
      expect(find.bySemanticsLabel('5 stars, 81 percent'), findsOneWidget);
      expect(find.bySemanticsLabel('3 stars, 0 percent'), findsOneWidget);
      handle.dispose();
    });
  });

  group('Deprecated 4.x API', () {
    testWidgets('itemPadding still pads items, from the bar or the theme', (
      tester,
    ) async {
      double gap() =>
          tester.getRect(items.at(1)).left - tester.getRect(items.at(0)).right;

      await tester.pumpWidget(
        host(
          const RatingBar.icon(
            IconData(0xe838),
            itemSize: 20,
            itemPadding: EdgeInsets.symmetric(horizontal: 3),
          ),
        ),
      );
      expect(gap(), 6);

      await tester.pumpWidget(
        host(
          const RatingBarTheme(
            data: RatingBarThemeData(
              itemPadding: EdgeInsets.symmetric(horizontal: 5),
            ),
            child: RatingBar.icon(IconData(0xe838), itemSize: 20),
          ),
        ),
      );
      expect(gap(), 10);
    });

    testWidgets('RatingWidget and ratingWidget still work', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar(
            ratingWidget: const RatingWidget(
              full: SizedBox.square(dimension: 10),
              half: SizedBox.square(dimension: 10),
              empty: SizedBox.square(dimension: 10),
            ),
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 2);
      expect(updates, [3]);
    });

    testWidgets('updateOnDrag maps to reportWhileDragging', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            updateOnDrag: true,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      final gesture = await tester.startGesture(itemPoint(tester, 0));
      await gesture.moveTo(itemPoint(tester, 2, fraction: 0.8));
      await tester.pump();
      expect(updates, [3]);
      await gesture.up();
    });

    testWidgets('tapOnlyMode disables dragging', (tester) async {
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            tapOnlyMode: true,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      final gesture = await tester.startGesture(itemPoint(tester, 0));
      await gesture.moveTo(itemPoint(tester, 3));
      await tester.pump();
      expect(shownRating(tester), 0);
      // Moving past the touch slop cancels the tap, so nothing is committed.
      await gesture.up();
      await tester.pump();
      expect(shownRating(tester), 0);
    });

    testWidgets('ignoreGestures makes the bar read-only', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            ignoreGestures: true,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 3);
      expect(updates, isEmpty);
    });

    testWidgets('glow: false disables the glow', (tester) async {
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            glow: false,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(renderItems(tester).first.glow, RatingGlow.none);
    });

    testWidgets('glowColor and glowRadius map to RatingGlow', (tester) async {
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            glowColor: const Color(0xFF00FF00),
            glowRadius: 6,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(
        renderItems(tester).first.glow,
        const RatingGlow(color: Color(0xFF00FF00), radius: 6),
      );
    });

    testWidgets('wrapAlignment maps to alignment', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: RatingBar.builder(
              itemBuilder: box,
              wrapAlignment: WrapAlignment.end,
              onRatingUpdate: (_) {},
            ),
          ),
        ),
      );
      expect(
        tester.widget<Wrap>(find.byType(Wrap)).alignment,
        WrapAlignment.end,
      );
    });
  });

  group('Unrated styles', () {
    testWidgets('are passed to the items', (tester) async {
      for (final style in RatingUnratedStyle.values) {
        await tester.pumpWidget(
          host(RatingBar.builder(itemBuilder: box, unratedStyle: style)),
        );
        expect(renderItems(tester).first.unratedStyle, style);
      }
    });

    test('provide filters and glyph colors', () {
      const amber = Color(0xFFFFC107);
      const grey = Color(0xFF9E9E9E);
      expect(RatingUnratedStyle.mask.colorFilter(grey), isNotNull);
      expect(RatingUnratedStyle.grayscale.colorFilter(grey), isNotNull);
      expect(RatingUnratedStyle.opacity.colorFilter(grey), isNull);
      expect(
        RatingUnratedStyle.opacity
            .glyphColor(
              ratedColor: amber,
              unratedColor: grey,
              unratedOpacity: 0.5,
            )
            .a,
        closeTo(0.5, 1e-6),
      );
      final gray = RatingUnratedStyle.grayscale.glyphColor(
        ratedColor: amber,
        unratedColor: grey,
        unratedOpacity: 0.5,
      );
      expect(gray.r, closeTo(gray.g, 1e-6));
    });
  });

  test('RatingBarThemeData lerp, merge and equality', () {
    const a = RatingBarThemeData(itemSize: 10);
    const b = RatingBarThemeData(itemSize: 30, unratedOpacity: 0.5);
    expect(a.lerp(b, 0.5).itemSize, 20);
    expect(
      a.merge(b),
      const RatingBarThemeData(itemSize: 10, unratedOpacity: 0.5),
    );
    expect(a, const RatingBarThemeData(itemSize: 10));
    expect(a.hashCode, const RatingBarThemeData(itemSize: 10).hashCode);
  });
}
