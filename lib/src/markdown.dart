// Announcement bodies and event descriptions are written in Markdown on
// Riung. This turns them into styled text without a Markdown package.
//
// ponytail: bold, italic, headings, bullets, links (text only), images (alt
// only), quotes and escapes. Tables and nested lists come out as plain lines.
// Use a Markdown package if bodies need more.
import 'package:flutter/widgets.dart';

final _image = RegExp(r'!\[([^\]]*)\]\([^)]*\)');
final _link = RegExp(r'\[([^\]]+)\]\([^)]*\)');
final _heading = RegExp(r'^\s{0,3}#{1,6}\s+');
final _bullet = RegExp(r'^(\s*)[-*+]\s+(\[[ xX]\]\s+)?');
final _quote = RegExp(r'^\s*>\s?');
final _rule = RegExp(r'^\s*([-*_])(\s*\1){2,}\s*$');
final _punctuation = RegExp(r'[!-/:-@\[-`{-~]');
final _word = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// The spans of [markdown], one line per source line.
List<InlineSpan> markdownSpans(String markdown) {
  final spans = <InlineSpan>[];
  var blank = 0;
  for (var line in markdown.replaceAll('\r\n', '\n').split('\n')) {
    line = line.trimRight();
    if (_rule.hasMatch(line)) continue;
    if (line.isEmpty) {
      blank++;
      continue;
    }
    if (spans.isNotEmpty) spans.add(TextSpan(text: blank > 0 ? '\n\n' : '\n'));
    blank = 0;

    // A backslash at the end of a line is a hard line break.
    if (line.endsWith(r'\')) line = line.substring(0, line.length - 1);
    line = line.replaceFirst(_quote, '');
    final heading = _heading.hasMatch(line);
    line = heading
        ? line.replaceFirst(_heading, '')
        : line.replaceFirstMapped(_bullet, (m) => '${m[1]}• ');
    line = line
        .replaceAllMapped(_image, (m) => m[1]!)
        .replaceAllMapped(_link, (m) => m[1]!);
    spans.addAll(_inline(line, bold: heading));
  }
  return spans;
}

/// [markdown] as plain text, for previews.
String markdownToPlain(String markdown) =>
    markdownSpans(markdown).map((span) => span.toPlainText()).join();

List<InlineSpan> _inline(String line, {required bool bold}) {
  final spans = <InlineSpan>[];
  final text = StringBuffer();
  var italic = false;

  void flush() {
    if (text.isEmpty) return;
    spans.add(
      TextSpan(
        text: text.toString(),
        style: TextStyle(
          fontWeight: bold ? FontWeight.bold : null,
          fontStyle: italic ? FontStyle.italic : null,
        ),
      ),
    );
    text.clear();
  }

  bool isWord(int index) =>
      index >= 0 && index < line.length && _word.hasMatch(line[index]);

  for (var i = 0; i < line.length; i++) {
    final char = line[i];
    final next = i + 1 < line.length ? line[i + 1] : '';
    if (char == r'\' && _punctuation.hasMatch(next)) {
      text.write(next);
      i++;
    } else if (char == '`') {
      // Code marks are dropped; the code itself stays.
    } else if (char == '~' && next == '~') {
      i++;
    } else if ((char == '*' || char == '_') && next == char) {
      flush();
      bold = !bold;
      i++;
    } else if (char == '*' ||
        (char == '_' && !(isWord(i - 1) && isWord(i + 1)))) {
      // An underscore inside a word, as in snake_case, is not emphasis.
      flush();
      italic = !italic;
    } else {
      text.write(char);
    }
  }
  flush();
  return spans;
}

/// Shows [markdown] as styled text.
class MarkdownText extends StatelessWidget {
  const MarkdownText(this.markdown, {super.key, this.style});

  final String markdown;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      Text.rich(TextSpan(children: markdownSpans(markdown)), style: style);
}
