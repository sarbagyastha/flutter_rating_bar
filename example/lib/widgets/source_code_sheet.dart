import 'package:flutter/services.dart';
import 'package:flutter_rating_bar_example/gallery/showcase.dart';
import 'package:flutter_rating_bar_example/widgets/dart_highlighter.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet with the source file of [showcase].
///
/// The showcase files are bundled as assets (see `pubspec.yaml`), so the
/// sheet always shows the exact code that runs.
Future<void> showSourceCode(BuildContext context, Showcase showcase) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 960),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.4,
      maxChildSize: 1,
      builder: (context, controller) =>
          SourceCodeSheet(showcase: showcase, scrollController: controller),
    ),
  );
}

class const SourceCodeSheet({
  required final Showcase showcase,
  required final ScrollController scrollController,
  super.key,
}) extends StatefulWidget {
  @override
  State<SourceCodeSheet> createState() => _SourceCodeSheetState();
}

class _SourceCodeSheetState extends State<SourceCodeSheet> {
  late final Future<String> _source = rootBundle.loadString(
    'lib/${widget.showcase.sourcePath}',
  );

  Future<void> _copy() async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: await _source));
    messenger.showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final codeStyle = theme.textTheme.bodySmall!.copyWith(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Menlo', 'Consolas'],
      height: 1.5,
      color: colorScheme.onSurface,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.showcase.title,
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      'lib/${widget.showcase.sourcePath}',
                      style: codeStyle.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: _copy,
                icon: const Icon(Icons.content_copy_rounded, size: 18),
                label: const Text('Copy'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: FutureBuilder<String>(
              future: _source,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('${snapshot.error}'));
                }
                final source = snapshot.data;
                if (source == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SingleChildScrollView(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText.rich(
                      highlightDart(
                        source,
                        style: codeStyle,
                        colorScheme: colorScheme,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
