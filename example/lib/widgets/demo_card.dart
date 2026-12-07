import 'package:material_ui/material_ui.dart';

/// A titled card wrapping one demo.
class const DemoCard({
  required final String title,
  required final String description,
  required final Widget child,
  final Widget? footer,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Center(child: child),
            if (footer case final footer?) ...[
              const SizedBox(height: 12),
              Center(child: footer),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows a rating value in a compact chip.
class const ValueChip({required final String label, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Chip(label: Text(label), visualDensity: VisualDensity.compact);
}
