## 5.0.0
A from-scratch rewrite on modern Dart (primary constructors, records, patterns)
focused on performance and Material 3 Expressive, with 4.x code still
compiling.

**Requirements**
* Dart `^3.13.0`, Flutter `>=3.47.0`.
* Built on `material_ui` (`^1.11.0`): shapes, springs, `Tooltip`,
  `LinearProgressIndicator`, `ColorScheme` and theme tokens come from it
  instead of hand-rolled copies. Expressive behavior is opt-in, so non-Material
  looks are still possible.

**Material 3 Expressive**
* `RatingBar.morph`: items morph from an
  unrated to a rated `MaterialShapes` shape (for example `circle` to `sunny`)
  as they fill. A partly rated item takes the in-between shape and a blended
  color.
* `motionScheme: RatingMotionScheme.standard | .expressive` on every bar
  and the theme turns on expressive mode: item fills and morphs are
  driven by the `Springs` tokens, keep their velocity when interrupted, and
  jump when the platform asks to reduce motion. `.morph` defaults to
  `expressive`.
* `spatialSpring` and `effectsSpring` override the scheme's springs.
* `pressBounce`: the pressed item squashes and springs back.
* `staggerDelay`: items that change together cascade (30ms apart by default).
* In expressive mode, unset colors come from the ambient `ColorScheme`
  (`primary`, `surfaceContainerHighest`, `secondary` for focus).
* `RatingBarThemeData` is a `ThemeExtension`, so it can live in
  `ThemeData.extensions`; `RatingBarThemeData.expressive(colorScheme)` sets up
  colors and springs in one call.
* `MaterialShapes`, `RoundedPolygon`, `CornerRounding` and `Springs` are
  re-exported.

**Glow**
* The glow follows each item's outline (shape, icon glyph or widget
  silhouette) instead of a circle, lights only the rated part of the bar in
  proportion to the fill, fades in and out (on a spring in expressive mode),
  and takes its color from `ratedColorBuilder` when set.
* `RatingGlow.opacity` and `RatingGlow.showOn` (`drag`, `press`, `hover`,
  `focus`; drag and press by default).

**Performance**
* Each item is a single render object that reads the rating at paint time:
  dragging, hovering and animating only repaint. No widgets are rebuilt and
  `itemBuilder` is not called again.
* One gesture detector per bar instead of one per item, no `Material` wrapper,
  and layer reuse for clipping, color filters and glows.
* New `.icon` and `.shape` constructors paint glyphs directly without child
  widgets.

**New**
* `RatingBar.icon` and `RatingBar.shape`.
* A `RatingBar` without `onRatingUpdate` is a read-only display of any
  fractional `rating` (such as 3.7), with `semanticLabel` and read-only
  semantics instead of a disabled slider.
* Controlled `rating` on `RatingBar`.
* `stepSize` for any rating increment. `allowHalfRating` remains as a
  shortcut for `stepSize: 0.5`; setting both is an assertion error.
* Keyboard support (arrow keys, Home, End) with a focus ring, plus `focusNode`,
  `autofocus` and `focusColor`.
* Hover preview with `onHover`, `hoverPreview` and `mouseCursor`.
* Animated fill with `animationDuration` and `animationCurve`.
* `enableFeedback` for haptics, plus `onRatingStart` and `onRatingEnd`.
* `itemLabelBuilder` for Material tooltips, semantics and announcements.
* `ratedColorBuilder` for value-based colors.
* `unratedStyle` (`mask`, `grayscale`, `opacity`) and `unratedOpacity`.
* `itemSpacing` and `runSpacing`, plus `separatorBuilder` for any widget
  between items.
* `emptyItemBuilder` on `RatingBar.builder`: a separate widget for the
  unrated part of each item.
