import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/demos/expressive_demos.dart';
import 'package:flutter_rating_bar_example/demos/input_demos.dart';
import 'package:flutter_rating_bar_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Slider;

void main() {
  testWidgets('renders the demos and rates with a tap', (tester) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const RatingBarExampleApp());
    await tester.pumpAndSettle();

    expect(find.text('Flutter Rating Bar'), findsOneWidget);
    expect(find.byType(RatingBar), findsWidgets);
    expect(find.byType(RatingBarIndicator), findsWidgets);
    expect(find.byType(RatingSummary), findsOneWidget);
    expect(tester.takeException(), isNull);

    final builderDemo = find.byType(BuilderDemo);
    Finder inBuilderDemo(Finder finder) =>
        find.descendant(of: builderDemo, matching: finder);
    expect(inBuilderDemo(find.text('Rating: 3.0')), findsOneWidget);

    // Tap the right end of the last item of the builder demo's bar.
    final rect = tester.getRect(inBuilderDemo(find.byType(RatingBar)));
    await tester.tapAt(rect.centerRight - const Offset(4, 0));
    await tester.pumpAndSettle();
    expect(inBuilderDemo(find.text('Rating: 5.0')), findsOneWidget);
  });

  testWidgets('vertical, RTL and many items lay out without errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const RatingBarExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vertical'));
    await tester.tap(find.text('Right-to-left'));
    await tester.drag(find.byType(Slider).last, const Offset(600, 0));
    await tester.tap(find.text('grayscale'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(RatingBar).first)),
      TextDirection.rtl,
    );
    expect(
      tester.widget<RatingBar>(find.byType(RatingBar).first).direction,
      Axis.vertical,
    );
  });

  testWidgets('the M3 Expressive morph demo morphs on tap', (tester) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const RatingBarExampleApp());
    await tester.pumpAndSettle();

    final morphDemo = find.byType(MorphDemo);
    Finder inMorphDemo(Finder finder) =>
        find.descendant(of: morphDemo, matching: finder);
    expect(inMorphDemo(find.text('Rating: 3.0')), findsOneWidget);

    final rect = tester.getRect(inMorphDemo(find.byType(RatingBar)));
    await tester.tapAt(rect.centerRight - const Offset(4, 0));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(inMorphDemo(find.text('Heart')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(inMorphDemo(find.text('Rating: 5.0')), findsOneWidget);
  });
}
