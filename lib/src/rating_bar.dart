// The deprecated 4.x parameters are still honored here on purpose.
// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_item.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/internal/rating_tooltip.dart';
import 'package:flutter_rating_bar/src/internal/rating_value_animator.dart';
import 'package:flutter_rating_bar/src/rating_bar_theme.dart';
import 'package:flutter_rating_bar/src/rating_glow.dart';
import 'package:flutter_rating_bar/src/rating_items.dart';
import 'package:flutter_rating_bar/src/rating_unrated_style.dart';

/// Builds the label of the item at `index`, used for semantics, tooltips and
/// keyboard announcements.
typedef RatingLabelBuilder = String Function(int index);

/// A widget that lets users pick a rating.
///
/// There are four ways to describe the items:
///
/// * [RatingBar.icon]: an icon glyph, painted directly (fastest);
/// * [RatingBar.shape]: any [ShapeBorder], such as [StarBorder];
/// * [RatingBar.builder]: any widget, masked for the unrated portion;
/// * [RatingBar.new]: three widgets ([RatingItems]) for full, half and empty.
///
/// Users can tap, drag, hover (pointer devices) and use the keyboard (arrow
/// keys, Home and End). Set [onRatingUpdate] to null for a read-only bar, or
/// use `RatingBarIndicator` to display arbitrary fractional values.
///
/// The bar is uncontrolled by default: it starts at [initialRating] and keeps
/// its own value. Pass [rating] to control it from the parent instead.
class RatingBar extends StatefulWidget {
  /// Creates a rating bar from a set of [items].
  const new({
    this.onRatingUpdate,
    RatingItems? items,
    @Deprecated(
      'Use items instead. '
      'This parameter will be removed in 6.0.0.',
    )
    RatingItems? ratingWidget,
    this.rating,
    this.initialRating = 0,
    this.minRating = 0,
    this.maxRating,
    this.itemCount = 5,
    this.itemSize,
    this.itemPadding,
    this.itemSpacing,
    this.runSpacing = 0,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.alignment,
    this.allowHalfRating = false,
    this.stepSize,
    this.enableDrag = true,
    this.reportWhileDragging = false,
    this.allowClear = true,
    this.clearOnAnyItem = false,
    this.glowStyle,
    this.unratedColor,
    this.unratedStyle,
    this.unratedOpacity,
    this.ratedColorBuilder,
    this.itemLabelBuilder,
    this.animationDuration,
    this.animationCurve,
    this.enableFeedback,
    this.onRatingStart,
    this.onRatingEnd,
    this.onHover,
    this.hoverPreview = true,
    this.mouseCursor,
    this.focusNode,
    this.autofocus = false,
    this.focusColor,
    @Deprecated(
      'Use alignment instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.wrapAlignment,
    @Deprecated(
      'Set enableDrag to false instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.tapOnlyMode = false,
    @Deprecated(
      'Use reportWhileDragging instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.updateOnDrag = false,
    @Deprecated(
      'Set onRatingUpdate to null instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.ignoreGestures = false,
    @Deprecated(
      'Use glowStyle: RatingGlow.none instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.glow = true,
    @Deprecated(
      'Use glowStyle: RatingGlow(color: ...) instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.glowColor,
    @Deprecated(
      'Use glowStyle: RatingGlow(radius: ...) instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.glowRadius,
    super.key,
  }) : assert(
         items != null || ratingWidget != null,
         'Provide items (or the deprecated ratingWidget).',
       ),
       assert(
         items == null || ratingWidget == null,
         'Provide either items or the deprecated ratingWidget, not both.',
       ),
       assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       assert(stepSize == null || stepSize > 0, 'stepSize must be positive.'),
       assert(minRating >= 0, 'minRating must not be negative.'),
       assert(
         maxRating == null ||
             (maxRating >= minRating && maxRating <= itemCount),
         'maxRating must be within [minRating, itemCount].',
       ),
       _items = items ?? ratingWidget,
       _itemBuilder = null,
       _glyph = null,
       _shape = null,
       _color = null;

  /// Creates a rating bar whose items are built by [_itemBuilder].
  ///
  /// The unrated portion of each item is drawn according to [unratedStyle]
  /// (by default a silhouette in [unratedColor]).
  const new builder({
    required IndexedWidgetBuilder this._itemBuilder,
    this.onRatingUpdate,
    this.rating,
    this.initialRating = 0,
    this.minRating = 0,
    this.maxRating,
    this.itemCount = 5,
    this.itemSize,
    this.itemPadding,
    this.itemSpacing,
    this.runSpacing = 0,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.alignment,
    this.allowHalfRating = false,
    this.stepSize,
    this.enableDrag = true,
    this.reportWhileDragging = false,
    this.allowClear = true,
    this.clearOnAnyItem = false,
    this.glowStyle,
    this.unratedColor,
    this.unratedStyle,
    this.unratedOpacity,
    this.ratedColorBuilder,
    this.itemLabelBuilder,
    this.animationDuration,
    this.animationCurve,
    this.enableFeedback,
    this.onRatingStart,
    this.onRatingEnd,
    this.onHover,
    this.hoverPreview = true,
    this.mouseCursor,
    this.focusNode,
    this.autofocus = false,
    this.focusColor,
    @Deprecated(
      'Use alignment instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.wrapAlignment,
    @Deprecated(
      'Set enableDrag to false instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.tapOnlyMode = false,
    @Deprecated(
      'Use reportWhileDragging instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.updateOnDrag = false,
    @Deprecated(
      'Set onRatingUpdate to null instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.ignoreGestures = false,
    @Deprecated(
      'Use glowStyle: RatingGlow.none instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.glow = true,
    @Deprecated(
      'Use glowStyle: RatingGlow(color: ...) instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.glowColor,
    @Deprecated(
      'Use glowStyle: RatingGlow(radius: ...) instead. '
      'This parameter will be removed in 6.0.0.',
    )
    this.glowRadius,
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       assert(stepSize == null || stepSize > 0, 'stepSize must be positive.'),
       assert(minRating >= 0, 'minRating must not be negative.'),
       assert(
         maxRating == null ||
             (maxRating >= minRating && maxRating <= itemCount),
         'maxRating must be within [minRating, itemCount].',
       ),
       _items = null,
       _glyph = null,
       _shape = null,
       _color = null;

  /// Creates a rating bar that paints [icon] directly, without child widgets.
  ///
  /// This is the fastest variant. [_color] defaults to
  /// [RatingBarThemeData.ratedColor], then amber.
  const new icon(
    IconData icon, {
    this._color,
    this.onRatingUpdate,
    this.rating,
    this.initialRating = 0,
    this.minRating = 0,
    this.maxRating,
    this.itemCount = 5,
    this.itemSize,
    this.itemPadding,
    this.itemSpacing,
    this.runSpacing = 0,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.alignment,
    this.allowHalfRating = false,
    this.stepSize,
    this.enableDrag = true,
    this.reportWhileDragging = false,
    this.allowClear = true,
    this.clearOnAnyItem = false,
    this.glowStyle,
    this.unratedColor,
    this.unratedStyle,
    this.unratedOpacity,
    this.ratedColorBuilder,
    this.itemLabelBuilder,
    this.animationDuration,
    this.animationCurve,
    this.enableFeedback,
    this.onRatingStart,
    this.onRatingEnd,
    this.onHover,
    this.hoverPreview = true,
    this.mouseCursor,
    this.focusNode,
    this.autofocus = false,
    this.focusColor,
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       assert(stepSize == null || stepSize > 0, 'stepSize must be positive.'),
       assert(minRating >= 0, 'minRating must not be negative.'),
       assert(
         maxRating == null ||
             (maxRating >= minRating && maxRating <= itemCount),
         'maxRating must be within [minRating, itemCount].',
       ),
       _glyph = icon,
       _shape = null,
       _itemBuilder = null,
       _items = null,
       wrapAlignment = null,
       tapOnlyMode = false,
       updateOnDrag = false,
       ignoreGestures = false,
       glow = true,
       glowColor = null,
       glowRadius = null;

  /// Creates a rating bar that paints the outer path of [shape], for example
  /// `StarBorder(points: 5, innerRadiusRatio: 0.4, pointRounding: 0.2)`.
  ///
  /// Shapes are vector-crisp at any size and need no fonts or assets.
  const new shape(
    ShapeBorder shape, {
    this._color,
    this.onRatingUpdate,
    this.rating,
    this.initialRating = 0,
    this.minRating = 0,
    this.maxRating,
    this.itemCount = 5,
    this.itemSize,
    this.itemPadding,
    this.itemSpacing,
    this.runSpacing = 0,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.alignment,
    this.allowHalfRating = false,
    this.stepSize,
    this.enableDrag = true,
    this.reportWhileDragging = false,
    this.allowClear = true,
    this.clearOnAnyItem = false,
    this.glowStyle,
    this.unratedColor,
    this.unratedStyle,
    this.unratedOpacity,
    this.ratedColorBuilder,
    this.itemLabelBuilder,
    this.animationDuration,
    this.animationCurve,
    this.enableFeedback,
    this.onRatingStart,
    this.onRatingEnd,
    this.onHover,
    this.hoverPreview = true,
    this.mouseCursor,
    this.focusNode,
    this.autofocus = false,
    this.focusColor,
    super.key,
  }) : assert(itemCount > 0, 'itemCount must be positive.'),
       assert(itemSize == null || itemSize > 0, 'itemSize must be positive.'),
       assert(stepSize == null || stepSize > 0, 'stepSize must be positive.'),
       assert(minRating >= 0, 'minRating must not be negative.'),
       assert(
         maxRating == null ||
             (maxRating >= minRating && maxRating <= itemCount),
         'maxRating must be within [minRating, itemCount].',
       ),
       _glyph = null,
       _shape = shape,
       _itemBuilder = null,
       _items = null,
       wrapAlignment = null,
       tapOnlyMode = false,
       updateOnDrag = false,
       ignoreGestures = false,
       glow = true,
       glowColor = null,
       glowRadius = null;

  /// Called with the new rating when the user changes it.
  ///
  /// While dragging it is only called on release, unless
  /// [reportWhileDragging] is set. When null, the bar is read-only.
  final ValueChanged<double>? onRatingUpdate;

  /// The rating to show, for a bar controlled by its parent.
  ///
  /// When non-null, the bar always shows this value and reports changes
  /// through [onRatingUpdate]; the parent is expected to rebuild with the new
  /// value. When null, the bar keeps its own value, starting at
  /// [initialRating].
  final double? rating;

  /// The starting rating of an uncontrolled bar.
  ///
  /// Changing it resets the bar to the new value.
  final double initialRating;

  /// The smallest rating the user can pick. Defaults to 0.
  final double minRating;

  /// The largest rating the user can pick. Defaults to [itemCount].
  final double? maxRating;

  /// {@template flutterRatingBar.itemCount}
  /// The number of items. Defaults to 5.
  /// {@endtemplate}
  final int itemCount;

  /// {@template flutterRatingBar.itemSize}
  /// Width and height of each item.
  ///
  /// Defaults to [RatingBarThemeData.itemSize], then 40.
  /// {@endtemplate}
  final double? itemSize;

  /// {@template flutterRatingBar.itemPadding}
  /// Padding around each item. Defaults to [RatingBarThemeData.itemPadding],
  /// then none.
  /// {@endtemplate}
  final EdgeInsetsGeometry? itemPadding;

  /// {@template flutterRatingBar.itemSpacing}
  /// Space between items along the main axis.
  ///
  /// Defaults to [RatingBarThemeData.itemSpacing], then 0.
  /// {@endtemplate}
  final double? itemSpacing;

  /// Space between runs when the items wrap onto multiple lines.
  final double runSpacing;

  /// {@template flutterRatingBar.direction}
  /// The axis along which the items are laid out. Defaults to horizontal.
  /// {@endtemplate}
  final Axis direction;

  /// {@template flutterRatingBar.textDirection}
  /// The reading direction; right-to-left reverses the items and fills them
  /// from the right. Defaults to the ambient [Directionality].
  /// {@endtemplate}
  final TextDirection? textDirection;

  /// How the items are placed in the main axis. Defaults to
  /// [WrapAlignment.start].
  final WrapAlignment? alignment;

  /// Whether half ratings can be picked. Ignored when [stepSize] is set.
  final bool allowHalfRating;

  /// The rating increment, for example 0.25 or 0.1.
  ///
  /// Defaults to 0.5 when [allowHalfRating] is set, otherwise 1.
  final double? stepSize;

  /// Whether the rating can be changed by dragging. Defaults to true.
  final bool enableDrag;

  /// Whether [onRatingUpdate] is called on every change while dragging,
  /// rather than once on release.
  final bool reportWhileDragging;

  /// Whether tapping the first item while the rating is within it clears the
  /// rating (down to [minRating]). Defaults to true, as in 4.x.
  final bool allowClear;

  /// When [allowClear] is set, also clear when tapping any item at its
  /// current value, not only the first one.
  final bool clearOnAnyItem;

  /// The glow painted behind items while dragging.
  ///
  /// Defaults to [RatingBarThemeData.glowStyle], then [RatingGlow.new].
  final RatingGlow? glowStyle;

  /// {@template flutterRatingBar.unratedColor}
  /// Color of the unrated portion of items.
  ///
  /// Defaults to [RatingBarThemeData.unratedColor], then the ambient
  /// [IconTheme] color at 38% opacity.
  /// {@endtemplate}
  final Color? unratedColor;

  /// {@template flutterRatingBar.unratedStyle}
  /// How the unrated portion of items is drawn. Defaults to
  /// [RatingUnratedStyle.mask].
  /// {@endtemplate}
  final RatingUnratedStyle? unratedStyle;

  /// {@template flutterRatingBar.unratedOpacity}
  /// Opacity used by [RatingUnratedStyle.opacity]. Defaults to 0.3.
  /// {@endtemplate}
  final double? unratedOpacity;

  /// {@template flutterRatingBar.ratedColorBuilder}
  /// Picks the rated color from the current rating, for example red for low
  /// and green for high ratings.
  ///
  /// It replaces the glyph color of `.icon` and `.shape` items and tints the
  /// rated portion of builder items. It is ignored for [RatingItems].
  /// {@endtemplate}
  final Color Function(double rating)? ratedColorBuilder;

  /// Labels each item, for example "Poor" to "Excellent".
  ///
  /// Labels are used in semantics, shown as tooltips on hover or long press,
  /// and announced on keyboard changes.
  final RatingLabelBuilder? itemLabelBuilder;

  /// {@template flutterRatingBar.animationDuration}
  /// Duration of the fill animation when the value changes, except while
  /// dragging. Defaults to [RatingBarThemeData.animationDuration], then none.
  /// {@endtemplate}
  final Duration? animationDuration;

  /// {@template flutterRatingBar.animationCurve}
  /// Curve of the fill animation. Defaults to [Curves.easeOut].
  /// {@endtemplate}
  final Curve? animationCurve;

  /// Whether a haptic selection click is played when the value changes.
  ///
  /// Defaults to [RatingBarThemeData.enableFeedback], then false.
  final bool? enableFeedback;

  /// Called when the user starts interacting (tap down or drag start).
  final VoidCallback? onRatingStart;

  /// Called with the committed rating when an interaction ends.
  final ValueChanged<double>? onRatingEnd;

  /// Called with the rating under the mouse pointer, or null when it leaves.
  final ValueChanged<double?>? onHover;

  /// Whether hovering with a mouse previews the rating. Defaults to true.
  final bool hoverPreview;

  /// The mouse cursor over the bar. Defaults to [SystemMouseCursors.click].
  final MouseCursor? mouseCursor;

  /// An optional focus node for keyboard interaction.
  final FocusNode? focusNode;

  /// Whether the bar requests focus when first built.
  final bool autofocus;

  /// Color of the keyboard focus ring.
  ///
  /// Defaults to [RatingBarThemeData.focusColor], then the ambient
  /// [IconTheme] color.
  final Color? focusColor;

  /// Former name of [alignment].
  @Deprecated(
    'Use alignment instead. '
    'This parameter will be removed in 6.0.0.',
  )
  final WrapAlignment? wrapAlignment;

  /// Former inverse of [enableDrag].
  @Deprecated(
    'Set enableDrag to false instead. '
    'This parameter will be removed in 6.0.0.',
  )
  final bool tapOnlyMode;

  /// Former name of [reportWhileDragging].
  @Deprecated(
    'Use reportWhileDragging instead. '
    'This parameter will be removed in 6.0.0.',
  )
  final bool updateOnDrag;

  /// Former way to make the bar read-only.
  @Deprecated(
    'Set onRatingUpdate to null instead. '
    'This parameter will be removed in 6.0.0.',
  )
  final bool ignoreGestures;

  /// Former way to disable the glow.
  @Deprecated(
    'Use glowStyle: RatingGlow.none instead. '
    'This parameter will be removed in 6.0.0.',
  )
  final bool glow;

  /// Former glow color.
  @Deprecated(
    'Use glowStyle: RatingGlow(color: ...) instead. '
    'This parameter will be removed in 6.0.0.',
  )
  final Color? glowColor;

  /// Former glow radius.
  @Deprecated(
    'Use glowStyle: RatingGlow(radius: ...) instead. '
    'This parameter will be removed in 6.0.0.',
  )
  final double? glowRadius;

  final RatingItems? _items;
  final IndexedWidgetBuilder? _itemBuilder;
  final IconData? _glyph;
  final ShapeBorder? _shape;
  final Color? _color;

  /// Whether the user can change the rating.
  bool get interactive => onRatingUpdate != null && !ignoreGestures;

  @override
  State<RatingBar> createState() => _RatingBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('rating', rating, defaultValue: null))
      ..add(DoubleProperty('initialRating', initialRating, defaultValue: 0))
      ..add(IntProperty('itemCount', itemCount, defaultValue: 5))
      ..add(DoubleProperty('stepSize', stepSize, defaultValue: null))
      ..add(EnumProperty('direction', direction, defaultValue: Axis.horizontal))
      ..add(
        FlagProperty('interactive', value: interactive, ifFalse: 'read-only'),
      );
  }
}

class _RatingBarState extends State<RatingBar>
    with SingleTickerProviderStateMixin {
  late final RatingValueAnimator _animator;

  /// The value the items paint: the hover preview, or the animated value.
  final _shown = ValueNotifier<double>(0);

  /// The committed value, used for semantics.
  final _committed = ValueNotifier<double>(0);
  final _glowing = ValueNotifier<bool>(false);
  final _focused = ValueNotifier<bool>(false);
  final _registry = RatingItemRegistry();

  FocusNode? _ownFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'RatingBar'));

  RatingBarThemeData _theme = const RatingBarThemeData();
  TextDirection _textDirection = TextDirection.ltr;
  double? _hover;
  double? _dragValue;
  bool _dragging = false;
  bool _interacting = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.rating ?? widget.initialRating;
    _committed.value = initial;
    _shown.value = initial;
    _animator = RatingValueAnimator(vsync: this, initialValue: initial);
    _animator.value.addListener(_syncShown);
  }

  @override
  void didUpdateWidget(RatingBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controlled = widget.rating;
    if (controlled != null) {
      if (_dragValue == null && controlled != _committed.value) {
        _setCommitted(controlled);
      }
    } else if (oldWidget.initialRating != widget.initialRating) {
      _setCommitted(widget.initialRating);
    }
    if (!widget.interactive) _clearHover();
  }

  @override
  void dispose() {
    _animator.dispose();
    _shown.dispose();
    _committed.dispose();
    _glowing.dispose();
    _focused.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  // Resolved configuration.

  bool get _rtl => _textDirection == TextDirection.rtl;

  double get _step => effectiveStep(
    allowHalfRating: widget.allowHalfRating,
    stepSize: widget.stepSize,
  );

  double get _min => widget.minRating;

  double get _max => widget.maxRating ?? widget.itemCount.toDouble();

  bool get _enableDrag => widget.enableDrag && !widget.tapOnlyMode;

  bool get _reportWhileDragging =>
      widget.reportWhileDragging || widget.updateOnDrag;

  Duration get _duration =>
      widget.animationDuration ?? _theme.animationDuration ?? Duration.zero;

  Curve get _curve =>
      widget.animationCurve ?? _theme.animationCurve ?? Curves.easeOut;

  bool get _feedback => widget.enableFeedback ?? _theme.enableFeedback ?? false;

  // Value plumbing.

  void _syncShown() => _shown.value = _hover ?? _animator.value.value;

  void _setCommitted(double value) {
    _committed.value = value;
    _animator.animateTo(value, duration: _duration, curve: _curve);
  }

  void _commit(double value) {
    if (value != _committed.value && _feedback) {
      unawaited(HapticFeedback.selectionClick());
    }
    _setCommitted(value);
    widget.onRatingUpdate?.call(value);
    _restoreControlledValue();
  }

  /// A controlled bar reverts to [RatingBar.rating] when the parent does not
  /// accept the change.
  void _restoreControlledValue() {
    if (widget.rating == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final controlled = widget.rating;
      if (!mounted || controlled == null || _dragValue != null) return;
      if (controlled != _committed.value) _setCommitted(controlled);
    });
  }

  void _start() {
    if (_interacting) return;
    _interacting = true;
    widget.onRatingStart?.call();
  }

  void _end(double value) {
    if (!_interacting) return;
    _interacting = false;
    widget.onRatingEnd?.call(value);
  }

  ResolvedPosition? _resolve(Offset globalPosition) =>
      _registry.resolve(globalPosition, axis: widget.direction, rtl: _rtl);

  double _tapValue(ResolvedPosition position, {bool allowClear = true}) =>
      tapValue(
        index: position.index,
        fraction: position.fraction,
        step: _step,
        current: _committed.value,
        min: _min,
        max: _max,
        allowClear: allowClear && widget.allowClear,
        clearOnAnyItem: widget.clearOnAnyItem,
      );

  // Tap.

  void _handleTapDown(TapDownDetails details) {
    final position = _resolve(details.globalPosition);
    if (position == null) return;
    _start();
    _commit(_tapValue(position));
  }

  void _handleTapUp(TapUpDetails details) => _end(_committed.value);

  void _handleTapCancel() => _end(_committed.value);

  // Drag.

  void _handleDragStart(DragStartDetails details) {
    _dragging = true;
    _start();
    _clearHover();
    _glowing.value = true;
    _updateDrag(details.globalPosition);
  }

  void _handleDragUpdate(DragUpdateDetails details) =>
      _updateDrag(details.globalPosition);

  void _updateDrag(Offset globalPosition) {
    final position = _resolve(globalPosition);
    if (position == null) return;
    final value = dragValue(
      index: position.index,
      fraction: position.fraction,
      step: _step,
      min: _min,
      max: _max,
    );
    final previous = _dragValue ?? _committed.value;
    _dragValue = value;
    if (value == previous) return;
    if (_feedback) unawaited(HapticFeedback.selectionClick());
    _animator.jumpTo(value);
    if (_reportWhileDragging) widget.onRatingUpdate?.call(value);
  }

  void _handleDragEnd([Object? _]) {
    // Drag recognizers also cancel when they lose the arena to a tap.
    if (!_dragging) return;
    _dragging = false;
    _glowing.value = false;
    final value = _dragValue ?? _committed.value;
    _dragValue = null;
    _committed.value = value;
    widget.onRatingUpdate?.call(value);
    _end(value);
    _restoreControlledValue();
  }

  // Hover.

  void _handleHover(PointerHoverEvent event) {
    final position = _resolve(event.position);
    if (position == null) return;
    final value = _tapValue(position, allowClear: false);
    if (value == _hover) return;
    if (widget.hoverPreview) {
      _hover = value;
      _syncShown();
    }
    widget.onHover?.call(value);
  }

  void _handleExit(PointerExitEvent event) {
    final hadHover = _hover != null;
    _clearHover();
    if (hadHover || widget.onHover != null) widget.onHover?.call(null);
  }

  void _clearHover() {
    if (_hover == null) return;
    _hover = null;
    _syncShown();
  }

  // Keyboard.

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final horizontal = widget.direction == Axis.horizontal;
    final forward = horizontal && _rtl ? -_step : _step;
    final current = _committed.value;
    final key = event.logicalKey;

    double? target;
    if (key == LogicalKeyboardKey.home) {
      target = _min;
    } else if (key == LogicalKeyboardKey.end) {
      target = _max;
    } else if (key == LogicalKeyboardKey.arrowRight) {
      target = current + forward;
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      target = current - forward;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      target = horizontal ? current + _step : current - _step;
    } else if (key == LogicalKeyboardKey.arrowDown) {
      target = horizontal ? current - _step : current + _step;
    }
    if (target == null) return KeyEventResult.ignored;

    _stepTo(target);
    return KeyEventResult.handled;
  }

  void _stepTo(double target) {
    final value = stepValue(
      current: target,
      delta: 0,
      step: _step,
      min: _min,
      max: _max,
    );
    if (value == _committed.value) return;
    _start();
    _commit(value);
    _end(value);
    _announce(value);
  }

  void _announce(double value) {
    final label = _labelFor(value);
    if (label == null) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        label,
        _textDirection,
      ),
    );
  }

  String? _labelFor(double value) {
    final builder = widget.itemLabelBuilder;
    if (builder == null || value <= 0) return null;
    final index = (value.ceil() - 1).clamp(0, widget.itemCount - 1);
    return builder(index);
  }

  String _semanticsValue(double value) {
    final label = _labelFor(value);
    final text = '${formatRating(value)} of ${widget.itemCount}';
    return label == null ? text : '$text, $label';
  }

  // Build.

  RatingGlow _resolveGlow(Color fallbackColor) {
    final explicit = widget.glowStyle;
    final RatingGlow glow;
    if (explicit != null) {
      glow = explicit;
    } else if (!widget.glow) {
      glow = RatingGlow.none;
    } else if (widget.glowColor != null || widget.glowRadius != null) {
      glow = RatingGlow(
        color: widget.glowColor,
        radius: widget.glowRadius ?? 2,
      );
    } else {
      glow = _theme.glowStyle ?? const RatingGlow();
    }
    return glow.enabled && glow.color == null
        ? glow.copyWith(color: fallbackColor)
        : glow;
  }

  List<Widget> _itemChildren(BuildContext context, int index) {
    if (widget._itemBuilder case final builder?) {
      return [builder(context, index)];
    }
    if (widget._items case final items?) {
      return [items.empty, items.half, items.full];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    _theme = RatingBarTheme.of(context);
    _textDirection = widget.textDirection ?? Directionality.of(context);

    final iconColor = IconTheme.of(context).color ?? const Color(0xFF000000);
    final ratedColor = widget._color ?? _theme.ratedColor;
    final itemSize = widget.itemSize ?? _theme.itemSize ?? 40;
    final padding = widget.itemPadding ?? _theme.itemPadding;
    final unratedColor =
        widget.unratedColor ??
        _theme.unratedColor ??
        iconColor.withValues(alpha: 0.38);
    final unratedStyle =
        widget.unratedStyle ?? _theme.unratedStyle ?? RatingUnratedStyle.mask;
    final unratedOpacity =
        widget.unratedOpacity ?? _theme.unratedOpacity ?? 0.3;
    final glow = _resolveGlow(ratedColor ?? iconColor);
    final glyph = switch ((widget._glyph, widget._shape)) {
      (final IconData icon, _) => IconGlyph(icon),
      (_, final ShapeBorder shape) => ShapeGlyph(shape),
      _ => null,
    };

    final interactive = widget.interactive;
    final items = <Widget>[
      for (var index = 0; index < widget.itemCount; index++)
        _decorateItem(
          index,
          padding,
          RatingItem(
            index: index,
            rating: _shown,
            size: itemSize,
            textDirection: _textDirection,
            unratedColor: unratedColor,
            unratedStyle: unratedStyle,
            unratedOpacity: unratedOpacity,
            glowing: interactive ? _glowing : null,
            glow: glow,
            ratedColorBuilder: widget.ratedColorBuilder,
            glyph: glyph,
            glyphColor: ratedColor,
            mirrorHalf: _rtl,
            registry: _registry,
            children: _itemChildren(context, index),
          ),
        ),
    ];

    Widget bar = RepaintBoundary(
      child: Wrap(
        alignment:
            widget.alignment ?? widget.wrapAlignment ?? WrapAlignment.start,
        direction: widget.direction,
        textDirection: _textDirection,
        spacing: widget.itemSpacing ?? _theme.itemSpacing ?? 0,
        runSpacing: widget.runSpacing,
        children: items,
      ),
    );

    if (interactive) {
      final focusColor = widget.focusColor ?? _theme.focusColor ?? iconColor;
      bar = ValueListenableBuilder<bool>(
        valueListenable: _focused,
        builder: (context, focused, child) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: focused ? Border.all(color: focusColor, width: 2) : null,
          ),
          child: child,
        ),
        child: bar,
      );
      bar = GestureDetector(
        behavior: HitTestBehavior.opaque,
        // The slider semantics below expose the actions instead.
        excludeFromSemantics: true,
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onHorizontalDragStart:
            _enableDrag && widget.direction == Axis.horizontal
            ? _handleDragStart
            : null,
        onHorizontalDragUpdate:
            _enableDrag && widget.direction == Axis.horizontal
            ? _handleDragUpdate
            : null,
        onHorizontalDragEnd: _enableDrag && widget.direction == Axis.horizontal
            ? _handleDragEnd
            : null,
        onHorizontalDragCancel:
            _enableDrag && widget.direction == Axis.horizontal
            ? _handleDragEnd
            : null,
        onVerticalDragStart: _enableDrag && widget.direction == Axis.vertical
            ? _handleDragStart
            : null,
        onVerticalDragUpdate: _enableDrag && widget.direction == Axis.vertical
            ? _handleDragUpdate
            : null,
        onVerticalDragEnd: _enableDrag && widget.direction == Axis.vertical
            ? _handleDragEnd
            : null,
        onVerticalDragCancel: _enableDrag && widget.direction == Axis.vertical
            ? _handleDragEnd
            : null,
        child: bar,
      );
      bar = MouseRegion(
        cursor: widget.mouseCursor ?? SystemMouseCursors.click,
        onHover: _handleHover,
        onExit: _handleExit,
        child: bar,
      );
      bar = Focus(
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        onKeyEvent: _handleKey,
        onFocusChange: (focused) => _focused.value =
            focused &&
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional,
        child: bar,
      );
    }

    return ValueListenableBuilder<double>(
      valueListenable: _committed,
      builder: (context, value, child) => Semantics(
        slider: true,
        enabled: interactive,
        value: _semanticsValue(value),
        increasedValue: interactive
            ? _semanticsValue(_clampedStep(value, _step))
            : null,
        decreasedValue: interactive
            ? _semanticsValue(_clampedStep(value, -_step))
            : null,
        onIncrease: interactive
            ? () => _stepTo(_clampedStep(_committed.value, _step))
            : null,
        onDecrease: interactive
            ? () => _stepTo(_clampedStep(_committed.value, -_step))
            : null,
        textDirection: _textDirection,
        child: child,
      ),
      child: bar,
    );
  }

  double _clampedStep(double value, double delta) => stepValue(
    current: value,
    delta: delta,
    step: _step,
    min: _min,
    max: _max,
  );

  Widget _decorateItem(int index, EdgeInsetsGeometry? padding, Widget item) {
    var result = item;
    if (padding != null && padding != EdgeInsets.zero) {
      result = Padding(padding: padding, child: result);
    }
    final label = widget.itemLabelBuilder?.call(index);
    if (label != null) {
      result = RatingTooltip(message: label, child: result);
    }
    return result;
  }
}
