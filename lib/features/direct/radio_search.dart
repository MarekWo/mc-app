// Search in the messages of a radio's database: what the user typed as an
// expression of the full-text index, and the part of a message to show. The
// rules are the server's (mc-webui, app/services/search.py).
import '../../core/backend/mesh_backend.dart' show ActionFailed;

/// What the index takes for a word: letters and digits, with their marks. Not a
/// mark alone, as emoji carry one (U+FE0F).
final _word = RegExp(r'[\p{L}\p{N}\p{Co}][\p{L}\p{N}\p{M}\p{Co}]*', unicode: true);

/// The index knows accents, but not that ł is an l (see step 6 of the schema).
String _fold(String s) => s.replaceAll('ł', 'l').replaceAll('Ł', 'L');

/// Every word must be there; the last one may be the start of a word, but for
/// a single character. Nothing in [query] is an operator.
String searchExpression(String query) {
  final words = [for (final m in _word.allMatches(_fold(query))) m[0]!];
  if (words.isEmpty) throw const ActionFailed('no_words');
  final prefix = words.last.runes.length > 1 ? ' *' : '';
  return '${words.map((w) => '"$w"').join(' ')}$prefix';
}

const _length = 160, _lead = 40;

/// About 160 characters of [text] around the first match, and the matches in
/// them. [marked] is the text as the index gives it, each match between [open]
/// and [close]; its letters may be folded, but none is added or lost.
({String text, List<(int, int)> ranges}) searchSnippet(String text, String marked, String open, String close) {
  final ranges = <(int, int)>[];
  final pieces = marked.split(open);
  var at = pieces.first.runes.length;
  for (final piece in pieces.skip(1)) {
    final end = piece.indexOf(close);
    if (end < 0) break;
    final inner = piece.substring(0, end).runes.length;
    ranges.add((at, at + inner));
    at += inner + piece.substring(end + close.length).runes.length;
  }
  final runes = text.runes.toList();
  if (at != runes.length) ranges.clear();
  var start = 0;
  if (runes.length > _length && ranges.isNotEmpty) {
    start = (ranges.first.$1 - _lead).clamp(0, runes.length - _length);
  }
  final part = runes.skip(start).take(_length).toList();
  return (
    text: String.fromCharCodes(part),
    ranges: [
      for (final (a, b) in ranges)
        if (a - start < part.length) (a - start, (b - start).clamp(0, part.length)),
    ],
  );
}
