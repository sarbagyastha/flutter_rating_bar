import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

void main() {
  RatingBar(
    ratingWidget: RatingWidget(
      full: const SizedBox(),
      half: const SizedBox(),
      empty: const SizedBox(),
    ),
    wrapAlignment: WrapAlignment.center,
    updateOnDrag: true,
    onRatingUpdate: (_) {},
  );
  RatingBar.builder(
    itemBuilder: (_, _) => const SizedBox(),
    wrapAlignment: WrapAlignment.end,
    updateOnDrag: true,
    onRatingUpdate: (_) {},
  );
}
