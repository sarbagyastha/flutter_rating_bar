/// Shows `RatingFormField` inside a `Form`, validated with the other fields.
library;

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

class const ReviewForm({super.key}) extends StatefulWidget {
  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  static const _labels = ['Poor', 'Fair', 'Good', 'Great', 'Amazing'];

  final _formKey = GlobalKey<FormState>();
  double _rating = 0;
  String _review = '';

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Thanks! ${_rating.toStringAsFixed(0)} stars'
          '${_review.isEmpty ? '' : ': "$_review"'}',
        ),
      ),
    );
    form.reset();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Rate your stay', style: textTheme.titleMedium),
          // ▼ Behaves like any FormField: validator, onSaved, reset.
          Center(
            child: RatingFormField(
              itemSize: 40,
              itemSpacing: 4,
              itemLabelBuilder: (index) => _labels[index],
              validator: (value) =>
                  (value ?? 0) < 1 ? 'Please choose a rating' : null,
              onSaved: (value) => _rating = value ?? 0,
            ),
          ),
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Tell us more (optional)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            onSaved: (value) => _review = value?.trim() ?? '',
          ),
          FilledButton(onPressed: _submit, child: const Text('Submit review')),
        ],
      ),
    );
  }
}
