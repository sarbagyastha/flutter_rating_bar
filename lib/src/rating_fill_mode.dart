/// Which items a rating fills.
enum RatingFillMode {
  /// Every item up to the rating is filled: a rating of 3 fills items 1 to 3.
  ///
  /// This is the default.
  cumulative,

  /// Only the item the rating falls in is filled: a rating of 3 fills item 3
  /// alone, and a rating of 2.5 fills half of item 3.
  ///
  /// Use it for scales where each item stands for one choice, such as a row
  /// of mood faces. Pair it with `itemLabelBuilder` to name the choices.
  single,
}