* `allowClear` and `clearOnAnyItem`.
* `fillMode: RatingFillMode.single` fills only the item the rating falls in,
  for scales where each item is a choice, such as mood faces
  ([#69](https://github.com/sarbagyastha/flutter_rating_bar/issues/69)).
* `RatingUnratedStyle.hidden` paints only the rated part; hidden items keep
  their space and still take taps
  ([#72](https://github.com/sarbagyastha/flutter_rating_bar/issues/72)).
* `itemExtent` (a `Size`) for items that are not square; `itemSize` stays a
  number for square items
  ([#55](https://github.com/sarbagyastha/flutter_rating_bar/issues/55)).
* Slider semantics with increase and decrease actions.
* `RatingFormField`, `RatingSummary` (with Material `LinearProgressIndicator`
  bars and `TextTheme` styles), and `RatingBarTheme` with
  `RatingBarThemeData`.

**Docs**
* New branding, a redesigned README, and fresh screenshots (including an
  animated demo) generated from the gallery app; they are also listed on
  pub.dev.

**Fixes**
* `updateOnDrag` reported a stale value.
* Taps ignored vertical direction, RTL and padding when picking a half rating.
* Drag ignored wrapped runs and spacing.
* `maxRating` was not applied to taps.

**Deprecated** (still working, removal planned for 6.0.0; `dart fix --apply`
migrates the renames)
* `RatingWidget` → `RatingItems`; `ratingWidget` → `items`.
* `wrapAlignment` → `alignment`; `updateOnDrag` → `reportWhileDragging`.
* `tapOnlyMode` → `enableDrag: false`; `ignoreGestures` → `onRatingUpdate: null`.
* `glow`, `glowColor` and `glowRadius` → `glowStyle: RatingGlow(...)`.
* `itemPadding` (on `RatingBar`, `RatingFormField` and `RatingBarThemeData`)
  → `itemSpacing` for the gap between items; wrap the bar in a `Padding` for
  space around it.
* `RatingBarIndicator` → `RatingBar` without `onRatingUpdate` (`.icon`,
  `.shape` and `.morph` keep their names; the default constructor becomes
  `RatingBar.builder`). `RatingBarIndicator` now wraps a read-only
  `RatingBar`.

**Behavior changes**
* `onRatingUpdate` is now optional; null makes the bar read-only.
* A tap sets the rating when the finger lifts, not when it touches down, so
  scrolling a list that starts on a bar no longer changes its rating.
* Outside expressive mode, default colors no longer come from the Material
  theme. The unrated color defaults to the `IconTheme` color at 38% opacity;
  use `RatingBarTheme`, or a `motionScheme` for `ColorScheme` colors.
* The default `animationCurve` is `Easing.standard`.
* The glow no longer lights unrated items, and also shows on press.
* In RTL, read-only bars (and `RatingBarIndicator`) fill from the right
  instead of mirroring the item widgets.
* `itemPadding` now accepts any `EdgeInsetsGeometry` (it is deprecated, see
  above).
* `itemSize` and `itemPadding` are now nullable so that the theme can supply
  them; the defaults are unchanged.
* The example app was rebuilt from scratch.

## 4.0.1
* Cleaned up deprecation warnings.

## 4.0.0
* Migrate to null safety.

## 3.2.0+1
* **FIXED** user could rate below `minRating` on tap mode [Issue #40](https://github.com/sarbagyastha/flutter_rating_bar/issues/40).
* **IMPROVEMENT** user can rate half values in tap mode too (previously it was only possible with drag gesture) [Issue #36](https://github.com/sarbagyastha/flutter_rating_bar/issues/36).
* Exposed `wrapAlignment` property for `RatingBar` [Issue #28](https://github.com/sarbagyastha/flutter_rating_bar/issues/28).

## 3.2.0
**Breaking Changes**
`RatingBar` is divided into `RatingBar()` and `RatingBar.builder()`.

## 3.1.0
* Tapping on the first rating item will reset the rating to 0, if the current rating is 1. [Issue #33](https://github.com/sarbagyastha/flutter_rating_bar/issues/33)
* Added `updateOnDrag` flag for **RatingBar** widget.
* **FIXED** `unratedColor` not working for colors with alpha [Issue #15](https://github.com/sarbagyastha/flutter_rating_bar/issues/15).

## 3.0.1+1
* Added `minRating` and `maxRating` properties to `RatingBar`.

## 3.0.0+1
* **FIXED** Issue with scrollable views [Issue #18](https://github.com/sarbagyastha/flutter_rating_bar/issues/18).
* **FIXED** `unratedColor` not working for colors with alpha [Issue #15](https://github.com/sarbagyastha/flutter_rating_bar/issues/15).

## 3.0.0
**Breaking Changes**
This version requires `flutter >= 1.9`.

* Removed `alpha` property, as alpha vale can be provided directly with `unratedColor`.
* Adjusted some default behaviours for size and unratedColor.
* **FIXED** Issue while using RatingWidget in RTL mode.
* Improved dart docs

## 2.0.0+2
* **Fixed** Issue with `unratedColor` being null. [Issue #13 & #14](https://github.com/sarbagyastha/flutter_rating_bar/issues/13)
* **Fixed** `alpha` property behaving in opposite manner.

## 2.0.0+1
* Added `unratedColor` property. [Issue #12](https://github.com/sarbagyastha/flutter_rating_bar/issues/12)

## 2.0.0
**Breaking Changes**

* `FlutterRatingBar` is renamed to `RatingBar` and `FlutterRatingBarIndicator` to `RatingBarIndicator`.
* `itemBuilder` is introduced. Now you can use any widget as items with Rating Bar.  
* Improved RTL Mode.
* Vertical Mode.
* Glow while rating.

## 1.3.0+1
* **FIXED** Rating Indicator not switching to RTL mode.

## 1.3.0
* **FEATURE ADDED** Added Support for RTL Mode [Issue #5](https://github.com/sarbagyastha/flutter_rating_bar/issues/5)
* **FIXED** Fixed issue with allowHalfRating [Issue #6](https://github.com/sarbagyastha/flutter_rating_bar/issues/6)


## 1.2.0
* **FIXED** [Issue #2](https://github.com/sarbagyastha/flutter_rating_bar/issues/2).

## 1.1.0

* [ignoreGestures](https://pub.dartlang.org/documentation/flutter_rating_bar/latest/flutter_rating_bar/FlutterRatingBar/ignoreGestures.html) property added to FlutterRatingBar as per [#1](https://github.com/sarbagyastha/flutter_rating_bar/issues/1) by @Skquark.
* [tapOnlyMode](https://pub.dartlang.org/documentation/flutter_rating_bar/latest/flutter_rating_bar/FlutterRatingBar/tapOnlyMode.html) property added to FlutterRatingBar.
* Readme updated with customization images and links to api docs.

## 1.1.0

* FlutterRatingBar is also fully customizable as Indicator now.
* Readme updated with customization examples.
* Dart-complaint docs added.
* [Breaking Change] size property in FlutterRatingBar is changed to itemSize for the sake of consistency.

## 1.0.0

* Initial release
