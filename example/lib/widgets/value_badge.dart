import 'package:flutter_rating_bar_example/widgets/fade_switcher.dart';
import 'package:material_ui/material_ui.dart';

/// A pill that shows a rating such as "3.5 / 5", animating when it changes.
///
/// It is display chrome only: demos pass in the value they track.
class const ValueBadge({
  required final double value,
  final int max = 5,
  final int fractionDigits = 1,
  final String? label,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final text =
        '${label == null ? '' : '$label  '}'
        '${value.toStringAsFixed(fractionDigits)} / $max';

    return FadeSwitcher(
      value: text,
      scale: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colorScheme.secondaryContainer,
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(
            text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSecondaryContainer,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
