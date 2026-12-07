import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/rating_fill_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolvePosition', () {
    const size = Size(40, 40);
    List<ItemHit> row(Offset point, {double gap = 0}) => [
      for (var i = 0; i < 5; i++)
        (index: i, local: point - Offset(i * (40 + gap), 0), size: size),
    ];

    test('finds the item under the pointer and the fraction', () {
      final hit = resolvePosition(
        row(const Offset(90, 20)),
        axis: Axis.horizontal,
        rtl: false,
      )!;
      expect(hit.index, 2);
      expect(hit.fraction, closeTo(0.25, 1e-9));
    });

    test('mirrors the fraction in RTL', () {
      final hit = resolvePosition(
        row(const Offset(90, 20)),
        axis: Axis.horizontal,
        rtl: true,
      )!;
      expect(hit.fraction, closeTo(0.75, 1e-9));
    });

    test('snaps gaps onto the nearest item', () {
      // Gap of 20 between items: x = 45 is 5px right of item 0.
      final hit = resolvePosition(
        row(const Offset(45, 20), gap: 20),
        axis: Axis.horizontal,
        rtl: false,
      )!;
      expect(hit.index, 0);
      expect(hit.fraction, 1);
    });

    test('uses the vertical axis for vertical bars', () {
      final hit = resolvePosition(
        [
          (index: 0, local: const Offset(5, 30), size: size),
          (index: 1, local: const Offset(5, -10), size: size),
        ],
        axis: Axis.vertical,
        rtl: true,
      )!;
      expect(hit.index, 0);
      expect(hit.fraction, closeTo(0.75, 1e-9));
    });

    test('returns null without items', () {
      expect(
        resolvePosition(const [], axis: Axis.horizontal, rtl: false),
        isNull,
      );
    });
  });

  group('tapValue', () {
    double tap(
      int index,
      double fraction, {
      double step = 1,
      double current = 0,
      double min = 0,
      double max = 5,
      bool allowClear = true,
      bool clearOnAnyItem = false,
    }) => tapValue(
      index: index,
      fraction: fraction,
      step: step,
      current: current,
      min: min,
      max: max,
      allowClear: allowClear,
      clearOnAnyItem: clearOnAnyItem,
    );

    test('whole steps select the full tapped item', () {
      expect(tap(2, 0.1), 3);
      expect(tap(2, 0), 3);
      expect(tap(2, 1), 3);
    });

    test('half steps depend on the tapped half', () {
      expect(tap(2, 0.3, step: 0.5), 2.5);
      expect(tap(2, 0.7, step: 0.5), 3);
    });

    test('arbitrary steps', () {
      expect(tap(1, 0.3, step: 0.25), 1.5);
      expect(tap(1, 0.31, step: 0.1), 1.4);
      expect(tap(0, 0, step: 0.1), 0.1);
    });

    test('clamps to min and max', () {
      expect(tap(0, 0.5, min: 2), 2);
      expect(tap(4, 0.5, max: 3), 3);
    });

    test('tapping the first item within its rating clears it', () {
      expect(tap(0, 0.5, current: 1), 0);
      expect(tap(0, 0.5, current: 0.5, step: 0.5), 0);
      expect(tap(0, 0.5, current: 2), 1);
      expect(tap(0, 0.5, current: 1, allowClear: false), 1);
      expect(tap(0, 0.5, current: 1, min: 1), 1);
    });

    test('clearOnAnyItem clears when tapping the current value', () {
      expect(tap(2, 0.5, current: 3, clearOnAnyItem: true), 0);
      expect(tap(2, 0.5, current: 2, clearOnAnyItem: true), 3);
    });
  });

  group('dragValue and stepValue', () {
    test('drag rounds to the nearest step', () {
      double drag(int index, double fraction, double step) => dragValue(
        index: index,
        fraction: fraction,
        step: step,
        min: 0,
        max: 5,
      );
      expect(drag(2, 0.4, 1), 2);
      expect(drag(2, 0.6, 1), 3);
      expect(drag(2, 0.3, 0.5), 2.5);
      expect(drag(4, 1, 1), 5);
    });

    test('step snaps and clamps', () {
      expect(stepValue(current: 2.5, delta: 1, step: 1, min: 0, max: 5), 4);
      expect(
        stepValue(current: 4.75, delta: 0.25, step: 0.25, min: 0, max: 5),
        5,
      );
      expect(
        stepValue(current: 0.2, delta: -0.5, step: 0.5, min: 0, max: 5),
        0,
      );
    });
  });

  test('itemFill', () {
    expect(itemFill(3.3, 2), 1);
    expect(itemFill(3.3, 3), closeTo(0.3, 1e-9));
    expect(itemFill(3.3, 4), 0);
  });

  test('itemFill in single mode fills only the item the rating is in', () {
    double single(double rating, int index) =>
        itemFill(rating, index, mode: RatingFillMode.single);
    expect([for (var i = 0; i < 5; i++) single(3, i)], [0, 0, 1, 0, 0]);
    expect([for (var i = 0; i < 5; i++) single(2.5, i)], [0, 0, 0.5, 0, 0]);
    expect([for (var i = 0; i < 5; i++) single(0, i)], [0, 0, 0, 0, 0]);
    expect(single(0.1 + 0.2 + 2.7, 2), 1);
    expect(single(0.1 + 0.2 + 2.7, 3), 0);
  });

  test('formatRating', () {
    expect(formatRating(3), '3');
    expect(formatRating(3.5), '3.5');
    expect(formatRating(0.1 + 0.2), '0.3');
    expect(formatRating(3.25), '3.25');
  });

  test('effectiveStep', () {
    expect(effectiveStep(allowHalfRating: false), 1);
    expect(effectiveStep(allowHalfRating: true), 0.5);
    expect(effectiveStep(allowHalfRating: true, stepSize: 0.1), 0.1);
  });
}
