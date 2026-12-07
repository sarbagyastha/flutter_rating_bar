// The RatingItem parameters are documented on the class; it is internal.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/rating_fill_mode.dart';
import 'package:flutter_rating_bar/src/rating_glow.dart';
import 'package:flutter_rating_bar/src/rating_unrated_style.dart';
import 'package:material_ui/material_ui.dart'
    show Colors, MaterialShapeBorder, RoundedPolygon;

/// Signature of a callback that picks the rated color for a rating value.
typedef RatingColorBuilder = Color Function(double rating);

/// What a glyph item draws when it has no child widget.
@immutable
sealed class RatingGlyph {
  const new();
}

/// Draws an icon font glyph.
@immutable
final class const IconGlyph(
  /// The icon to draw.
  final IconData icon,
) extends RatingGlyph {
  /// Creates an icon glyph.
  this;

  @override
  bool operator ==(Object other) => other is IconGlyph && other.icon == icon;

  @override
  int get hashCode => icon.hashCode;
}

/// Draws the outer path of a [ShapeBorder].
@immutable
final class const ShapeGlyph(
  /// The shape whose outer path is filled.
  final ShapeBorder shape,
) extends RatingGlyph {
  /// Creates a shape glyph.
  this;

  @override
  bool operator ==(Object other) => other is ShapeGlyph && other.shape == shape;

  @override
  int get hashCode => shape.hashCode;
}

/// Morphs a Material shape from [unrated] to [rated] as the item fills.
///
/// The morph itself comes from [MaterialShapeBorder]: lerping two of them
/// morphs one shape into the other, and caches the morph between frames.
@immutable
final class const MorphGlyph(
  /// The shape of an unrated item.
  final RoundedPolygon unrated,

  /// The shape of a rated item.
  final RoundedPolygon rated,
) extends RatingGlyph {
  /// Creates a morph glyph.
  this;

  /// The border of an unrated item.
  MaterialShapeBorder get unratedBorder => MaterialShapeBorder(shape: unrated);

  /// The border of a rated item.
  MaterialShapeBorder get ratedBorder => MaterialShapeBorder(shape: rated);

  /// The border at [progress] along the morph; values slightly outside
  /// `[0, 1]` overshoot.
  ShapeBorder at(double progress) {
    if (progress.abs() < _epsilon) return unratedBorder;
    if ((progress - 1).abs() < _epsilon) return ratedBorder;
    return ShapeBorder.lerp(unratedBorder, ratedBorder, progress)!;
  }

  static const _epsilon = 1e-4;

  @override
  bool operator ==(Object other) =>
      other is MorphGlyph && other.unrated == unrated && other.rated == rated;

  @override
  int get hashCode => Object.hash(unrated, rated);
}

/// Keeps track of the attached [RenderRatingItem]s of one rating bar, so that
/// pointer positions can be resolved onto items without per-item gesture
/// detectors.
class RatingItemRegistry {
  final Set<RenderRatingItem> _items = <RenderRatingItem>{};

  /// The currently attached and laid out items.
  Iterable<RenderRatingItem> get items =>
      _items.where((item) => item.attached && item.hasSize);

  /// Resolves [globalPosition] onto the item under it, or the nearest item.
  ResolvedPosition? resolve(
    Offset globalPosition, {
    required Axis axis,
    required bool rtl,
  }) => resolvePosition(
    [
      for (final item in items)
        (
          index: item.index,
          local: item.globalToLocal(globalPosition),
          size: item.size,
        ),
    ],
    axis: axis,
    rtl: rtl,
  );
}

