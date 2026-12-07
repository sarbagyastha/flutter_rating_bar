import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('RatingBar tap', () {
    testWidgets('selects the tapped item', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(RatingBar.builder(itemBuilder: box, onRatingUpdate: updates.add)),
      );
      expect(fills(tester), [0, 0, 0, 0, 0]);

      await tapItem(tester, 2);
      expect(updates, [3]);
      expect(fills(tester), [1, 1, 1, 0, 0]);
    });

    testWidgets('half ratings use the tapped half', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            allowHalfRating: true,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 2, fraction: 0.25);
      await tapItem(tester, 3, fraction: 0.75);
      expect(updates, [2.5, 4]);
    });

    testWidgets('right-to-left reads from the right edge', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            allowHalfRating: true,
            onRatingUpdate: updates.add,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      final first = tester.getRect(items.at(0));
      final last = tester.getRect(items.at(4));
      expect(first.left, greaterThan(last.left));

      // The right quarter of the first item is its first half in RTL.
      await tapItem(tester, 1, fraction: 0.75);
      expect(updates, [1.5]);
    });

    testWidgets('vertical bars use the vertical position', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            direction: Axis.vertical,
            allowHalfRating: true,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      final rect = tester.getRect(items.at(1));
      await tester.tapAt(Offset(rect.center.dx, rect.top + rect.height * 0.2));
      expect(updates, [1.5]);
    });

    testWidgets('clamps to min and max rating', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            minRating: 2,
            maxRating: 4,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 0);
      await tapItem(tester, 4);
      expect(updates, [2, 4]);
    });

    testWidgets('tapping the first item clears a rating of 1', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            initialRating: 1,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 0);
      expect(updates, [0]);
    });

    testWidgets('allowClear: false keeps the rating', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            initialRating: 1,
            allowClear: false,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 0);
      expect(updates, [1]);
    });

    testWidgets('stepSize snaps taps', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            stepSize: 0.25,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 1, fraction: 0.3);
      expect(updates, [1.5]);
    });

    testWidgets('itemSpacing gaps resolve to the nearest item', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            itemSpacing: 20,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      final first = tester.getRect(items.at(0));
      final second = tester.getRect(items.at(1));
      expect(second.left - first.right, 20);
      await tester.tapAt(Offset(second.left - 4, first.center.dy));
      expect(updates, [2]);
    });

    testWidgets('callbacks run in start, update, end order', (tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            onRatingStart: () => events.add('start'),
            onRatingUpdate: (v) => events.add('update $v'),
            onRatingEnd: (v) => events.add('end $v'),
          ),
        ),
      );
      await tapItem(tester, 3);
      expect(events, ['start', 'update 4.0', 'end 4.0']);
    });
  });

  group('RatingBar drag', () {
    testWidgets('reports once on release by default', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(RatingBar.builder(itemBuilder: box, onRatingUpdate: updates.add)),
      );
      final gesture = await tester.startGesture(itemPoint(tester, 0));
      for (var i = 1; i <= 3; i++) {
        await gesture.moveTo(itemPoint(tester, i, fraction: 0.8));
        await tester.pump();
      }
      expect(shownRating(tester), 4);
      expect(updates, isEmpty);
      await gesture.up();
      await tester.pump();
      expect(updates, [4]);
    });

    testWidgets('reportWhileDragging reports every change', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            reportWhileDragging: true,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      final gesture = await tester.startGesture(itemPoint(tester, 0));
      for (var i = 1; i <= 3; i++) {
        await gesture.moveTo(itemPoint(tester, i, fraction: 0.8));
        await tester.pump();
      }
      await gesture.up();
      expect(updates, [2, 3, 4, 4]);
    });

    testWidgets('glows while dragging', (tester) async {
      await tester.pumpWidget(
        host(RatingBar.builder(itemBuilder: box, onRatingUpdate: (_) {})),
      );
      final gesture = await tester.startGesture(itemPoint(tester, 0));
      await gesture.moveTo(itemPoint(tester, 2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(renderItems(tester).first.glowAnimation!.value, 1);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(renderItems(tester).first.glowAnimation!.value, 0);
    });

    testWidgets('enableDrag: false ignores drags', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            enableDrag: false,
            onRatingUpdate: updates.add,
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
      expect(updates, isEmpty);
    });

    testWidgets('does not rebuild items while dragging', (tester) async {
      var builds = 0;
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: (context, index) {
              builds++;
              return box(context, index);
            },
            allowHalfRating: true,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      final initialBuilds = builds;
      final start = itemPoint(tester, 0, fraction: 0.1);
      final end = itemPoint(tester, 4, fraction: 0.9);
      final gesture = await tester.startGesture(start);
      for (var i = 1; i <= 20; i++) {
        await gesture.moveTo(Offset.lerp(start, end, i / 20)!);
        await tester.pump();
      }
      expect(shownRating(tester), 5);
      expect(builds, initialBuilds);
      await gesture.up();
      await tester.pump();
      expect(builds, initialBuilds);
    });
  });

  group('RatingBar state', () {
    test('rejects allowHalfRating together with stepSize', () {
      // Not const, so the assert runs at run time rather than compile time.
      RatingBar build({required bool half, double? step}) => RatingBar.icon(
        const IconData(0xe838),
        allowHalfRating: half,
        stepSize: step,
      );
      expect(() => build(half: true, step: 0.25), throwsAssertionError);
      expect(() => build(half: true), returnsNormally);
      expect(() => build(half: false, step: 0.25), returnsNormally);
    });

    testWidgets('null onRatingUpdate makes it read-only', (tester) async {
      await tester.pumpWidget(
        host(const RatingBar.icon(IconData(0xe838), initialRating: 2)),
      );
      await tapItem(tester, 4);
      expect(shownRating(tester), 2);
    });

    testWidgets('initialRating changes reset the value', (tester) async {
      await tester.pumpWidget(
        host(RatingBar.builder(itemBuilder: box, onRatingUpdate: (_) {})),
      );
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            initialRating: 3,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(shownRating(tester), 3);
    });

    testWidgets('controlled rating follows the parent', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            rating: 2,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      // The parent ignores the change, so the bar reverts.
      await tapItem(tester, 4);
      await tester.pump();
      expect(updates, [5]);
      expect(shownRating(tester), 2);

      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            rating: 4,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      expect(shownRating(tester), 4);
    });

    testWidgets('animates value changes', (tester) async {
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            animationDuration: const Duration(milliseconds: 200),
            onRatingUpdate: (_) {},
          ),
        ),
      );
      await tapItem(tester, 4);
      await tester.pump(const Duration(milliseconds: 100));
      expect(shownRating(tester), inExclusiveRange(0, 5));
      await tester.pumpAndSettle();
      expect(shownRating(tester), 5);
    });

    testWidgets('plays haptic feedback when enabled', (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            enableFeedback: true,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      await tapItem(tester, 2);
      expect(
        calls.where((c) => c.method == 'HapticFeedback.vibrate'),
        hasLength(1),
      );
    });
  });

  group('RatingBar keyboard', () {
    Future<List<double>> pumpFocused(
      WidgetTester tester, {
      TextDirection textDirection = TextDirection.ltr,
    }) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            autofocus: true,
            allowHalfRating: true,
            onRatingUpdate: updates.add,
          ),
          textDirection: textDirection,
        ),
      );
      await tester.pump();
      return updates;
    }

    testWidgets('arrow keys step the rating', (tester) async {
      final updates = await pumpFocused(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(updates, [0.5, 1, 0.5, 5, 0]);
    });

    testWidgets('arrow keys are mirrored in RTL', (tester) async {
      final updates = await pumpFocused(
        tester,
        textDirection: TextDirection.rtl,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(updates, [0.5, 0]);
    });
  });

  group('RatingBar hover', () {
    testWidgets('previews and reports the hovered rating', (tester) async {
      final hovers = <double?>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            onHover: hovers.add,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(itemPoint(tester, 2));
      await tester.pump();
      expect(hovers, [3]);
      expect(shownRating(tester), 3);

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(hovers, [3, null]);
      expect(shownRating(tester), 0);
    });
  });

  group('RatingBar semantics and labels', () {
    testWidgets('exposes a slider with labelled value', (tester) async {
      final handle = tester.ensureSemantics();
      const labels = ['Terrible', 'Bad', 'Okay', 'Good', 'Excellent'];
      await tester.pumpWidget(
        hostWithOverlay(
          RatingBar.builder(
            itemBuilder: box,
            initialRating: 4,
            itemLabelBuilder: (index) => labels[index],
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(RatingBar)),
        matchesSemantics(
          isSlider: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          value: '4 of 5, Good',
          increasedValue: '5 of 5, Excellent',
          decreasedValue: '3 of 5, Okay',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('RatingBar item kinds', () {
    testWidgets('RatingItems paints one of three widgets', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar(
            items: const RatingItems(
              full: SizedBox.square(dimension: 10),
              half: SizedBox.square(dimension: 10),
              empty: SizedBox.square(dimension: 10),
            ),
            allowHalfRating: true,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      await tapItem(tester, 1, fraction: 0.2);
      expect(updates, [1.5]);
      expect(fills(tester), [1, 0.5, 0, 0, 0]);
    });

    testWidgets('icon and shape items paint without children', (tester) async {
      await tester.pumpWidget(
        host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RatingBar.icon(IconData(0xe838), initialRating: 2.5),
              RatingBar.shape(StarBorder(), initialRating: 2.5),
            ],
          ),
        ),
      );
      expect(items, findsNWidgets(10));
      for (final item in renderItems(tester)) {
        expect(item.childCount, 0);
        expect(item.glyph, isNotNull);
      }
    });

    testWidgets('ratedColorBuilder receives the shown rating', (tester) async {
      final seen = <double>{};
      await tester.pumpWidget(
        host(
          RatingBar.shape(
            const StarBorder(),
            initialRating: 3,
            ratedColorBuilder: (rating) {
              seen.add(rating);
              return const Color(0xFF00FF00);
            },
          ),
        ),
      );
      expect(seen, {3});
    });

    testWidgets('theme supplies defaults, parameters win', (tester) async {
      await tester.pumpWidget(
        host(
          const RatingBarTheme(
            data: RatingBarThemeData(itemSize: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RatingBar.icon(IconData(0xe838)),
                RatingBar.icon(IconData(0xe838), itemSize: 30),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(items.at(0)), const Size.square(20));
      expect(tester.getSize(items.at(5)), const Size.square(30));
    });
  });

  group('RatingBar taps commit on release', () {
    testWidgets('a held press does not change the rating', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(RatingBar.builder(itemBuilder: box, onRatingUpdate: updates.add)),
      );
      final gesture = await tester.startGesture(itemPoint(tester, 2));
      await tester.pump(const Duration(milliseconds: 300));
      expect(updates, isEmpty);
      expect(shownRating(tester), 0);
      await gesture.up();
      await tester.pump();
      expect(updates, [3]);
      expect(shownRating(tester), 3);
    });

    testWidgets('scrolling a list over the bar leaves the rating alone', (
      tester,
    ) async {
      final updates = <double>[];
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ListView(
              children: [
                const SizedBox(height: 100),
                Center(
                  child: RatingBar.builder(
                    itemBuilder: box,
                    onRatingUpdate: updates.add,
                  ),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(itemPoint(tester, 2));
      // Long enough for the tap recognizer to report the press.
      await tester.pump(const Duration(milliseconds: 150));
      // 60px: past the touch slop, while the bar stays on screen.
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, -6));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(updates, isEmpty);
      expect(shownRating(tester), 0);
    });
  });

  group('RatingBar emptyItemBuilder', () {
    testWidgets('adds an empty child to every item', (tester) async {
      final emptyIndexes = <int>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            emptyItemBuilder: (context, index) {
              emptyIndexes.add(index);
              return const SizedBox.square(dimension: 10);
            },
            rating: 2.5,
          ),
        ),
      );
      expect(emptyIndexes, [0, 1, 2, 3, 4]);
      for (final item in renderItems(tester)) {
        expect(item.childCount, 2);
      }
      expect(fills(tester), [1, 1, 0.5, 0, 0]);
    });

    testWidgets('without it, builder items have a single child', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const RatingBar.builder(itemBuilder: box, rating: 2)),
      );
      expect(renderItems(tester).first.childCount, 1);
    });
  });

  group('RatingBar separatorBuilder', () {
    Widget dot(BuildContext context, int index) =>
        SizedBox(key: ValueKey('dot$index'), width: 12, height: 4);

    testWidgets('places a separator between each pair of items', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            separatorBuilder: dot,
            onRatingUpdate: (_) {},
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        final separator = tester.getRect(find.byKey(ValueKey('dot$i')));
        expect(separator.left, tester.getRect(items.at(i)).right);
        expect(separator.right, tester.getRect(items.at(i + 1)).left);
      }
      expect(find.byKey(const ValueKey('dot4')), findsNothing);
    });

    testWidgets('taps on a separator pick the nearest item', (tester) async {
      final updates = <double>[];
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            separatorBuilder: dot,
            onRatingUpdate: updates.add,
          ),
        ),
      );
      // Just right of the middle of the separator after item 1: item 2 wins.
      final separator = tester.getRect(find.byKey(const ValueKey('dot1')));
      await tester.tapAt(separator.center + const Offset(1, 0));
      await tester.pump();
      expect(updates, [3]);
    });

    testWidgets('separators are not rebuilt by rating changes', (tester) async {
      var builds = 0;
      await tester.pumpWidget(
        host(
          RatingBar.builder(
            itemBuilder: box,
            separatorBuilder: (context, index) {
              builds++;
              return const SizedBox(width: 4);
            },
            onRatingUpdate: (_) {},
          ),
        ),
      );
      expect(builds, 4);
      await tapItem(tester, 3);
      final gesture = await tester.startGesture(itemPoint(tester, 0));
      await gesture.moveTo(itemPoint(tester, 4));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(builds, 4);
    });

    testWidgets('right-to-left keeps separators between the items', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          RatingBar.builder(itemBuilder: box, separatorBuilder: dot),
          textDirection: TextDirection.rtl,
        ),
      );
      final separator = tester.getRect(find.byKey(const ValueKey('dot0')));
      expect(separator.right, tester.getRect(items.at(0)).left);
      expect(separator.left, tester.getRect(items.at(1)).right);
    });
  });
}
