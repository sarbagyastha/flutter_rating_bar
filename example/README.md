# flutter_rating_bar gallery

A gallery of every `flutter_rating_bar` feature, starting with
**Material 3 Expressive**: shape morphing, spring motion and themes built
from a `ColorScheme`.

```sh
flutter run -d macos   # or chrome, an iOS simulator or an Android device
```

## Finding the code you need

Each card in the app is one feature, and each feature is one file.

- The path of the file is shown at the bottom of every card. Tap
  **View code** to read the file in the app or copy it.
- [`lib/gallery/catalog.dart`](lib/gallery/catalog.dart) lists every section
  and card, with its source path.
- Lines marked `// ▼` point at the rating widget a demo is about.

```
lib/
├── main.dart
├── app/            MaterialApp, theme (registers RatingBarThemeData.expressive)
├── gallery/        navigation shell and catalog.dart, the index of all demos
├── widgets/        gallery chrome only: card, code sheet, value badge
└── showcases/      one file per feature
    ├── expressive/ morph, motion schemes, springs, indicator, theme, glow
    ├── basics/     icon, shape, builder, full/half/empty images
    ├── behavior/   half & step, controlled, limits, callbacks, layout
    ├── styling/    unrated styles, colors by value, labels, scoped theme,
    │               classic (non-spring) motion
    ├── display/    read-only RatingBar, RatingSummary
    └── recipes/    review form, product card, feedback prompt
```

Expressive motion is on for the whole app through one line in
[`lib/app/app_theme.dart`](lib/app/app_theme.dart):

```dart
ThemeData(
  colorScheme: colorScheme,
  extensions: [RatingBarThemeData.expressive(colorScheme)],
)
```

## Branding and launcher icons

- `assets/brand/` holds copies of the package logo and banners from the
  repository's `assets/` folder. The logo is in the app bar, and the
  light or dark banner opens the gallery. Flutter can only bundle assets
  that live inside the app's folder, so these are copies.
- `launcher_icons/` holds the icon sources derived from the logo: full-bleed
  (iOS, web, Android legacy), a rounded tile (macOS, favicon) and a star-only
  Android adaptive foreground. `icons_launcher.yaml` maps them to platforms.
  After changing them, regenerate the platform icons:

  ```sh
  dart run icons_launcher:create
  ```

## Adding a showcase

1. Create a file in the matching `lib/showcases/<section>/` folder, with one
   public widget.
2. Add a `Showcase` entry for it in `lib/gallery/catalog.dart`.
