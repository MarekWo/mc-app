// What may be sent to a repeater's console, and what of it is a secret. The rules
// of `app/domain/repeater_cli.py` in mc-webui; change both together.
import 'dart:convert';

/// Bytes of one command (firmware 1.18; the server says when the radio
/// takes one less).
const maxCliBytes = 160;

int cliBytes(String command) => utf8.encode(command).length;

/// A command as the node's firmware reads it: without leading blanks and the
/// optional two-byte `XX|` prefix, blanks collapsed, lower case. Mirrors
/// `_firmware_text` in mc-webui `app/domain/repeater_cli.py`.
String cliFirmwareText(String command) {
  List<int> raw = utf8.encode(command);
  List<int> lstrip(List<int> b) {
    var i = 0;
    while (i < b.length && b[i] == 0x20) {
      i++;
    }
    return b.sublist(i);
  }

  raw = lstrip(raw);
  while (raw.length > 2 && raw[2] == 0x7c) {
    raw = lstrip(raw.sublist(3));
  }
  final text = utf8.decode(raw, allowMalformed: true);
  return text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).join(' ').toLowerCase();
}

// What a remote node may not come back from: off for good, unreachable, or
// with another key. The server refuses these without `confirm_name` (400
// invalid_request, no field to tell it apart), so the app asks first. Keep in
// step with `_LOCK_OUT` in mc-webui `app/domain/repeater_cli.py`.
const _lockOut = [
  'poweroff',
  'shutdown',
  'erase',
  'start ota',
  'clkreboot',
  'tempradio',
  'set radio ',
  'set freq ',
  'set prv.key',
];

/// The server wants the repeater's name along with this command.
bool cliNeedsName(String command) {
  final t = '${cliFirmwareText(command)} ';
  return _lockOut.any(t.startsWith);
}

// Commands that carry a secret after their words.
const _secretWords = ['password', 'set guest.password', 'set ro.password', 'set prv.key'];

/// The command with its secret replaced, or null when it carries none. Such
/// commands are never kept in the history; the transcript keeps them masked.
String? cliMasked(String command) {
  final t = cliFirmwareText(command);
  for (final w in _secretWords) {
    if (t.startsWith('$w ')) return '$w ••••';
  }
  return null;
}

/// The [reply] to a [command] without the secret: the firmware repeats a new
/// password, cut to 15 bytes. Also in the answer to another command, which may be
/// a late one.
String cliReplyMasked(String command, String reply) {
  final shown = reply.replaceFirstMapped(
      RegExp(r'^(\s*(?:..\|)?\s*password now:).*$', caseSensitive: false, dotAll: true), (m) => '${m[1]} ••••');
  if (cliMasked(command) == null) return shown;
  final secret = RegExp(r'(?:password|prv\.key)\s+(.+)$', caseSensitive: false).firstMatch(command.trim())?.group(1);
  return secret == null ? shown : shown.replaceAll(secret, '••••');
}

/// `region load`: the node would read every later line as one of the list. Never
/// sent. Mirrors `cli_refusal`.
bool cliRefused(String command) {
  final w = cliFirmwareText(command).split(' ');
  return w.length > 1 && w[0].startsWith('region') && w[1] == 'load';
}
