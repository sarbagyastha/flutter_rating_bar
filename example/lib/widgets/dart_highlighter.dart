import 'package:material_ui/material_ui.dart';

/// A small, dependency-free Dart syntax highlighter for the source sheet.
///
/// It colors comments, strings, numbers, annotations, keywords and type
/// names; good enough for reading the showcase files.
TextSpan highlightDart(
  String source, {
  required TextStyle style,
  required ColorScheme colorScheme,
}) {
  final comment = style.copyWith(
    color: colorScheme.onSurfaceVariant,
    fontStyle: FontStyle.italic,
  );
  final string = style.copyWith(color: colorScheme.tertiary);
  final number = style.copyWith(color: colorScheme.error);
  final keyword = style.copyWith(
    color: colorScheme.primary,
    fontWeight: FontWeight.w600,
  );
  final type = style.copyWith(color: colorScheme.secondary);

  final spans = <TextSpan>[];
  var last = 0;
  for (final match in _token.allMatches(source)) {
    if (match.start > last) {
      spans.add(TextSpan(text: source.substring(last, match.start)));
    }
    final text = match[0]!;
    final TextStyle? tokenStyle;
    if (match[1] != null) {
      tokenStyle = comment;
    } else if (match[2] != null) {
      tokenStyle = string;
    } else if (match[3] != null) {
      tokenStyle = keyword;
    } else if (match[4] != null) {
      tokenStyle = number;
    } else if (_keywords.contains(text)) {
      tokenStyle = keyword;
    } else if (text.startsWith(RegExp('_?[A-Z]'))) {
      tokenStyle = type;
    } else {
      tokenStyle = null;
    }
    spans.add(TextSpan(text: text, style: tokenStyle));
    last = match.end;
  }
  if (last < source.length) spans.add(TextSpan(text: source.substring(last)));
  return TextSpan(style: style, children: spans);
}

final _token = RegExp(
  // 1: comments, 2: strings, 3: annotations, 4: numbers, else: identifiers.
  r'(//[^\n]*|/\*[\s\S]*?\*/)'
  r"|('(?:\\.|[^'\\\n])*'|"
  r'"(?:\\.|[^"\\\n])*")'
  r'|(@\w+)'
  r'|(\b\d+(?:\.\d+)?\b)'
  r'|\b[A-Za-z_]\w*\b',
);

const _keywords = {
  'abstract', 'as', 'async', 'await', 'break', 'case', 'class', 'const', //
  'continue', 'default', 'else', 'enum', 'extends', 'false', 'final', //
  'for', 'get', 'if', 'import', 'in', 'is', 'late', 'library', 'new', //
  'null', 'required', 'return', 'set', 'static', 'super', 'switch', //
  'this', 'true', 'var', 'void', 'when', 'while', 'with', 'yield', //
};