/// A single rating item.
///
/// It has four modes:
///
/// * one child: a builder item, drawn rated, unrated or split by `fill`;
/// * two children (`rated`, `empty`): like one child, but the unrated part
///   shows `empty`, painted as is;
/// * three children (`empty`, `half`, `full`): one of them is drawn as is;
/// * no children with a [glyph]: an icon, shape or morph painted directly.
///
/// The item reads the rating from [rating] at paint time and repaints when it
/// changes, so rating changes never rebuild or relayout anything.
///
/// In expressive mode the per-item springs are passed in as [fillAnimation],
/// [morphAnimation] and [scaleAnimation]; [glowAnimation] fades the glow.
class const RatingItem({
  required final int index,
  required final ValueListenable<double> rating,
  required final Size size,
  required final TextDirection textDirection,
  required final Color unratedColor,
  super.children,
  final RatingUnratedStyle unratedStyle = .mask,
  final double unratedOpacity = 0.3,
  final RatingFillMode fillMode = .cumulative,
  final ValueListenable<double>? glowAnimation,
  final RatingGlow glow = .none,
  final Color? glowColor,
  final RatingColorBuilder? ratedColorBuilder,
  final RatingGlyph? glyph,
  final Color? glyphColor,
  final bool mirrorHalf = false,
  final RatingItemRegistry? registry,
  final ValueListenable<double>? fillAnimation,
  final ValueListenable<double>? morphAnimation,
  final ValueListenable<double>? scaleAnimation,
  super.key,
}) extends MultiChildRenderObjectWidget {
  /// Creates a rating item.
  this
    : assert(
        (children.length >= 1 && children.length <= 3) || glyph != null,
        'A RatingItem needs one to three children or a glyph.',
      );

  @override
  RenderRatingItem createRenderObject(BuildContext context) => RenderRatingItem(
    index: index,
    rating: rating,
    itemSize: size,
    textDirection: textDirection,
    unratedColor: unratedColor,
    unratedStyle: unratedStyle,
    unratedOpacity: unratedOpacity,
    fillMode: fillMode,
    glowAnimation: glowAnimation,
    glow: glow,
    glowColor: glowColor,
    ratedColorBuilder: ratedColorBuilder,
    glyph: glyph,
    glyphColor: glyphColor,
    mirrorHalf: mirrorHalf,
    registry: registry,
    fillAnimation: fillAnimation,
    morphAnimation: morphAnimation,
    scaleAnimation: scaleAnimation,
  );

  @override
  void updateRenderObject(BuildContext context, RenderRatingItem renderObject) {
    renderObject
      ..index = index
      ..rating = rating
      ..itemSize = size
      ..textDirection = textDirection
      ..unratedColor = unratedColor
      ..unratedStyle = unratedStyle
      ..unratedOpacity = unratedOpacity
      ..fillMode = fillMode
      ..glowAnimation = glowAnimation
      ..glow = glow
      ..glowColor = glowColor
      ..ratedColorBuilder = ratedColorBuilder
      ..glyph = glyph
      ..glyphColor = glyphColor
      ..mirrorHalf = mirrorHalf
      ..registry = registry
      ..fillAnimation = fillAnimation
      ..morphAnimation = morphAnimation
      ..scaleAnimation = scaleAnimation;
  }
}

/// Parent data of [RenderRatingItem] children: the transform that fits the
/// child into the item square (like `FittedBox` with `BoxFit.contain`).
class RatingItemParentData extends ContainerBoxParentData<RenderBox> {
  /// Fits the child into the item, centered.
  Matrix4 fit = Matrix4.identity();
}

/// Layer handles for one painted region (rated or unrated).
class _RegionLayers {
  final clip = LayerHandle<ClipRectLayer>();
  final filter = LayerHandle<ColorFilterLayer>();
  final opacity = LayerHandle<OpacityLayer>();
  final transform = LayerHandle<TransformLayer>();

  void clear() {
    clip.layer = null;
    filter.layer = null;
    opacity.layer = null;
    transform.layer = null;
  }
}

/// Layer handles for the silhouette glow of child items.
class _GlowLayers {
  final blur = LayerHandle<ImageFilterLayer>();
  final filter = LayerHandle<ColorFilterLayer>();
  final transform = LayerHandle<TransformLayer>();

  void clear() {
    blur.layer = null;
    filter.layer = null;
    transform.layer = null;
  }
}

/// Caches a laid out icon glyph for one color (and blur, for glows).
class _IconCache {
  TextPainter? _painter;
  IconData? _icon;
  double? _size;
  Color? _color;
  double? _sigma;

