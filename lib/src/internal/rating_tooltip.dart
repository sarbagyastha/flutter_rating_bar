import 'package:flutter/widgets.dart';

/// A minimal, design-system agnostic tooltip used for item labels.
class const RatingTooltip({
  /// The text shown in the tooltip.
  required final String message,

  /// The widget the tooltip is attached to.
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  /// Creates a tooltip showing [message] on hover or long press.
  this;

  @override
  Widget build(BuildContext context) => RawTooltip(
    semanticsTooltip: null,
    hoverDelay: const Duration(milliseconds: 300),
    tooltipBuilder: (context, animation) => FadeTransition(
      opacity: animation,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xE6303030),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            message,
            style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 12),
          ),
        ),
      ),
    ),
    child: child,
  );
}
