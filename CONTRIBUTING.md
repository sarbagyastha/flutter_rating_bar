# Contributing

Thanks for helping make `flutter_rating_bar` better! 💛

## Reporting bugs and requesting features

Use the [issue templates](https://github.com/sarbagyastha/flutter_rating_bar/issues/new/choose).
For bugs, a minimal `main.dart` that reproduces the problem is the single most
helpful thing you can include.

## Making a change

1. Fork the repository and branch off `develop`.
2. Set up:

   ```sh
   flutter pub get
   ```

3. Make your change. Run the gallery app to see it in action:

   ```sh
   cd example
   flutter run -d chrome --wasm
   ```

4. Before you push, make sure everything passes:

   ```sh
   dart format .
   flutter analyze
   flutter test
   ```

5. Add an entry to [CHANGELOG.md](CHANGELOG.md) and open a pull request
   against `develop`.

## Guidelines

- **Keep it fast.** Dragging, hovering and animating should only repaint, never
  rebuild. Prefer painting over adding widgets.
- **Don't break users.** Rename or replace APIs with `@Deprecated` and a
  `dart fix` rule (see [lib/fix_data.yaml](lib/fix_data.yaml)) rather than removing
  them.
- **Document public APIs** with dartdoc, and add a gallery card in
  [example/lib/showcases](example/lib/showcases) for user-visible features.
- **Test behavior,** including right-to-left, vertical and keyboard input
  where they apply.

By contributing, you agree that your contributions are licensed under the
[MIT License](LICENSE), and to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