  TextPainter resolve(
    IconData icon,
    double size,
    Color color, {
    double? sigma,
  }) {
    if (_painter != null &&
        _icon == icon &&
        _size == size &&
        _color == color &&
        _sigma == sigma) {
      return _painter!;
    }
    _painter?.dispose();
    _icon = icon;
    _size = size;
    _color = color;
    _sigma = sigma;
    return _painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          inherit: false,
          color: sigma == null ? color : null,
          foreground: sigma == null
              ? null
              : (Paint()
                  ..color = color
                  ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma)),
          fontSize: size,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontFamilyFallback: icon.fontFamilyFallback,
          height: 1,
          leadingDistribution: TextLeadingDistribution.even,
        ),
      ),
    )..layout();
  }

  void dispose() {
    _painter?.dispose();
    _painter = null;
  }
}

/// Render object of [RatingItem].
class RenderRatingItem extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, RatingItemParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, RatingItemParentData> {
  /// Creates the render object of a rating item.
  new({
    required this._index,
    required this._rating,
    required this._itemSize,
    required this._textDirection,
    required this._unratedColor,
    required this._unratedStyle,
    required this._unratedOpacity,
    required this._glow,
    required this._mirrorHalf,
    this._fillMode = RatingFillMode.cumulative,
    this._glowAnimation,
    this._glowColor,
    this._ratedColorBuilder,
    this._glyph,
    this._glyphColor,
    this._registry,
    this._fillAnimation,
    this._morphAnimation,
    this._scaleAnimation,
  });

  static const Color _defaultGlyphColor = Colors.amber;
  static const _epsilon = 1e-6;

  final _rated = _RegionLayers();
  final _unrated = _RegionLayers();
  final _glowLayers = _GlowLayers();
  final _scaleLayer = LayerHandle<TransformLayer>();
  final _ratedIcon = _IconCache();
  final _unratedIcon = _IconCache();
  final _glowIcon = _IconCache();
  final _glyphPaint = Paint()..isAntiAlias = true;
  final _glowPaint = Paint()..isAntiAlias = true;
  double? _glowPaintBlur;
  Path? _shapePath;
  Size? _shapePathSize;
  double? _shapePathProgress;

  /// Position of this item in the bar.
  int get index => _index;
  int _index;
  set index(int value) {
    if (_index == value) return;
    _index = value;
    markNeedsPaint();
  }

  /// The rating shown by the bar.
  ValueListenable<double> get rating => _rating;
  ValueListenable<double> _rating;
  set rating(ValueListenable<double> value) {
    if (identical(_rating, value)) return;
    if (attached) _rating.removeListener(markNeedsPaint);
    _rating = value;
    if (attached) _rating.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  /// Width and height of the item.
  Size get itemSize => _itemSize;
  Size _itemSize;
  set itemSize(Size value) {
    if (_itemSize == value) return;
    _itemSize = value;
    markNeedsLayout();
  }

  /// Direction the item fills in.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _shapePath = null;
    markNeedsPaint();
  }

  /// Color of the unrated portion.
  Color get unratedColor => _unratedColor;
  Color _unratedColor;
  set unratedColor(Color value) {
    if (_unratedColor == value) return;
    _unratedColor = value;
    markNeedsPaint();
  }

  /// How the unrated portion is drawn.
  RatingUnratedStyle get unratedStyle => _unratedStyle;
  RatingUnratedStyle _unratedStyle;
  set unratedStyle(RatingUnratedStyle value) {
    if (_unratedStyle == value) return;
    _unratedStyle = value;
    markNeedsPaint();
  }

  /// Opacity of the unrated portion for [RatingUnratedStyle.opacity].
  double get unratedOpacity => _unratedOpacity;
  double _unratedOpacity;
  set unratedOpacity(double value) {
    if (_unratedOpacity == value) return;
    _unratedOpacity = value;
    markNeedsPaint();
  }

  /// Which items the rating fills.
  RatingFillMode get fillMode => _fillMode;
  RatingFillMode _fillMode;
  set fillMode(RatingFillMode value) {
    if (_fillMode == value) return;
    _fillMode = value;
    markNeedsPaint();
  }

