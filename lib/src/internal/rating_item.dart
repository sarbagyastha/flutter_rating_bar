// The RatingItem parameters are documented on the class; it is internal.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/src/internal/rating_math.dart';
import 'package:flutter_rating_bar/src/rating_glow.dart';
import 'package:flutter_rating_bar/src/rating_unrated_style.dart';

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
/// It has three modes:
///
/// * one child: a builder item, drawn rated, unrated or split by `fill`;
/// * three children (`empty`, `half`, `full`): one of them is drawn as is;
/// * no children with a [glyph]: an icon or shape painted directly.
///
/// The item reads the rating from [rating] at paint time and repaints when it
/// changes, so rating changes never rebuild or relayout anything.
class const RatingItem({
  required final int index,
  required final ValueListenable<double> rating,
  required final double size,
  required final TextDirection textDirection,
  required final Color unratedColor,
  super.children,
  final RatingUnratedStyle unratedStyle = RatingUnratedStyle.mask,
  final double unratedOpacity = 0.3,
  final ValueListenable<bool>? glowing,
  final RatingGlow glow = RatingGlow.none,
  final RatingColorBuilder? ratedColorBuilder,
  final RatingGlyph? glyph,
  final Color? glyphColor,
  final bool mirrorHalf = false,
  final RatingItemRegistry? registry,
  super.key,
}) extends MultiChildRenderObjectWidget {
  /// Creates a rating item.
  this
    : assert(
        children.length == 1 || children.length == 3 || glyph != null,
        'A RatingItem needs one child, three children or a glyph.',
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
    glowing: glowing,
    glow: glow,
    ratedColorBuilder: ratedColorBuilder,
    glyph: glyph,
    glyphColor: glyphColor,
    mirrorHalf: mirrorHalf,
    registry: registry,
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
      ..glowing = glowing
      ..glow = glow
      ..ratedColorBuilder = ratedColorBuilder
      ..glyph = glyph
      ..glyphColor = glyphColor
      ..mirrorHalf = mirrorHalf
      ..registry = registry;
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

/// Caches a laid out icon glyph for one color.
class _IconCache {
  TextPainter? _painter;
  IconData? _icon;
  double? _size;
  Color? _color;

  TextPainter resolve(IconData icon, double size, Color color) {
    if (_painter != null && _icon == icon && _size == size && _color == color) {
      return _painter!;
    }
    _painter?.dispose();
    _icon = icon;
    _size = size;
    _color = color;
    return _painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          inherit: false,
          color: color,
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
    this._glowing,
    this._ratedColorBuilder,
    this._glyph,
    this._glyphColor,
    this._registry,
  });

  static const _defaultGlyphColor = Color(0xFFFFC107);
  static const _epsilon = 1e-6;

  final _rated = _RegionLayers();
  final _unrated = _RegionLayers();
  final _ratedIcon = _IconCache();
  final _unratedIcon = _IconCache();
  final _glyphPaint = Paint()..isAntiAlias = true;
  Paint? _glowPaint;
  Path? _shapePath;
  Size? _shapePathSize;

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
  double get itemSize => _itemSize;
  double _itemSize;
  set itemSize(double value) {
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

  /// Whether the glow is currently shown.
  ValueListenable<bool>? get glowing => _glowing;
  ValueListenable<bool>? _glowing;
  set glowing(ValueListenable<bool>? value) {
    if (identical(_glowing, value)) return;
    if (attached) _glowing?.removeListener(markNeedsPaint);
    _glowing = value;
    if (attached) _glowing?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  /// The glow description; its color must be resolved.
  RatingGlow get glow => _glow;
  RatingGlow _glow;
  set glow(RatingGlow value) {
    if (_glow == value) return;
    _glow = value;
    _glowPaint = null;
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

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! RatingItemParentData) {
      child.parentData = RatingItemParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _rating.addListener(markNeedsPaint);
    _glowing?.addListener(markNeedsPaint);
    _registry?._items.add(this);
  }

  @override
  void detach() {
    _rating.removeListener(markNeedsPaint);
    _glowing?.removeListener(markNeedsPaint);
    _registry?._items.remove(this);
    super.detach();
  }

  @override
  void dispose() {
    _rated.clear();
    _unrated.clear();
    _ratedIcon.dispose();
    _unratedIcon.dispose();
    super.dispose();
  }

  // Builder items are filtered with layers, which requires compositing.
  @override
  bool get alwaysNeedsCompositing => childCount == 1;

  @override
  double computeMinIntrinsicWidth(double height) => _itemSize;

  @override
  double computeMaxIntrinsicWidth(double height) => _itemSize;

  @override
  double computeMinIntrinsicHeight(double width) => _itemSize;

  @override
  double computeMaxIntrinsicHeight(double width) => _itemSize;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(Size.square(_itemSize));

  @override
  void performLayout() {
    size = constraints.constrain(Size.square(_itemSize));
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
    transform.multiply((child.parentData! as RatingItemParentData).fit);
  }

  double get _fill => itemFill(_rating.value, _index);

  @override
  void paint(PaintingContext context, Offset offset) {
    final value = _rating.value;
    final fill = itemFill(value, _index);

    if (_glow.enabled && (_glowing?.value ?? false)) {
      _paintGlow(context.canvas, offset);
    }

    if (childCount == 0) {
      _rated.clear();
      _unrated.clear();
      final glyph = _glyph;
      if (glyph != null) {
        _paintGlyph(context.canvas, offset, glyph, fill, value);
      }
      return;
    }

    if (childCount == 3) {
      _paintSlot(context, offset, fill);
      return;
    }

    _paintBuilderChild(context, offset, firstChild!, fill, value);
  }

  void _paintGlow(Canvas canvas, Offset offset) {
    final glowPaint = _glowPaint ??= Paint()
      ..color = (_glow.color ?? _defaultGlyphColor).withAlpha(50)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        Shadow.convertRadiusToSigma(_glow.blurRadius),
      );
    canvas.drawCircle(
      (offset & size).center,
      size.shortestSide / 2 + _glow.radius,
      glowPaint,
    );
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

  // Items mode: one of empty, half, full is painted untouched.
  void _paintSlot(PaintingContext context, Offset offset, double fill) {
    final empty = firstChild!;
    final half = childAfter(empty)!;
    final full = childAfter(half)!;
    final (child, mirror) = switch (fill) {
      >= 1 - _epsilon => (full, false),
      > _epsilon => (half, _mirrorHalf),
      _ => (empty, false),
    };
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
    double value,
  ) {
    final ratedColor = _ratedColorBuilder?.call(value);
    final ratedFilter = ratedColor == null
        ? null
        : ColorFilter.mode(ratedColor, BlendMode.srcIn);
    final unratedFilter = _unratedStyle.colorFilter(_unratedColor);
    final unratedAlpha = _unratedStyle == RatingUnratedStyle.opacity
        ? (_unratedOpacity.clamp(0.0, 1.0) * 255).round()
        : null;

    if (fill >= 1 - _epsilon) {
      _unrated.clear();
      _paintRegion(context, offset, child, _rated, filter: ratedFilter);
    } else if (fill <= _epsilon) {
      _rated.clear();
      _paintRegion(
        context,
        offset,
        child,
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
      _paintRegion(
        context,
        offset,
        child,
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

    void draw(Color color, _IconCache cache) => switch (glyph) {
      IconGlyph(:final icon) => _drawIcon(canvas, rect, icon, color, cache),
      ShapeGlyph(:final shape) => _drawShape(canvas, rect, shape, color),
    };

    if (fill >= 1 - _epsilon) {
      draw(ratedColor, _ratedIcon);
    } else if (fill <= _epsilon) {
      draw(unratedColor, _unratedIcon);
    } else {
      final (rated, unrated) = _split(rect, fill);
      canvas
        ..save()
        ..clipRect(rated);
      draw(ratedColor, _ratedIcon);
      canvas
        ..restore()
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
    _IconCache cache,
  ) {
    final painter = cache.resolve(icon, rect.shortestSide, color);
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

  void _drawShape(Canvas canvas, Rect rect, ShapeBorder shape, Color color) {
    if (_shapePath == null || _shapePathSize != rect.size) {
      _shapePath = shape.getOuterPath(
        Offset.zero & rect.size,
        textDirection: _textDirection,
      );
      _shapePathSize = rect.size;
    }
    canvas
      ..save()
      ..translate(rect.left, rect.top)
      ..drawPath(_shapePath!, _glyphPaint..color = color)
      ..restore();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', _index))
      ..add(DoubleProperty('fill', _fill))
      ..add(DoubleProperty('itemSize', _itemSize))
      ..add(EnumProperty('textDirection', _textDirection))
      ..add(EnumProperty('unratedStyle', _unratedStyle));
  }
}
