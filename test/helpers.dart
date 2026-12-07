import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_item.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hosts [child] with the minimal widget ancestors rating widgets need.
Widget host(Widget child, {TextDirection textDirection = TextDirection.ltr}) =>
    MediaQuery(
      data: const MediaQueryData(),
      child: Directionality(
        textDirection: textDirection,
        child: Center(child: child),
      ),
    );

/// Like [host], with an [Overlay] for tooltips. Only pump it once.
Widget hostWithOverlay(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Overlay(
      initialEntries: [OverlayEntry(builder: (_) => Center(child: child))],
    ),
  ),
);

/// A plain item for builder tests.
Widget box(BuildContext context, int index) => const SizedBox.square(
  dimension: 10,
  child: ColoredBox(color: Color(0xFFFFC107)),
);

final Finder items = find.byType(RatingItem);

/// The render objects of all rating items, in index order.
List<RenderRatingItem> renderItems(WidgetTester tester) =>
    tester.renderObjectList<RenderRatingItem>(items).toList()
      ..sort((a, b) => a.index.compareTo(b.index));

/// The rating currently painted by the items.
double shownRating(WidgetTester tester) =>
    renderItems(tester).first.rating.value;

/// The fill of every item.
List<double> fills(WidgetTester tester) => [
  for (final item in renderItems(tester))
    itemFill(item.rating.value, item.index),
];

/// Taps item [index] at [fraction] of its width (from the left edge).
Future<void> tapItem(
  WidgetTester tester,
  int index, {
  double fraction = 0.5,
}) async {
  final rect = tester.getRect(items.at(index));
  await tester.tapAt(Offset(rect.left + rect.width * fraction, rect.center.dy));
  await tester.pump();
}

/// The global position at [fraction] of item [index].
Offset itemPoint(WidgetTester tester, int index, {double fraction = 0.5}) {
  final rect = tester.getRect(items.at(index));
  return Offset(rect.left + rect.width * fraction, rect.center.dy);
}
