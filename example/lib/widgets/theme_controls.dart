import 'package:flutter_rating_bar_example/app/app_settings.dart';
import 'package:material_ui/material_ui.dart';

/// App bar actions: a seed color menu and a light/dark toggle.
class const ThemeControls({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MenuAnchor(
          builder: (context, controller, _) => IconButton(
            tooltip: 'Seed color',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
          ),
          menuChildren: [
            for (final option in AppSettings.seeds)
              MenuItemButton(
                leadingIcon: Icon(
                  option.color == settings.seed
                      ? Icons.circle
                      : Icons.circle_outlined,
                  color: option.color,
                ),
                onPressed: () => settings.seed = option.color,
                child: Text(option.name),
              ),
          ],
        ),
        IconButton(
          tooltip: isDark ? 'Light mode' : 'Dark mode',
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: () =>
              settings.themeMode = isDark ? ThemeMode.light : ThemeMode.dark,
        ),
      ],
    );
  }
}
