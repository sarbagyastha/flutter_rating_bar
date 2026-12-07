import 'package:material_ui/material_ui.dart';

/// A named seed color offered by the color picker in the app bar.
class const SeedOption(final String name, final Color color);

/// App-wide appearance settings: light/dark mode and the seed color.
class AppSettings extends ChangeNotifier {
  static const seeds = <SeedOption>[
    SeedOption('Violet', Color(0xFF6750A4)),
    SeedOption('Ocean', Color(0xFF00639B)),
    SeedOption('Teal', Color(0xFF006A60)),
    SeedOption('Forest', Color(0xFF3B6939)),
    SeedOption('Amber', Color(0xFF8B5000)),
    SeedOption('Coral', Color(0xFFB3261E)),
  ];

  ThemeMode _themeMode = ThemeMode.system;
  Color _seed = seeds.first.color;

  ThemeMode get themeMode => _themeMode;
  Color get seed => _seed;

  set themeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    notifyListeners();
  }

  set seed(Color value) {
    if (value == _seed) return;
    _seed = value;
    notifyListeners();
  }
}

/// Makes [AppSettings] available to the widget tree.
class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const new({required AppSettings settings, required super.child, super.key})
    : super(notifier: settings);

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSettingsScope>()!.notifier!;
}
