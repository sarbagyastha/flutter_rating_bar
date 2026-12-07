import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Options shared by all demos, edited in the settings sheet.
@immutable
class const DemoSettings({
  final Axis direction = Axis.horizontal,
  final bool rtl = false,
  final bool allowHalfRating = true,
  final double itemSize = 44,
  final int itemCount = 5,
  final IconData icon = Icons.star_rounded,
  final RatingUnratedStyle unratedStyle = RatingUnratedStyle.mask,
}) {
  static const icons = <IconData>[
    Icons.star_rounded,
    Icons.favorite_rounded,
    Icons.thumb_up_rounded,
    Icons.local_fire_department_rounded,
    Icons.bolt_rounded,
    Icons.pets_rounded,
    Icons.coffee_rounded,
    Icons.music_note_rounded,
  ];

  TextDirection get textDirection =>
      rtl ? TextDirection.rtl : TextDirection.ltr;

  DemoSettings copyWith({
    Axis? direction,
    bool? rtl,
    bool? allowHalfRating,
    double? itemSize,
    int? itemCount,
    IconData? icon,
    RatingUnratedStyle? unratedStyle,
  }) => DemoSettings(
    direction: direction ?? this.direction,
    rtl: rtl ?? this.rtl,
    allowHalfRating: allowHalfRating ?? this.allowHalfRating,
    itemSize: itemSize ?? this.itemSize,
    itemCount: itemCount ?? this.itemCount,
    icon: icon ?? this.icon,
    unratedStyle: unratedStyle ?? this.unratedStyle,
  );
}

/// Shows a bottom sheet editing [settings]; changes are applied live.
Future<void> showSettingsSheet(
  BuildContext context, {
  required DemoSettings settings,
  required ValueChanged<DemoSettings> onChanged,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) {
    var current = settings;
    return StatefulBuilder(
      builder: (context, setSheetState) {
        void update(DemoSettings value) {
          setSheetState(() => current = value);
          onChanged(value);
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Settings', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                SegmentedButton<Axis>(
                  segments: const [
                    ButtonSegment(
                      value: Axis.horizontal,
                      label: Text('Horizontal'),
                      icon: Icon(Icons.swap_horiz_rounded),
                    ),
                    ButtonSegment(
                      value: Axis.vertical,
                      label: Text('Vertical'),
                      icon: Icon(Icons.swap_vert_rounded),
                    ),
                  ],
                  selected: {current.direction},
                  onSelectionChanged: (value) =>
                      update(current.copyWith(direction: value.single)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Right-to-left'),
                  value: current.rtl,
                  onChanged: (value) => update(current.copyWith(rtl: value)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Allow half ratings'),
                  value: current.allowHalfRating,
                  onChanged: (value) =>
                      update(current.copyWith(allowHalfRating: value)),
                ),
                Text('Item size: ${current.itemSize.round()}'),
                Slider(
                  value: current.itemSize,
                  min: 24,
                  max: 64,
                  divisions: 10,
                  onChanged: (value) =>
                      update(current.copyWith(itemSize: value)),
                ),
                Text('Item count: ${current.itemCount}'),
                Slider(
                  value: current.itemCount.toDouble(),
                  min: 3,
                  max: 10,
                  divisions: 7,
                  onChanged: (value) =>
                      update(current.copyWith(itemCount: value.round())),
                ),
                const SizedBox(height: 8),
                const Text('Unrated style'),
                const SizedBox(height: 8),
                SegmentedButton<RatingUnratedStyle>(
                  segments: [
                    for (final style in RatingUnratedStyle.values)
                      ButtonSegment(value: style, label: Text(style.name)),
                  ],
                  selected: {current.unratedStyle},
                  onSelectionChanged: (value) =>
                      update(current.copyWith(unratedStyle: value.single)),
                ),
                const SizedBox(height: 16),
                const Text('Icon'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final icon in DemoSettings.icons)
                      ChoiceChip(
                        label: Icon(icon, size: 20),
                        selected: current.icon == icon,
                        onSelected: (_) => update(current.copyWith(icon: icon)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  },
);
