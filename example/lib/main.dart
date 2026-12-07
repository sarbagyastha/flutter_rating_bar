import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_rating_bar_example/home_page.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const RatingBarExampleApp());

class const RatingBarExampleApp({super.key}) extends StatefulWidget {
  @override
  State<RatingBarExampleApp> createState() => _RatingBarExampleAppState();
}

class _RatingBarExampleAppState extends State<RatingBarExampleApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme(Brightness current) => setState(
    () => _themeMode = current == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark,
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Flutter Rating Bar',
    debugShowCheckedModeBanner: false,
    themeMode: _themeMode,
    theme: ThemeData(colorSchemeSeed: Colors.amber),
    darkTheme: ThemeData(
      colorSchemeSeed: Colors.amber,
      brightness: Brightness.dark,
    ),
    // Rating widgets only depend on the widgets layer, so they take their
    // defaults from RatingBarTheme instead of the Material theme.
    builder: (context, child) {
      final colors = Theme.of(context).colorScheme;
      return RatingBarTheme(
        data: RatingBarThemeData(
          ratedColor: Colors.amber,
          unratedColor: colors.onSurface.withValues(alpha: 0.18),
          focusColor: colors.primary,
          glowStyle: const RatingGlow(color: Colors.amber),
          itemSpacing: 4,
          animationDuration: const Duration(milliseconds: 250),
          errorColor: colors.error,
        ),
        child: child!,
      );
    },
    home: HomePage(onToggleTheme: _toggleTheme),
  );
}
