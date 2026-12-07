<a id="top"></a>

<div align="center">

<a href="https://rating.sarbagyastha.com.np/">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/assets/frb-banner-dark.png">
    <img alt="flutter_rating_bar: Customizable Ratings. Any Fraction. Every Platform." src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/assets/frb-banner-light.png">
  </picture>
</a>

[![Pub](https://img.shields.io/pub/v/flutter_rating_bar.svg?logo=dart&color=F59E0B)](https://pub.dev/packages/flutter_rating_bar)
[![Likes](https://img.shields.io/pub/likes/flutter_rating_bar?logo=flutter&color=F59E0B)](https://pub.dev/packages/flutter_rating_bar/score)
[![Points](https://img.shields.io/pub/points/flutter_rating_bar?color=F59E0B)](https://pub.dev/packages/flutter_rating_bar/score)
[![CI](https://github.com/sarbagyastha/flutter_rating_bar/actions/workflows/ci.yaml/badge.svg)](https://github.com/sarbagyastha/flutter_rating_bar/actions/workflows/ci.yaml)
[![License](https://img.shields.io/badge/license-MIT-4F46E5.svg)](https://github.com/sarbagyastha/flutter_rating_bar/blob/main/LICENSE)
[![Web Demo](https://img.shields.io/badge/try-web%20demo-4F46E5.svg)](https://rating.sarbagyastha.com.np/)
[![GitHub stars](https://img.shields.io/github/stars/sarbagyastha/flutter_rating_bar.svg?style=social)](https://github.com/sarbagyastha/flutter_rating_bar)

### ⭐⭐⭐⭐½ &nbsp;Rate anything. Beautifully.

Stars, hearts, emoji, blobs that **morph** into flowers: a fast, fully
customizable rating bar for Flutter with any fraction you like and
**Material 3 Expressive** springs baked in.

<a href="https://rating.sarbagyastha.com.np/expressive"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/demo.webp" alt="Rating bar items morphing from circles into sunny shapes while dragging" width="720"></a>

**[✨ Features](#features)** ·
**[🚀 Quick start](#quick-start)** ·
**[🎨 Gallery](#gallery)** ·
**[🌀 Expressive](#expressive)** ·
**[🧩 Recipes](#recipes)** ·
**[🎛️ Theming](#theming)** ·
**[🔁 Migrating](#migrating)** ·
**[❓ FAQ](#faq)**

**[▶️ Play with the live demo](https://rating.sarbagyastha.com.np/)**

</div>

<details>
<summary><b>📚 Table of contents</b></summary>

- [✨ Features](#features)
- [🚀 Quick start](#quick-start)
- [🎨 Gallery](#gallery)
- [⭐ The building blocks](#building-blocks)
  - [Icons and shapes](#icons-and-shapes)
  - [Any widget per item](#any-widget)
  - [Full, half and empty widgets](#rating-items)
- [🌀 Material 3 Expressive](#expressive)
  - [Morphing shapes](#morph)
  - [Springs and motion](#motion)
  - [Glow](#glow)
- [🎚️ Behavior: steps, control, labels](#behavior)
- [📊 Read-only ratings and summaries](#display)
- [🧩 Recipes: forms and more](#recipes)
- [🎛️ Theming](#theming)
- [⚡ Performance](#performance)
- [🔁 Migrating to 5.0](#migrating)
- [❓ FAQ](#faq)
- [💛 Contributing and license](#license)

</details>

---

<a id="features"></a>

## ✨ Features

| | |
| --- | --- |
| 👆 **Every input** | Tap, drag, **hover preview** and **keyboard** (arrows, Home, End) |
| 🧱 **Any item** | An icon, a `ShapeBorder`, a **morphing Material shape**, any widget, or separate full/half/empty widgets |
| 🌀 **M3 Expressive** | Shape morphing, `Springs` motion, press bounce, staggered cascade and `ColorScheme` colors |
| ✨ **Glow** | Follows each item's outline and lights only what is rated |
| ½ **Any fraction** | Whole, half or **any step** (0.1, 0.25, …), with min and max ratings |
| 🎮 **Controlled or not** | Own the value yourself, or let the bar do it, with optional **animated** fill |
| 🎨 **Unrated styles** | **Mask**, **grayscale** (great for emoji and images), **opacity** or **hidden**, plus value-based colors |
| 🗣️ **Accessible** | Labels for tooltips, semantics and screen reader announcements |
| 📝 **Forms & summaries** | `RatingFormField` with validation and `RatingSummary` app-store breakdowns |
| ↔️ **Any layout** | Horizontal or vertical, LTR or RTL, wrapping with spacing |
| 🎛️ **Themeable** | `RatingBarTheme` or a `ThemeData` extension for app-wide defaults |
| ⚡ **Fast** | One render object per item: dragging and animating only **repaint** |

<p align="right"><a href="#quick-start">next: quick start ↓</a></p>

<a id="quick-start"></a>

## 🚀 Quick start

```sh
flutter pub add flutter_rating_bar
```

```dart
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

RatingBar.icon(
  Icons.star_rounded,
  initialRating: 3,
  allowHalfRating: true,
  onRatingUpdate: (rating) => print(rating), // ⭐ that's it!
)
```

Want it to wiggle? 🪄 Swap in `RatingBar.morph(rated: MaterialShapes.sunny, ...)`.

<a id="gallery"></a>

## 🎨 Gallery

Every screenshot below is a live card in the
[gallery app](https://rating.sarbagyastha.com.np/), with its source
one tap away. Click one to open its section:
[expressive](https://rating.sarbagyastha.com.np/expressive) ·
[basics](https://rating.sarbagyastha.com.np/basics) ·
[behavior](https://rating.sarbagyastha.com.np/behavior) ·
[styling](https://rating.sarbagyastha.com.np/styling) ·
[display](https://rating.sarbagyastha.com.np/display) ·
[recipes](https://rating.sarbagyastha.com.np/recipes).

<table>
  <tr>
    <td width="50%"><a href="https://rating.sarbagyastha.com.np/expressive"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/gallery.webp" alt="Gallery app, light"></a></td>
    <td width="50%"><a href="https://rating.sarbagyastha.com.np/expressive"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/gallery_dark.webp" alt="Gallery app, dark"></a></td>
  </tr>
  <tr>
    <td align="center">☀️ The gallery app</td>
    <td align="center">🌙 …and after dark</td>
  </tr>
  <tr>
    <td><a href="https://rating.sarbagyastha.com.np/basics"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/basics.webp" alt="Icons, shapes, widgets and images"></a></td>
    <td><a href="https://rating.sarbagyastha.com.np/expressive"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/motion.webp" alt="Motion schemes, glow and expressive indicator"></a></td>
  </tr>
  <tr>
    <td align="center"><a href="https://rating.sarbagyastha.com.np/basics">⭐ Icons, shapes, widgets, images</a></td>
    <td align="center"><a href="https://rating.sarbagyastha.com.np/expressive">🌀 Springs, glow, cascades</a></td>
  </tr>
  <tr>
    <td><a href="https://rating.sarbagyastha.com.np/behavior"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/behavior.webp" alt="Half ratings, labels, colors and limits"></a></td>
    <td><a href="https://rating.sarbagyastha.com.np/recipes"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/recipes.webp" alt="Review form, product card and feedback prompt"></a></td>
  </tr>
  <tr>
    <td align="center"><a href="https://rating.sarbagyastha.com.np/behavior">🎚️ Halves, steps, labels, colors</a></td>
    <td align="center"><a href="https://rating.sarbagyastha.com.np/recipes">🧩 Ready-made recipes</a></td>
  </tr>
</table>

---

<a id="building-blocks"></a>

## ⭐ The building blocks

Five ways to describe your items, from fastest to most flexible. The
fifth, `.morph`, lives under [Morphing shapes](#morph).

<a id="icons-and-shapes"></a>

### 🔷 Icons and shapes (fastest)

`.icon` and `.shape` paint directly, with no child widgets at all.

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

<a id="any-widget"></a>

### 🧸 Any widget per item

```dart
RatingBar.builder(
  initialRating: 3,
  minRating: 1,
  allowHalfRating: true,
  itemSpacing: 8,
  itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
  onRatingUpdate: (rating) => print(rating),
)
```

Different widgets per position work too. 😡 → 😍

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

Each face a choice of its own? `fillMode: RatingFillMode.single` lights only
the picked item instead of every item up to it.

```dart
const moods = ['angry', 'sad', 'meh', 'happy', 'thrilled'];

RatingBar.builder(
  fillMode: RatingFillMode.single, // 🙂 alone, not 😡😕😐🙂
  unratedStyle: RatingUnratedStyle.grayscale,
  itemLabelBuilder: (index) => moods[index],
  itemBuilder: (context, index) => Text(['😡', '😕', '😐', '🙂', '😍'][index]),
  // Ratings start at 1, so the picked item is rating - 1.
  onRatingUpdate: (rating) => print(moods[rating.toInt() - 1]),
)
```

Want your own empty look instead of a tinted copy? Add `emptyItemBuilder`;
a partly rated item shows both, split at the fill. Put anything between items
with `separatorBuilder`.

```dart
RatingBar.builder(
  itemBuilder: (context, _) => const Icon(Icons.favorite, color: Colors.pink),
  emptyItemBuilder: (context, _) =>
      const Icon(Icons.favorite_border, color: Colors.pink),
  separatorBuilder: (context, _) => const Text('·'),
  itemSpacing: 4,
  onRatingUpdate: (rating) => print(rating),
)
```

<a id="rating-items"></a>

### 💖 Full, half and empty widgets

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

The heart icons are
[available here](https://github.com/sarbagyastha/flutter_rating_bar/tree/main/example/assets).

<p align="right"><a href="#top">back to top ↑</a></p>

---

<a id="expressive"></a>

## 🌀 Material 3 Expressive

<a href="https://rating.sarbagyastha.com.np/expressive"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/morph.webp" alt="RatingBar.morph showcase"></a>

<a id="morph"></a>

### 🌸 Morphing shapes

`RatingBar.morph` morphs each item from an unrated to a rated
[`MaterialShapes`](https://pub.dev/documentation/material_ui/latest/material_ui/MaterialShapes-class.html)
shape as it fills. A partly rated item takes the in-between shape. 🫧 → 🌼

```dart
RatingBar.morph(
  rated: MaterialShapes.sunny,
  unrated: MaterialShapes.circle, // the default
  onRatingUpdate: (rating) => print(rating),
)

// No onRatingUpdate: a read-only display of any fraction.
RatingBar.morph(rated: MaterialShapes.heart, rating: 3.5)
```

<a id="motion"></a>

### 🏀 Springs and motion

A `motionScheme` turns on expressive mode for any bar, read-only or not. `.morph`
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

<details>
<summary><b>🔬 What exactly changes in expressive mode?</b></summary>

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
- When the platform asks to reduce motion, everything jumps to its end. ♿

</details>

Apply it app-wide with a `ThemeData` extension:

```dart
MaterialApp(
  theme: ThemeData(
    colorScheme: colorScheme,
    extensions: [RatingBarThemeData.expressive(colorScheme)],
  ),
)
```

<a id="glow"></a>

### ✨ Glow

The glow hugs each item's outline, lights only the rated part of the bar, and
fades in and out. It shows while dragging and pressing by default.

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

<p align="right"><a href="#top">back to top ↑</a></p>

---

<a id="behavior"></a>

## 🎚️ Behavior: steps, control, labels

```dart
RatingBar.icon(
  Icons.star_rounded,
  rating: _rating, // 🎮 the parent owns the value
  itemCount: 10, // a 10-point scale
  minRating: 1, // can't go below one item
  maxRating: 9, // …or above nine
  stepSize: 0.25, // ¼ steps
  animationDuration: const Duration(milliseconds: 300),
  enableFeedback: true,
  itemLabelBuilder: (index) => '${index + 1} of 10', // tooltips + screen readers
  ratedColorBuilder: (rating) => rating < 5 ? Colors.red : Colors.green,
  onHover: (rating) => setState(() => _preview = rating),
  onRatingUpdate: (rating) => setState(() => _rating = rating),
)
```

Set `enableDrag: false` for tap-only input, and `reportWhileDragging: true`
to get `onRatingUpdate` on every drag step instead of only on release.

> 💡 Leave `onRatingUpdate` null for a read-only bar: pass `rating` and it
> shows any fraction, such as 3.7.

<a id="display"></a>

## 📊 Read-only ratings and summaries

<a href="https://rating.sarbagyastha.com.np/display"><img src="https://raw.githubusercontent.com/sarbagyastha/flutter_rating_bar/main/screenshots/display.webp" alt="Read-only RatingBar and RatingSummary"></a>

```dart
RatingBar.icon(
  Icons.star,
  rating: 2.75, // any fraction; no onRatingUpdate means read-only
  itemSize: 50,
  direction: Axis.vertical,
  semanticLabel: 'Average rating',
)

RatingSummary(counts: {5: 812, 4: 240, 3: 80, 2: 30, 1: 42})
```

Read-only bars have no gestures, glow, hover cursor or focus, and are
announced as a read-only value ("2.75 of 5").

<a id="recipes"></a>

## 🧩 Recipes: forms and more

`RatingFormField` plugs straight into a `Form`, validation and all. 📝

```dart
Form(
  key: _formKey,
  child: RatingFormField(
    validator: (value) => (value ?? 0) < 1 ? 'Please rate us' : null,
    onSaved: (value) => _rating = value,
  ),
)
```

Need inspiration? The gallery's
[recipes](https://github.com/sarbagyastha/flutter_rating_bar/tree/main/example/lib/showcases/recipes)
include a review form, a product card and a feedback prompt, ready to copy.

<a id="theming"></a>

## 🎛️ Theming

Use a `ThemeData` extension ([see above](#motion)), or a `RatingBarTheme`
widget, which wins over the extension:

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

Built on [`material_ui`](https://pub.dev/packages/material_ui), but expressive
behavior is opt-in, so non-Material looks work just as well. 🎨

<a id="performance"></a>

## ⚡ Performance

> 🏎️ **Fast by design.** Each item is a single render object that reads the
> rating at paint time. Dragging, hovering and animating only **repaint**: no
> widget is rebuilt and `itemBuilder` is not called again.

The whole bar shares one gesture detector, and `.icon`, `.shape` and `.morph`
items are painted directly without child widgets. Springs, glows and morphs
only exist while something moves: a resting bar paints like a static one. 😴

<p align="right"><a href="#top">back to top ↑</a></p>

---

<a id="migrating"></a>

## 🔁 Migrating to 5.0

5.0 needs Dart 3.13 and Flutter 3.47 or later. Existing 4.x code still
compiles: renamed APIs are deprecated, not removed. Run this and let the robots
do the work: 🤖

```sh
dart fix --apply
```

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
| `itemPadding: EdgeInsets.symmetric(horizontal: 4)` | `itemSpacing: 8` (wrap the bar in `Padding` for outer space) |
| `RatingBarIndicator(...)` | `RatingBar.builder(...)` without `onRatingUpdate` |
| `RatingBarIndicator.icon/.shape/.morph` | `RatingBar.icon/.shape/.morph` without `onRatingUpdate` |

<details>
<summary><b>🎨 Color and glow changes</b></summary>

Outside expressive mode, default colors no longer come from the Material
`Theme`. The unrated color defaults to the ambient `IconTheme` color at 38%
opacity, and the glow uses the item color. Use `RatingBarTheme`, pass the
colors, or set a `motionScheme` to take colors from the `ColorScheme`.

The glow now lights only rated items and also shows on press; use
`RatingGlow(showOn: {RatingGlowTrigger.drag})` for drag only.

</details>

<a id="faq"></a>

## ❓ FAQ

<details>
<summary><b>How do I show a rating without letting users change it?</b></summary>

Leave `onRatingUpdate` null on any `RatingBar` and pass `rating`. It shows any
fraction, such as 3.7. (`RatingBarIndicator` still works but is deprecated.)

</details>

<details>
<summary><b>How do I allow half stars, or finer steps?</b></summary>

`allowHalfRating: true` for halves, or `stepSize: 0.1` (any value) for finer
steps. Read-only bars show any fraction out of the box.

</details>

<details>
<summary><b>My emoji or images look washed out when unrated.</b></summary>

Use `unratedStyle: RatingUnratedStyle.grayscale` to keep multi-color items
recognizable, or `.opacity` to fade them (tune it with `unratedOpacity`).

</details>

<details>
<summary><b>How do I hide the unrated items?</b></summary>

`unratedStyle: RatingUnratedStyle.hidden` paints only the rated part. Hidden
items keep their space, so a rating of 3 out of 5 shows three stars and taps
still reach the other two.

</details>

<details>
<summary><b>Can items be wider than they are tall?</b></summary>

Yes: `itemExtent: Size(40, 16)` overrides the square `itemSize`, for pills,
bars or other wide widgets. Icons and shapes stay square and centered.

</details>

<details>
<summary><b>Can a rating map to text or enum values?</b></summary>

Ratings are doubles, so index into your own list:
`values[rating.toInt() - 1]`. Add `itemLabelBuilder` to show the same names
as tooltips and to announce them to screen readers, and
`fillMode: RatingFillMode.single` if only the chosen item should light up.

</details>

<details>
<summary><b>Does it work right-to-left, vertically, or with a keyboard?</b></summary>

Yes, yes and yes. It follows the ambient `Directionality`, takes
`direction: Axis.vertical`, and responds to arrow keys, Home and End with a
focus ring.

</details>

<details>
<summary><b>Where is the full API?</b></summary>

See the [API docs](https://pub.dev/documentation/flutter_rating_bar/latest/)
for every property.

</details>

<a id="license"></a>

## 💛 Contributing and license

Found a bug or dreaming up a feature?
[Open an issue](https://github.com/sarbagyastha/flutter_rating_bar/issues),
pull requests are welcome too. And if this package made your app a little more
delightful, a ⭐ on [GitHub](https://github.com/sarbagyastha/flutter_rating_bar)
or a 👍 on [pub.dev](https://pub.dev/packages/flutter_rating_bar) goes a long
way.

Released under the [MIT License](https://github.com/sarbagyastha/flutter_rating_bar/blob/main/LICENSE).

<div align="center">

Made with ⭐⭐⭐⭐⭐ and a lot of springs.

</div>
