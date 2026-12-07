![FLUTTER RATING BAR](https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/rating_bar_banner.png)

[![Pub](https://img.shields.io/pub/v/flutter_rating_bar.svg)](https://pub.dev/packages/flutter_rating_bar)
[![License](https://img.shields.io/badge/licence-MIT-orange.svg)](https://github.com/sarbagyastha/flutter_rating_bar/blob/main/LICENSE)
[![Web Demo](https://img.shields.io/badge/Web-Demo-blueviolet.svg)](https://sarbagyastha.com.np/flutter_rating_bar/)
[![GitHub stars](https://img.shields.io/github/stars/sarbagyastha/flutter_rating_bar.svg?style=social)](https://github.com/sarbagyastha/flutter_rating_bar)

A fast, fully customizable rating bar for Flutter, with a read-only indicator
that supports any fractional rating and **Material 3 Expressive** shape
morphing and springs.

![DEMO](https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/flutter_rating_bar.gif)

## Features

- Tap, drag, **hover preview** and **keyboard** (arrow keys, Home, End) input
- Any widget, an **icon**, a **shape** (such as `StarBorder`), a **morphing
  Material shape** or separate full/half/empty widgets as items
- **Material 3 Expressive**: shape morph, spring motion (`Springs`), press
  bounce, staggered cascade and `ColorScheme` colors
- A **glow** that follows each item's outline and lights only what is rated
- Whole, half or **any step size** (0.1, 0.25, …), with min and max ratings
- **Controlled** or uncontrolled values, with optional **animated** fill
- Unrated styles: **mask**, **grayscale** (for emoji and images) or
  **opacity**, plus value-based colors
- **Labels** for tooltips, semantics and screen reader announcements
- `RatingFormField` for `Form` validation and `RatingSummary` for app-store
  style breakdowns
- Horizontal or vertical, LTR or RTL, wrapping with spacing
- `RatingBarTheme` or a `ThemeData` extension for app-wide defaults
- Built on [`material_ui`](https://pub.dev/packages/material_ui); expressive
  behavior is opt-in, so non-Material looks still work

### Performance

Each item is a single render object that reads the rating at paint time.
Dragging, hovering and animating only **repaint**: no widget is rebuilt and
`itemBuilder` is not called again. The whole bar shares one gesture detector,
and `.icon`, `.shape` and `.morph` items are painted directly without child
widgets. Springs, glows and morphs only exist while something moves: a
resting bar paints like a static one.

#### [Web Demo](https://sarbagyastha.com.np/flutter_rating_bar/)

## Usage

### Icons and shapes (fastest)

```dart
RatingBar.icon(
  Icons.star_rounded,
  initialRating: 3,
  allowHalfRating: true,
  onRatingUpdate: (rating) => print(rating),
)

RatingBar.shape(
  const StarBorder(innerRadiusRatio: 0.45, pointRounding: 0.2),
  color: Colors.amber,
  onRatingUpdate: (rating) => print(rating),
)
```

### Material 3 Expressive: morphing shapes and springs

`RatingBar.morph` morphs each item from an unrated to a rated
[`MaterialShapes`](https://pub.dev/documentation/material_ui/latest/material_ui/MaterialShapes-class.html)
shape as it fills. A partly rated item takes the in-between shape.

```dart
RatingBar.morph(
  rated: MaterialShapes.sunny,
  unrated: MaterialShapes.circle, // the default
  onRatingUpdate: (rating) => print(rating),
)

RatingBarIndicator.morph(rated: MaterialShapes.heart, rating: 3.5)
```

A `motionScheme` turns on expressive mode for any bar or indicator. `.morph`
uses `RatingMotionScheme.expressive` by default.

```dart
RatingBar.icon(
  Icons.star_rounded,
  motionScheme: RatingMotionScheme.expressive, // or .standard
  staggerDelay: const Duration(milliseconds: 30), // the default cascade
  pressBounce: true, // the default
  onRatingUpdate: (rating) => print(rating),
)
```

In expressive mode:

- Fills and morphs follow the M3
  [`Springs`](https://pub.dev/documentation/material_ui/latest/material_ui/Springs-class.html)
  tokens: spatial springs for shape and scale (they may overshoot), effects
  springs for fill, color and glow (they never do). Override them with
  `spatialSpring` and `effectsSpring`. Springs keep their velocity, so a drag
  or a second tap continues the motion smoothly.
- The pressed item squashes and springs back (`pressBounce`).
- Items that change together cascade in the direction of the change
  (`staggerDelay`).
- Unset colors come from the ambient `ColorScheme`.
- `animationDuration` and `animationCurve` are ignored.
- When the platform asks to reduce motion, everything jumps to its end.

Apply it app-wide with a `ThemeData` extension:

```dart
MaterialApp(
  theme: ThemeData(
    colorScheme: colorScheme,
    extensions: [RatingBarThemeData.expressive(colorScheme)],
  ),
)
```

### Glow

The glow follows each item's outline, lights only the rated part of the bar,
and fades in and out. It shows while dragging and pressing by default.

```dart
RatingBar.icon(
  Icons.favorite_rounded,
  glowStyle: const RatingGlow(
    opacity: 0.3,
    blurRadius: 12,
    showOn: {RatingGlowTrigger.drag, RatingGlowTrigger.hover},
  ),
  onRatingUpdate: (rating) => print(rating),
)
```

### Any widget per item

![Builder](https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/images/mode1.jpg)

```dart
RatingBar.builder(
  initialRating: 3,
  minRating: 1,
  allowHalfRating: true,
  itemPadding: const EdgeInsets.symmetric(horizontal: 4),
  itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
  onRatingUpdate: (rating) => print(rating),
)
```

Different widgets per position work too:

![Per index](https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/images/mode3.jpg)

```dart
RatingBar.builder(
  initialRating: 3,
  unratedStyle: RatingUnratedStyle.grayscale, // keeps multi-color items
  itemBuilder: (context, index) => switch (index) {
    0 => const Icon(Icons.sentiment_very_dissatisfied, color: Colors.red),
    1 => const Icon(Icons.sentiment_dissatisfied, color: Colors.redAccent),
    2 => const Icon(Icons.sentiment_neutral, color: Colors.amber),
    3 => const Icon(Icons.sentiment_satisfied, color: Colors.lightGreen),
    _ => const Icon(Icons.sentiment_very_satisfied, color: Colors.green),
  },
  onRatingUpdate: (rating) => print(rating),
)
```

### Full, half and empty widgets

![Items](https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/images/mode2.jpg)

```dart
RatingBar(
  initialRating: 3,
  allowHalfRating: true,
  items: RatingItems(
    full: Image.asset('assets/heart.png'),
    half: Image.asset('assets/heart_half.png'),
    empty: Image.asset('assets/heart_border.png'),
  ),
  onRatingUpdate: (rating) => print(rating),
)
```

Heart icons are [available here](https://github.com/sarbagyastha/flutter_rating_bar/tree/main/example/assets).

### Controlled value, steps, animation, labels

```dart
RatingBar.icon(
  Icons.star_rounded,
  rating: _rating, // the parent owns the value
  stepSize: 0.25,
  animationDuration: const Duration(milliseconds: 300),
  enableFeedback: true,
  itemLabelBuilder: (index) => const ['Bad', 'Poor', 'Okay', 'Good', 'Great'][index],
  ratedColorBuilder: (rating) => rating < 3 ? Colors.red : Colors.green,
  onHover: (rating) => setState(() => _preview = rating),
  onRatingUpdate: (rating) => setState(() => _rating = rating),
)
```

Leave `onRatingUpdate` null for a read-only bar.

### Indicator

![Indicator](https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/images/indicator.jpg)

```dart
RatingBarIndicator.icon(
  Icons.star,
  rating: 2.75,
  itemSize: 50,
  direction: Axis.vertical,
)
```

Pass `physics` (for example `BouncingScrollPhysics()`) to make a long
indicator scrollable.

### Forms

```dart
Form(
  key: _formKey,
  child: RatingFormField(
    validator: (value) => (value ?? 0) < 1 ? 'Please rate us' : null,
    onSaved: (value) => _rating = value,
  ),
)
```

### Summary

```dart
RatingSummary(counts: {5: 812, 4: 240, 3: 80, 2: 30, 1: 42})
```

### Theme

Use a `ThemeData` extension (see above), or a `RatingBarTheme` widget, which
wins over the extension:

```dart
MaterialApp(
  builder: (context, child) => RatingBarTheme(
    data: const RatingBarThemeData(
      ratedColor: Colors.amber,
      itemSize: 32,
      animationDuration: Duration(milliseconds: 250),
    ),
    child: child!,
  ),
)
```

## Migrating to 5.0

5.0 needs Dart 3.13 and Flutter 3.47 or later. Existing 4.x code still
compiles: renamed APIs are deprecated, not removed. Run `dart fix --apply` to
migrate most of them automatically.

| 4.x | 5.0 |
| --- | --- |
| `RatingWidget(...)` | `RatingItems(...)` (`dart fix`) |
| `ratingWidget:` | `items:` (`dart fix`) |
| `wrapAlignment:` | `alignment:` (`dart fix`) |
| `updateOnDrag:` | `reportWhileDragging:` (`dart fix`) |
| `tapOnlyMode: true` | `enableDrag: false` |
| `ignoreGestures: true` | `onRatingUpdate: null` |
| `glow: false` | `glowStyle: RatingGlow.none` |
| `glowColor:`, `glowRadius:` | `glowStyle: RatingGlow(color: ..., radius: ...)` |

Outside expressive mode, default colors no longer come from the Material
`Theme`. The unrated color defaults to the ambient `IconTheme` color at 38%
opacity, and the glow uses the item color. Use `RatingBarTheme`, pass the
colors, or set a `motionScheme` to take colors from the `ColorScheme`.

The glow now lights only rated items and also shows on press; use
`RatingGlow(showOn: {RatingGlowTrigger.drag})` for drag only.

## Info

See the [API docs](https://pub.dev/documentation/flutter_rating_bar/latest/)
for every property. Request features or report issues
[here](https://github.com/sarbagyastha/flutter_rating_bar/issues).

## License

```
Copyright (c) 2021 Sarbagya Dhaubanjar

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