  /// How much of the glow is shown, from 0 (hidden) to 1 (full).
  ValueListenable<double>? get glowAnimation => _glowAnimation;
  ValueListenable<double>? _glowAnimation;
  set glowAnimation(ValueListenable<double>? value) {
    if (identical(_glowAnimation, value)) return;
    _swapListenable(_glowAnimation, value);
    _glowAnimation = value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  /// The glow description.
  RatingGlow get glow => _glow;
  RatingGlow _glow;
  set glow(RatingGlow value) {
    if (_glow == value) return;
    _glow = value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  /// Glow color used when neither [glow] nor [ratedColorBuilder] gives one.
  Color? get glowColor => _glowColor;
  Color? _glowColor;
  set glowColor(Color? value) {
    if (_glowColor == value) return;
    _glowColor = value;
    markNeedsPaint();
  }

  /// Picks the rated color from the current rating.
  RatingColorBuilder? get ratedColorBuilder => _ratedColorBuilder;
  RatingColorBuilder? _ratedColorBuilder;
  set ratedColorBuilder(RatingColorBuilder? value) {
    if (_ratedColorBuilder == value) return;
    _ratedColorBuilder = value;
    markNeedsPaint();
  }

  /// The glyph drawn when the item has no children.
  RatingGlyph? get glyph => _glyph;
  RatingGlyph? _glyph;
  set glyph(RatingGlyph? value) {
    if (_glyph == value) return;
    _glyph = value;
    _shapePath = null;
    markNeedsPaint();
  }

  /// Rated color of the glyph.
  Color? get glyphColor => _glyphColor;
  Color? _glyphColor;
  set glyphColor(Color? value) {
    if (_glyphColor == value) return;
    _glyphColor = value;
    markNeedsPaint();
  }

  /// Whether the `half` child is mirrored (right-to-left layouts).
  bool get mirrorHalf => _mirrorHalf;
  bool _mirrorHalf;
  set mirrorHalf(bool value) {
    if (_mirrorHalf == value) return;
    _mirrorHalf = value;
    markNeedsPaint();
  }

  /// Registry the item adds itself to while attached.
  RatingItemRegistry? get registry => _registry;
  RatingItemRegistry? _registry;
  set registry(RatingItemRegistry? value) {
    if (identical(_registry, value)) return;
    if (attached) _registry?._items.remove(this);
    _registry = value;
    if (attached) _registry?._items.add(this);
  }

  /// The animated fill of this item; when null the fill is derived from
  /// [rating].
  ValueListenable<double>? get fillAnimation => _fillAnimation;
  ValueListenable<double>? _fillAnimation;
  set fillAnimation(ValueListenable<double>? value) {
    if (identical(_fillAnimation, value)) return;
    _swapListenable(_fillAnimation, value);
    _fillAnimation = value;
    markNeedsPaint();
  }

  /// The animated progress along a [MorphGlyph]'s morph; when null it follows
  /// the fill.
  ValueListenable<double>? get morphAnimation => _morphAnimation;
  ValueListenable<double>? _morphAnimation;
  set morphAnimation(ValueListenable<double>? value) {
    if (identical(_morphAnimation, value)) return;
    _swapListenable(_morphAnimation, value);
    _morphAnimation = value;
    markNeedsPaint();
  }

  /// The animated scale of the item around its center (press bounce).
  ValueListenable<double>? get scaleAnimation => _scaleAnimation;
  ValueListenable<double>? _scaleAnimation;
  set scaleAnimation(ValueListenable<double>? value) {
    if (identical(_scaleAnimation, value)) return;
    _swapListenable(_scaleAnimation, value);
    _scaleAnimation = value;
    markNeedsPaint();
  }

  void _swapListenable(Listenable? old, Listenable? next) {
    if (!attached) return;
    old?.removeListener(markNeedsPaint);
    next?.addListener(markNeedsPaint);
  }

  Iterable<Listenable> get _listenables => [
    _rating,
    ?_glowAnimation,
    ?_fillAnimation,
    ?_morphAnimation,
    ?_scaleAnimation,
  ];

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! RatingItemParentData) {
      child.parentData = RatingItemParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (final listenable in _listenables) {
      listenable.addListener(markNeedsPaint);
    }
    _registry?._items.add(this);
  }

  @override
  void detach() {
    for (final listenable in _listenables) {
      listenable.removeListener(markNeedsPaint);
    }
    _registry?._items.remove(this);
    super.detach();
  }

  @override
  void dispose() {
    _rated.clear();
    _unrated.clear();
    _glowLayers.clear();
    _scaleLayer.layer = null;
    _ratedIcon.dispose();
    _unratedIcon.dispose();
    _glowIcon.dispose();
    super.dispose();
  }

  bool get _canGlow => _glow.enabled && _glowAnimation != null;

  // Builder items are filtered with layers, and child glows are blurred with
  // layers, both of which require compositing.
  @override
  bool get alwaysNeedsCompositing =>
      childCount == 1 || childCount == 2 || (childCount == 3 && _canGlow);

  @override
  double computeMinIntrinsicWidth(double height) => _itemSize.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _itemSize.width;

  @override
  double computeMinIntrinsicHeight(double width) => _itemSize.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _itemSize.height;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(_itemSize);

  @override
  void performLayout() {
    size = constraints.constrain(_itemSize);
    var child = firstChild;
    while (child != null) {
      child.layout(const BoxConstraints(), parentUsesSize: true);
      final parentData = child.parentData! as RatingItemParentData
        ..fit = _fitTransform(child.size);
      child = parentData.nextSibling;
    }
  }

  Matrix4 _fitTransform(Size childSize) {
    if (childSize.isEmpty) return Matrix4.identity();
    final scale = math.min(
      size.width / childSize.width,
      size.height / childSize.height,
    );
    final dx = (size.width - childSize.width * scale) / 2;
    final dy = (size.height - childSize.height * scale) / 2;
    return Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  /// Scales by [factor] around the center of the item.
  Matrix4 _scaleAroundCenter(double factor) {
    final center = size.center(Offset.zero);
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(factor, factor, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }

  @override
  bool hitTestSelf(Offset position) => true;

  // Gestures are handled by the bar; children are display only.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;

  // The bar exposes a single slider semantics node.
  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {}

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final scale = _scale;
    if (scale != 1) transform.multiply(_scaleAroundCenter(scale));
    transform.multiply((child.parentData! as RatingItemParentData).fit);
  }

  /// The current fill of this item, within `[0, 1]`.
  double get fill =>
      (_fillAnimation?.value ??
              itemFill(_rating.value, _index, mode: _fillMode))
          .clamp(0.0, 1.0);

  double get _scale {
    final scale = _scaleAnimation?.value ?? 1;
    return (scale - 1).abs() < _epsilon ? 1 : scale;
  }

  /// Strength of the glow behind this item: only rated parts glow.
  double get _glowStrength {
    if (!_canGlow) return 0;
    return _glowAnimation!.value.clamp(0.0, 1.0) * fill;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final scale = _scale;
    if (scale == 1) {
      _scaleLayer.layer = null;
      _paintContents(context, offset);
      return;
    }
    _scaleLayer.layer = context.pushTransform(
      needsCompositing,
      offset,
      _scaleAroundCenter(scale),
      _paintContents,
      oldLayer: _scaleLayer.layer,
    );
  }

  void _paintContents(PaintingContext context, Offset offset) {
    final value = _rating.value;
    final fill = this.fill;
    final glow = _glowStrength;

    if (childCount == 0) {
      _rated.clear();
      _unrated.clear();
      _glowLayers.clear();
      final glyph = _glyph;
      if (glyph != null) {
        if (glow > 0) _paintGlyphGlow(context.canvas, offset, glyph, glow);
        _paintGlyph(context.canvas, offset, glyph, fill, value);
      }
      return;
    }

    if (glow > 0) {
      final glowChild = childCount == 3 ? _slotChild(fill).$1 : firstChild!;
      _paintChildGlow(context, offset, glowChild, glow);
    } else {
      _glowLayers.clear();
    }

    if (childCount == 3) {
      _paintSlot(context, offset, fill);
      return;
    }

    final rated = firstChild!;
    _paintBuilderChild(context, offset, rated, fill, value, childAfter(rated));
  }

  /// The color of the glow at the current rating.
  Color _resolveGlowColor() =>
      _glow.color ??
      _ratedColorBuilder?.call(_rating.value) ??
      _glowColor ??
      _glyphColor ??
      _defaultGlyphColor;

  /// Scales from the item size to the glow size.
  double get _glowSpread {
    final side = size.shortestSide;
    return side <= 0 ? 1 : (side + _glow.radius * 2) / side;
  }

  double get _glowSigma => Shadow.convertRadiusToSigma(_glow.blurRadius);

  void _paintGlyphGlow(
    Canvas canvas,
    Offset offset,
    RatingGlyph glyph,
    double strength,
  ) {
    final rect = offset & size;
    final color = _resolveGlowColor();
    final alpha = color.a * _glow.opacity * strength;
    switch (glyph) {
      case IconGlyph(:final icon):
        // Quantize the alpha so that a fade relays out a handful of times.
        final quantized = (alpha * 255).round() / 255;
        if (quantized <= 0) return;
        _drawIcon(
          canvas,
          rect,
          icon,
          color.withValues(alpha: quantized),
          _glowIcon,
          extent: rect.shortestSide * _glowSpread,
          sigma: _glowSigma,
        );
      case ShapeGlyph() || MorphGlyph():
        final sigma = _glowSigma;
        if (_glowPaintBlur != sigma) {
          _glowPaintBlur = sigma;
          _glowPaint.maskFilter = sigma > 0
              ? MaskFilter.blur(BlurStyle.normal, sigma)
              : null;
        }
        final path = _resolveShapePath(glyph, rect.size);
        canvas
          ..save()
          ..translate(rect.left, rect.top)
          ..transform(_scaleAroundCenter(_glowSpread).storage)
          ..drawPath(path, _glowPaint..color = color.withValues(alpha: alpha))
          ..restore();
    }
  }

  void _paintChildGlow(
    PaintingContext context,
    Offset offset,
    RenderBox child,
    double strength,
  ) {
    final color = _resolveGlowColor();
    final glowColor = color.withValues(
      alpha: color.a * _glow.opacity * strength,
    );
    final sigma = _glowSigma;
    final blur = (_glowLayers.blur.layer ??= ImageFilterLayer())
      ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
    final transform = _scaleAroundCenter(_glowSpread)
      ..multiply((child.parentData! as RatingItemParentData).fit);

    context.pushLayer(blur, (context, offset) {
      _glowLayers.filter.layer = context.pushColorFilter(
        offset,
        ColorFilter.mode(glowColor, BlendMode.srcIn),
        (context, offset) {
          _glowLayers.transform.layer = context.pushTransform(
            needsCompositing,
            offset,
            transform,
            (context, offset) => context.paintChild(child, offset),
            oldLayer: _glowLayers.transform.layer,
          );
        },
        oldLayer: _glowLayers.filter.layer,
      );
    }, offset);
  }

  /// Splits the item rect into the rated and unrated rects for [fill].
  (Rect rated, Rect unrated) _split(Rect rect, double fill) {
    final edge = rect.width * fill;
    return switch (_textDirection) {
      TextDirection.ltr => (
        Rect.fromLTRB(rect.left, rect.top, rect.left + edge, rect.bottom),
        Rect.fromLTRB(rect.left + edge, rect.top, rect.right, rect.bottom),
      ),
      TextDirection.rtl => (
        Rect.fromLTRB(rect.right - edge, rect.top, rect.right, rect.bottom),
        Rect.fromLTRB(rect.left, rect.top, rect.right - edge, rect.bottom),
      ),
    };
  }

  /// The child shown in items mode for [fill], and whether it is mirrored.
  (RenderBox child, bool mirror) _slotChild(double fill) {
    final empty = firstChild!;
    final half = childAfter(empty)!;
    final full = childAfter(half)!;
    return switch (fill) {
      >= 1 - _epsilon => (full, false),
      > _epsilon => (half, _mirrorHalf),
      _ => (empty, false),
    };
  }

  // Items mode: one of empty, half, full is painted untouched.
  void _paintSlot(PaintingContext context, Offset offset, double fill) {
    final (child, mirror) = _slotChild(fill);
    var transform = (child.parentData! as RatingItemParentData).fit;
    if (mirror) {
      transform = Matrix4.identity()
        ..translateByDouble(size.width, 0, 0, 1)
        ..scaleByDouble(-1, 1, 1, 1)
        ..multiply(transform);
    }
    _unrated.clear();
    _rated
      ..clip.layer = null
      ..filter.layer = null
      ..opacity.layer = null
      ..transform.layer = context.pushTransform(
        needsCompositing,
        offset,
        transform,
        (context, offset) => context.paintChild(child, offset),
        oldLayer: _rated.transform.layer,
      );
  }

  void _paintBuilderChild(
    PaintingContext context,
    Offset offset,
    RenderBox child,
    double fill,
    double value, [
    RenderBox? empty,
  ]) {
    final ratedColor = _ratedColorBuilder?.call(value);
    final ratedFilter = ratedColor == null
        ? null
        : ColorFilter.mode(ratedColor, BlendMode.srcIn);
    // A separate empty child is painted as is, like `RatingItems.empty`.
    final unratedChild = empty ?? child;
    final unratedFilter = empty != null
        ? null
        : _unratedStyle.colorFilter(_unratedColor);
    final unratedAlpha =
        empty == null && _unratedStyle == RatingUnratedStyle.opacity
        ? (_unratedOpacity.clamp(0.0, 1.0) * 255).round()
        : null;
    // A separate empty child is still shown: it was asked for explicitly.
    final hideUnrated =
        empty == null && _unratedStyle == RatingUnratedStyle.hidden;

    if (fill >= 1 - _epsilon) {
      _unrated.clear();
      _paintRegion(context, offset, child, _rated, filter: ratedFilter);
    } else if (fill <= _epsilon) {
      _rated.clear();
      if (hideUnrated) {
        _unrated.clear();
        return;
      }
      _paintRegion(
        context,
        offset,
        unratedChild,
        _unrated,
        filter: unratedFilter,
        alpha: unratedAlpha,
      );
    } else {
      final (rated, unrated) = _split(Offset.zero & size, fill);
      _paintRegion(
        context,
        offset,
        child,
        _rated,
        clip: rated,
        filter: ratedFilter,
      );
      if (hideUnrated) {
        _unrated.clear();
        return;
      }
      _paintRegion(
        context,
        offset,
        unratedChild,
        _unrated,
        clip: unrated,
        filter: unratedFilter,
        alpha: unratedAlpha,
      );
    }
  }

  void _paintRegion(
    PaintingContext context,
    Offset offset,
    RenderBox child,
    _RegionLayers layers, {
    Rect? clip,
    ColorFilter? filter,
    int? alpha,
  }) {
    final fit = (child.parentData! as RatingItemParentData).fit;

    void paintChild(PaintingContext context, Offset offset) {
      layers.transform.layer = context.pushTransform(
        needsCompositing,
        offset,
        fit,
        (context, offset) => context.paintChild(child, offset),
        oldLayer: layers.transform.layer,
      );
    }

    void paintFiltered(PaintingContext context, Offset offset) {
      if (filter == null) {
        layers.filter.layer = null;
        paintChild(context, offset);
        return;
      }
      layers.filter.layer = context.pushColorFilter(
        offset,
        filter,
        paintChild,
        oldLayer: layers.filter.layer,
      );
    }

    void paintFaded(PaintingContext context, Offset offset) {
      if (alpha == null) {
        layers.opacity.layer = null;
        paintFiltered(context, offset);
        return;
      }
      layers.opacity.layer = context.pushOpacity(
        offset,
        alpha,
        paintFiltered,
        oldLayer: layers.opacity.layer,
      );
    }

    if (clip == null) {
      layers.clip.layer = null;
      paintFaded(context, offset);
    } else {
      layers.clip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        clip,
        paintFaded,
        oldLayer: layers.clip.layer,
      );
    }
  }

  void _paintGlyph(
    Canvas canvas,
    Offset offset,
    RatingGlyph glyph,
    double fill,
    double value,
  ) {
    final rect = offset & size;
    final ratedColor =
        _ratedColorBuilder?.call(value) ?? _glyphColor ?? _defaultGlyphColor;
    final unratedColor = _unratedStyle.glyphColor(
      ratedColor: ratedColor,
      unratedColor: _unratedColor,
      unratedOpacity: _unratedOpacity,
    );

    // A morph is never split: the whole item takes the in-between shape and
    // the blended color.
    if (glyph is MorphGlyph) {
      _drawPath(
        canvas,
        rect,
        _resolveShapePath(glyph, rect.size),
        Color.lerp(unratedColor, ratedColor, fill)!,
      );
      return;
    }

    void draw(Color color, _IconCache cache) => switch (glyph) {
      IconGlyph(:final icon) => _drawIcon(canvas, rect, icon, color, cache),
      ShapeGlyph() || MorphGlyph() => _drawPath(
        canvas,
        rect,
        _resolveShapePath(glyph, rect.size),
        color,
      ),
    };

    final hideUnrated = _unratedStyle == RatingUnratedStyle.hidden;
    if (fill >= 1 - _epsilon) {
      draw(ratedColor, _ratedIcon);
    } else if (fill <= _epsilon) {
      if (!hideUnrated) draw(unratedColor, _unratedIcon);
    } else {
      final (rated, unrated) = _split(rect, fill);
      canvas
        ..save()
        ..clipRect(rated);
      draw(ratedColor, _ratedIcon);
      canvas.restore();
      if (hideUnrated) return;
      canvas
        ..save()
        ..clipRect(unrated);
      draw(unratedColor, _unratedIcon);
      canvas.restore();
    }
  }

  void _drawIcon(
    Canvas canvas,
    Rect rect,
    IconData icon,
    Color color,
    _IconCache cache, {
    double? extent,
    double? sigma,
  }) {
    final painter = cache.resolve(
      icon,
      extent ?? rect.shortestSide,
      color,
      sigma: sigma,
    );
    final origin = Offset(
      rect.left + (rect.width - painter.width) / 2,
      rect.top + (rect.height - painter.height) / 2,
    );
    if (icon.matchTextDirection && _textDirection == TextDirection.rtl) {
      canvas
        ..save()
        ..translate(rect.center.dx * 2, 0)
        ..scale(-1, 1);
      painter.paint(canvas, origin);
      canvas.restore();
    } else {
      painter.paint(canvas, origin);
    }
  }

  /// The morph progress of a [MorphGlyph]: its spring, or the fill.
  double get _morphProgress => _morphAnimation?.value ?? fill;

  /// The outline of a shape or morph glyph in local coordinates, cached by
  /// size and morph progress so resting items never rebuild it.
  Path _resolveShapePath(RatingGlyph glyph, Size size) {
    final progress = glyph is MorphGlyph ? _morphProgress : null;
    if (_shapePath != null &&
        _shapePathSize == size &&
        _shapePathProgress == progress) {
      return _shapePath!;
    }
    final border = switch (glyph) {
      ShapeGlyph(:final shape) => shape,
      MorphGlyph() => glyph.at(progress!),
      IconGlyph() => throw StateError('Icon glyphs have no outline.'),
    };
    _shapePathSize = size;
    _shapePathProgress = progress;
    // Shapes keep their aspect ratio: a square, centered in the item.
    return _shapePath = border.getOuterPath(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.shortestSide,
        height: size.shortestSide,
      ),
      textDirection: _textDirection,
    );
  }

  void _drawPath(Canvas canvas, Rect rect, Path path, Color color) {
    canvas
      ..save()
      ..translate(rect.left, rect.top)
      ..drawPath(path, _glyphPaint..color = color)
      ..restore();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', _index))
      ..add(DoubleProperty('fill', fill))
      ..add(DiagnosticsProperty<Size>('itemSize', _itemSize))
      ..add(EnumProperty('fillMode', _fillMode))
      ..add(EnumProperty('textDirection', _textDirection))
      ..add(EnumProperty('unratedStyle', _unratedStyle));
  }
}
