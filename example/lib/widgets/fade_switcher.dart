import 'package:material_ui/material_ui.dart';

/// Cross-fades [child] whenever [value] changes.
///
/// A plain `AnimatedSwitcher` keyed by the value throws "Duplicate keys
/// found" when the value goes A → B → A faster than the transition (for
/// example while hovering or dragging a rating bar), because the old "A" is
/// still fading out when the new "A" arrives. Keying each change with an
/// increasing serial number keeps every key unique.
class const FadeSwitcher({
  required final Object? value,
  required final Widget child,
  final Duration duration = const Duration(milliseconds: 180),
  final bool scale = false,
  super.key,
}) extends StatefulWidget {
  @override
  State<FadeSwitcher> createState() => _FadeSwitcherState();
}

class _FadeSwitcherState extends State<FadeSwitcher> {
  int _serial = 0;

  @override
  void didUpdateWidget(FadeSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _serial++;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: widget.duration,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: widget.scale
            ? ScaleTransition(scale: animation, child: child)
            : child,
      ),
      child: KeyedSubtree(key: ValueKey(_serial), child: widget.child),
    );
  }
}
