import 'package:flutter/gestures.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/app/gallery_app.dart';
import 'package:flutter_rating_bar_example/gallery/catalog.dart';
import 'package:flutter_rating_bar_example/gallery/gallery_page.dart';
import 'package:flutter_rating_bar_example/showcases/expressive/hero_morph.dart';
import 'package:flutter_rating_bar_example/showcases/styling/labels.dart';
import 'package:flutter_rating_bar_example/widgets/brand.dart';
import 'package:flutter_rating_bar_example/widgets/source_code_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpGallery(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GalleryApp());
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the Expressive section with a rail on wide screens', (
    tester,
  ) async {
    await pumpGallery(tester, const Size(1400, 2400));

    expect(find.text('Flutter Rating Bar'), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Material 3 Expressive'), findsOneWidget);
    expect(find.byType(HeroMorph), findsOneWidget);
    expect(find.byType(BrandLogo), findsOneWidget);
    expect(find.byType(BrandBanner), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the banner follows the theme brightness', (tester) async {
    await pumpGallery(tester, const Size(1400, 2400));
    String bannerAsset() {
      final image = tester.widget<Image>(
        find.descendant(
          of: find.byType(BrandBanner),
          matching: find.byType(Image),
        ),
      );
      return (image.image as AssetImage).assetName;
    }

    expect(bannerAsset(), 'assets/brand/frb-banner-light.png');
    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();
    expect(bannerAsset(), 'assets/brand/frb-banner-dark.png');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the banner is shown on the first section only', (tester) async {
    await pumpGallery(tester, const Size(1400, 2400));
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Basics'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BrandBanner), findsNothing);
  });

  testWidgets('uses a navigation bar on narrow screens', (tester) async {
    await pumpGallery(tester, const Size(400, 900));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every section renders without errors', (tester) async {
    await pumpGallery(tester, const Size(1400, 4000));

    for (final section in gallerySections) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text(section.label),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(section.headline), findsWidgets);
      for (final showcase in section.showcases) {
        expect(find.text(showcase.title), findsWidgets);
      }
      expect(tester.takeException(), isNull, reason: section.label);
    }
  });

  group('routes', () {
    Future<GoRouter> pumpAt(WidgetTester tester, String location) async {
      tester.view.physicalSize = const Size(1400, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // A new key per location: a reused app would keep its first router.
      await tester.pumpWidget(
        GalleryApp(key: ValueKey(location), initialLocation: location),
      );
      await tester.pumpAndSettle();
      return GoRouter.of(tester.element(find.byType(GalleryPage)));
    }

    String location(GoRouter router) =>
        router.routerDelegate.currentConfiguration.uri.path;

    testWidgets('every section has its own path', (tester) async {
      for (final section in gallerySections) {
        final router = await pumpAt(tester, section.path);
        expect(location(router), section.path);
        expect(find.text(section.headline), findsWidgets);
        expect(tester.takeException(), isNull, reason: section.path);
      }
    });

    testWidgets('the root and unknown paths open the first section', (
      tester,
    ) async {
      for (final path in ['/', '/nope']) {
        final router = await pumpAt(tester, path);
        expect(location(router), '/expressive', reason: path);
        expect(find.text('Material 3 Expressive'), findsOneWidget);
      }
    });

    testWidgets('picking a destination updates the path', (tester) async {
      final router = await pumpAt(tester, '/expressive');
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Recipes'),
        ),
      );
      await tester.pumpAndSettle();
      expect(location(router), '/recipes');
      expect(
        find.text('Complete patterns you can copy into an app.'),
        findsOneWidget,
      );
    });

    testWidgets('the browser tab title names the section', (tester) async {
      await pumpAt(tester, '/display');
      expect(
        tester.widget<Title>(find.byType(Title).last).title,
        'Display · Flutter Rating Bar',
      );
    });
  });

  testWidgets('tapping the hero bar updates the rating', (tester) async {
    await pumpGallery(tester, const Size(1400, 2400));

    final hero = find.byType(HeroMorph);
    Finder inHero(Finder finder) => find.descendant(of: hero, matching: finder);
    expect(inHero(find.text('3.5')), findsOneWidget);

    // The first bar is the hero; the rest are its one-item shape pickers.
    final bar = tester.getRect(inHero(find.byType(RatingBar)).first);
    await tester.tapAt(bar.centerRight - const Offset(4, 0));
    await tester.pumpAndSettle();

    expect(inHero(find.text('5.0')), findsOneWidget);
  });

  testWidgets('hovering back and forth quickly does not duplicate keys', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Labels())),
      ),
    );

    final bar = tester.getRect(find.byType(RatingBar));
    Offset item(int i) =>
        Offset(bar.left + bar.width * (i + 0.5) / 5, bar.center.dy);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: item(2));
    for (final i in [1, 2, 1, 2, 3, 2]) {
      await mouse.moveTo(item(i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('"View code" shows the showcase source', (tester) async {
    await pumpGallery(tester, const Size(1400, 2400));

    await tester.tap(find.text('View code').first);
    await tester.pumpAndSettle();

    expect(find.byType(SourceCodeSheet), findsOneWidget);
    expect(
      find.textContaining('class const HeroMorph', findRichText: true),
      findsOneWidget,
    );
  });
}
