// Which channel message passes a notification profile. A port of mc-webui's
// app/domain/notify_rules.py, for radios the app talks to directly; with a
// server the server decides. The two must agree: change both, with the table
// of notify_rules_test.dart.
import '../../core/backend/notify_models.dart';

const _letters = {
  'ą': 'a', 'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', //
  'ć': 'c', 'č': 'c', 'ç': 'c',
  'ę': 'e', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ł': 'l',
  'ń': 'n', 'ñ': 'n',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ő': 'o', 'ø': 'o',
  'ś': 's', 'š': 's', 'ß': 'ss',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ű': 'u',
  'ý': 'y', 'ÿ': 'y',
  'ź': 'z', 'ż': 'z', 'ž': 'z',
};
final _accented = RegExp('[${_letters.keys.join()}]');

/// Lower case, without accents.
String normalizeForRules(String text) => text.toLowerCase().replaceAllMapped(_accented, (m) => _letters[m[0]]!);

bool _passes(NotifyRule rule, {required String sender, required String text, required String ownName}) {
  bool has(String where, String? what) {
    final needle = normalizeForRules(what ?? '');
    return needle.isNotEmpty && normalizeForRules(where).contains(needle);
  }

  return switch (rule.type) {
    NotifyRuleType.mention => has(text, ownName),
    NotifyRuleType.text => has(text, rule.value),
    NotifyRuleType.sender => has(sender, rule.value),
  };
}

/// The same for a channel's [profiles]: one is enough. None there (deleted, or
/// none made): every message does.
bool anyProfileMatches(List<NotifyProfile> profiles, {required String sender, required String text, required String ownName}) =>
    profiles.isEmpty || profiles.any((p) => profileMatches(p, sender: sender, text: text, ownName: ownName));

/// Whether a message asks for attention on a channel with [profile]. One
/// without rules passes nothing; a rule of an unknown kind does not pass.
bool profileMatches(NotifyProfile profile, {required String sender, required String text, required String ownName}) {
  bool ok(NotifyRule r) => _passes(r, sender: sender, text: text, ownName: ownName);
  if (profile.rules.isEmpty) return false;
  return profile.matchAll ? !profile.hasUnknownRules && profile.rules.every(ok) : profile.rules.any(ok);
}
