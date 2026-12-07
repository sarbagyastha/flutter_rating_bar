/// The index of the gallery: every section and every showcase, in order.
///
/// To find the code behind a card, look up its title here and open the file
/// in `sourcePath` (relative to `lib/`).
library;

import 'package:flutter_rating_bar_example/gallery/showcase.dart';
import 'package:flutter_rating_bar_example/showcases/basics/builder_rating.dart';
import 'package:flutter_rating_bar_example/showcases/basics/icon_rating.dart';
import 'package:flutter_rating_bar_example/showcases/basics/image_items_rating.dart';
import 'package:flutter_rating_bar_example/showcases/basics/shape_rating.dart';
import 'package:flutter_rating_bar_example/showcases/behavior/callbacks.dart';
import 'package:flutter_rating_bar_example/showcases/behavior/controlled_rating.dart';
import 'package:flutter_rating_bar_example/showcases/behavior/half_and_step.dart';
import 'package:flutter_rating_bar_example/showcases/behavior/layout.dart';
import 'package:flutter_rating_bar_example/showcases/behavior/min_max_clear.dart';
import 'package:flutter_rating_bar_example/showcases/display/indicator.dart';
import 'package:flutter_rating_bar_example/showcases/display/summary.dart';
import 'package:flutter_rating_bar_example/showcases/expressive/expressive_glow.dart';
import 'package:flutter_rating_bar_example/showcases/expressive/expressive_indicator.dart';
import 'package:flutter_rating_bar_example/showcases/expressive/expressive_theme.dart';
import 'package:flutter_rating_bar_example/showcases/expressive/hero_morph.dart';
import 'package:flutter_rating_bar_example/showcases/expressive/morph_pairs.dart';
import 'package:flutter_rating_bar_example/showcases/expressive/motion_schemes.dart';
import 'package:flutter_rating_bar_example/showcases/expressive/springs_lab.dart';
import 'package:flutter_rating_bar_example/showcases/recipes/feedback_prompt.dart';
import 'package:flutter_rating_bar_example/showcases/recipes/product_card.dart';
import 'package:flutter_rating_bar_example/showcases/recipes/review_form.dart';
import 'package:flutter_rating_bar_example/showcases/styling/classic_motion.dart';
import 'package:flutter_rating_bar_example/showcases/styling/labels.dart';
import 'package:flutter_rating_bar_example/showcases/styling/theming.dart';
import 'package:flutter_rating_bar_example/showcases/styling/unrated_styles.dart';
import 'package:flutter_rating_bar_example/showcases/styling/value_colors.dart';
import 'package:material_ui/material_ui.dart';

const gallerySections = <GallerySection>[
  GallerySection(
    label: 'Expressive',
    icon: Icons.auto_awesome_outlined,
    selectedIcon: Icons.auto_awesome,
    headline: 'Material 3 Expressive',
    description:
        'Shapes that morph as they fill, spring physics, a press bounce and '
        'a staggered cascade, all colored by your ColorScheme.',
    showcases: [
      Showcase(
        title: 'Shape morphing',
        description:
            'RatingBar.morph turns each item from an unrated to a rated '
            'MaterialShapes shape. Tap, drag or use the arrow keys.',
        sourcePath: 'showcases/expressive/hero_morph.dart',
        builder: HeroMorph.new,
        wide: true,
      ),
      Showcase(
        title: 'Motion schemes',
        description:
            'The same rating with the standard and the expressive springs. '
            'Expressive overshoots; standard settles calmly.',
        sourcePath: 'showcases/expressive/motion_schemes.dart',
        builder: MotionSchemes.new,
      ),
      Showcase(
        title: 'Springs lab',
        description:
            'Tune the spatial and effects springs, the press bounce and the '
            'stagger delay between items.',
        sourcePath: 'showcases/expressive/springs_lab.dart',
        builder: SpringsLab.new,
      ),
      Showcase(
        title: 'Morph pairs',
        description:
            'Any two MaterialShapes can be paired: the unrated shape morphs '
            'into the rated one.',
        sourcePath: 'showcases/expressive/morph_pairs.dart',
        builder: MorphPairs.new,
      ),
      Showcase(
        title: 'Expressive indicator',
        description:
            'A read-only RatingBar.morph shows any fraction and cascades '
            'from one value to the next.',
        sourcePath: 'showcases/expressive/expressive_indicator.dart',
        builder: ExpressiveIndicator.new,
      ),
      Showcase(
        title: 'Expressive theme',
        description:
            'RatingBarThemeData.expressive(colorScheme) styles every rating '
            'widget below it. Try another seed color in the app bar.',
        sourcePath: 'showcases/expressive/expressive_theme.dart',
        builder: ExpressiveTheme.new,
      ),
      Showcase(
        title: 'Glow',
        description:
            'A glow that follows each shape outline and lights only the '
            'rated part, shown on the interactions you choose.',
        sourcePath: 'showcases/expressive/expressive_glow.dart',
        builder: ExpressiveGlow.new,
      ),
    ],
  ),
  GallerySection(
    label: 'Basics',
    icon: Icons.star_outline_rounded,
    selectedIcon: Icons.star_rounded,
    headline: 'Building blocks',
    description:
        'Five ways to describe the items: an icon, a shape, a morph, any '
        'widget, or separate full, half and empty widgets.',
    showcases: [
      Showcase(
        title: 'Icons',
        description:
            'RatingBar.icon paints an icon glyph directly. It is the fastest '
            'variant.',
        sourcePath: 'showcases/basics/icon_rating.dart',
        builder: IconRating.new,
      ),
      Showcase(
        title: 'Shapes',
        description:
            'RatingBar.shape draws any ShapeBorder, crisp at any size and '
            'without fonts or assets.',
        sourcePath: 'showcases/basics/shape_rating.dart',
        builder: ShapeRating.new,
      ),
      Showcase(
        title: 'Any widget',
        description:
            'RatingBar.builder builds a different widget for each item; the '
            'unrated part is masked for you, or drawn by emptyItemBuilder. '
            'separatorBuilder goes between items.',
        sourcePath: 'showcases/basics/builder_rating.dart',
        builder: BuilderRating.new,
      ),
      Showcase(
        title: 'Full, half and empty images',
        description:
            'RatingBar(items: RatingItems(...)) paints your own widgets as '
            'given, here three PNG assets.',
        sourcePath: 'showcases/basics/image_items_rating.dart',
        builder: ImageItemsRating.new,
      ),
    ],
  ),
  GallerySection(
    label: 'Behavior',
    icon: Icons.touch_app_outlined,
    selectedIcon: Icons.touch_app,
    headline: 'Input behavior',
    description: 'Precision, limits, controlled values, callbacks and layout.',
    showcases: [
      Showcase(
        title: 'Half and step ratings',
        description:
            'Whole stars, halves, or any step size such as 0.1 with stepSize.',
        sourcePath: 'showcases/behavior/half_and_step.dart',
        builder: HalfAndStep.new,
      ),
      Showcase(
        title: 'Controlled rating',
        description:
            'Pass rating to drive the bar from its parent and keep it in '
            'sync with other controls.',
        sourcePath: 'showcases/behavior/controlled_rating.dart',
        builder: ControlledRating.new,
      ),
      Showcase(
        title: 'Limits and clearing',
        description: 'minRating, maxRating and allowClear.',
        sourcePath: 'showcases/behavior/min_max_clear.dart',
        builder: MinMaxClear.new,
      ),
      Showcase(
        title: 'Callbacks',
        description:
            'onRatingStart, onRatingUpdate, onRatingEnd and onHover, logged '
            'as they fire.',
        sourcePath: 'showcases/behavior/callbacks.dart',
        builder: Callbacks.new,
      ),
      Showcase(
        title: 'Layout',
        description:
            'Horizontal or vertical, left-to-right or right-to-left, and any '
            'number of items with spacing.',
        sourcePath: 'showcases/behavior/layout.dart',
        builder: LayoutShowcase.new,
      ),
    ],
  ),
  GallerySection(
    label: 'Styling',
    icon: Icons.palette_outlined,
    selectedIcon: Icons.palette,
    headline: 'Styling',
    description:
        'Unrated styles, colors that follow the value, labels, scoped themes '
        'and classic duration-based motion.',
    showcases: [
      Showcase(
        title: 'Unrated styles',
        description:
            'Mask, grayscale or opacity for the unrated part. Grayscale suits '
            'multi-color items such as emoji.',
        sourcePath: 'showcases/styling/unrated_styles.dart',
        builder: UnratedStyles.new,
      ),
      Showcase(
        title: 'Colors by value',
        description: 'ratedColorBuilder picks the color from the rating.',
        sourcePath: 'showcases/styling/value_colors.dart',
        builder: ValueColors.new,
      ),
      Showcase(
        title: 'Labels',
        description:
            'itemLabelBuilder names each item for tooltips, semantics and '
            'screen reader announcements.',
        sourcePath: 'showcases/styling/labels.dart',
        builder: Labels.new,
      ),
      Showcase(
        title: 'Scoped theme',
        description:
            'RatingBarTheme sets defaults for every rating widget in a '
            'subtree.',
        sourcePath: 'showcases/styling/theming.dart',
        builder: Theming.new,
      ),
      Showcase(
        title: 'Classic motion',
        description:
            'Without a motion scheme, fills animate with a duration and a '
            'curve instead of springs.',
        sourcePath: 'showcases/styling/classic_motion.dart',
        builder: ClassicMotion.new,
      ),
    ],
  ),
  GallerySection(
    label: 'Display',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
    headline: 'Read-only display',
    description: 'Show ratings that users cannot change.',
    showcases: [
      Showcase(
        title: 'Indicator',
        description:
            'A RatingBar without onRatingUpdate displays any fractional '
            'value, such as an average of 3.7.',
        sourcePath: 'showcases/display/indicator.dart',
        builder: Indicator.new,
      ),
      Showcase(
        title: 'Summary',
        description:
            'RatingSummary: an app-store-style average with a histogram.',
        sourcePath: 'showcases/display/summary.dart',
        builder: Summary.new,
      ),
    ],
  ),
  GallerySection(
    label: 'Recipes',
    icon: Icons.dashboard_customize_outlined,
    selectedIcon: Icons.dashboard_customize,
    headline: 'Recipes',
    description: 'Complete patterns you can copy into an app.',
    showcases: [
      Showcase(
        title: 'Review form',
        description:
            'RatingFormField with validation inside a Form, next to a text '
            'field.',
        sourcePath: 'showcases/recipes/review_form.dart',
        builder: ReviewForm.new,
      ),
      Showcase(
        title: 'Product card',
        description:
            'A compact indicator on a product tile that opens the full '
            'summary.',
        sourcePath: 'showcases/recipes/product_card.dart',
        builder: ProductCard.new,
      ),
      Showcase(
        title: 'Feedback prompt',
        description:
            'A labeled morphing bar that asks a follow-up question based on '
            'the answer.',
        sourcePath: 'showcases/recipes/feedback_prompt.dart',
        builder: FeedbackPrompt.new,
      ),
    ],
  ),
];
