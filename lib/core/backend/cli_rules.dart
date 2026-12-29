// What may be sent to a repeater's console, what of it is a secret, and what its
// answers mean. The rules of `app/domain/repeater_cli.py` in mc-webui; change
// both together.
import 'dart:convert';

import 'radio_models.dart' show RegionEdit, RepeaterAction, RepeaterRegion, regionNameError;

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

/// Of those, the ones a node comes back from by itself or by a restart. For them
/// a button is enough, and the app sends the name along (B11). The list above
/// stays as the server's.
enum CliByButton { ota, tempRadio, clockReboot }

CliByButton? cliByButton(String command) {
  final t = cliFirmwareText(command);
  if (t.startsWith('start ota')) return CliByButton.ota;
  if (t.startsWith('tempradio')) return CliByButton.tempRadio;
  if (t.startsWith('clkreboot')) return CliByButton.clockReboot;
  return null;
}

/// What of a name any keyboard has: letters and the digits 0 to 9. Without symbols,
/// emoji, raised digits and the letters of mathematics that look like others.
String _typeable(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}0-9]|\p{Lm}|[\u{1D400}-\u{1D7FF}]', unicode: true), '');

/// Whether a name can be asked for at all; else a button has to do.
bool nameCanBeTyped(String name) => _typeable(name).isNotEmpty;

/// Whether [typed] stands for [name]: only letters and digits count, not their case.
/// The name itself goes to the server, not what was typed.
bool nameTyped(String typed, String name) => nameCanBeTyped(name) && _typeable(typed) == _typeable(name);

// Commands that carry a secret after their words.
const _secretWords = ['password', 'set guest.password', 'set ro.password', 'set prv.key', 'set wifi.pwd', 'set pin'];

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
  // The radio of the phone tells its Wi-Fi password when asked.
  if (cliFirmwareText(command) == 'get wifi.pwd') return '> ••••';
  if (cliMasked(command) == null) return shown;
  final secret = RegExp(r'(?:password|prv\.key|wifi\.pwd|pin)\s+(.+)$', caseSensitive: false).firstMatch(command.trim())?.group(1);
  return secret == null ? shown : shown.replaceAll(secret, '••••');
}

/// `region load`: the node would read every later line as one of the list. Never
/// sent. Mirrors `cli_refusal`.
bool cliRefused(String command) {
  final w = cliFirmwareText(command).split(' ');
  return w.length > 1 && w[0].startsWith('region') && w[1] == 'load';
}

/// Whether [given] is the node's [name], which a command it may not come back
/// from wants.
bool nodeNameConfirmed(String? given, String? name) {
  final n = name?.trim().toLowerCase() ?? '';
  return n.isNotEmpty && given?.trim().toLowerCase() == n;
}

// ------------------------------------------------------- the phone's own radio

/// The radio acts at once and says nothing.
bool ownLineIsSilent(String line) => const {'reboot', 'poweroff', 'shutdown'}.contains(cliFirmwareText(line));

/// What the phone may lose its own radio by: it is off, or gone from the Wi-Fi.
bool ownLineNeedsName(String line) =>
    const {'poweroff', 'shutdown'}.contains(cliFirmwareText(line)) || cliFirmwareText(line).startsWith('set wifi.');

final _control = RegExp(r'[\x00-\x1f\x7f]');

/// The firmware cuts the rest off without a word.
bool wifiNameFits(String ssid) => ssid.trim().isNotEmpty && utf8.encode(ssid).length <= 32 && !_control.hasMatch(ssid);

/// '': a network without a password.
bool wifiPasswordFits(String password) =>
    password.isEmpty || password.length >= 8 && utf8.encode(password).length <= 63 && !_control.hasMatch(password);

/// A private key as the firmware keeps it: 64 bytes.
bool isPrivateKeyHex(String hex) => RegExp(r'^[0-9a-fA-F]{128}$').hasMatch(hex);

// ------------------------------------------------------------------ settings

/// What `set` takes, but for the admin password, which cannot be read.
const repeaterSettingFields = {
  'name', 'guest.password', 'radio', 'tx', 'radio.rxgain', 'lat', 'lon', 'repeat', 'allow.read.only', //
  'multi.acks', 'loop.detect', 'dutycycle', 'advert.interval', 'flood.advert.interval', 'flood.max',
  'flood.max.unscoped', 'flood.max.advert', 'owner.info', 'path.hash.mode', 'rxdelay', 'txdelay',
  'direct.txdelay', 'int.thresh', 'agc.reset.interval', 'cad',
};
const _secretFields = {'password', 'guest.password'};
const _notNumbers = {'name', 'owner.info', ..._secretFields};

/// The firmware puts these into one byte before it looks at them: 300 would become
/// 44, with an `OK`.
const _byteFields = {
  'flood.max': (0, 255), 'flood.max.unscoped': (0, 255), 'flood.max.advert': (0, 255), 'path.hash.mode': (0, 255), //
  'multi.acks': (0, 255), 'int.thresh': (0, 255), 'agc.reset.interval': (0, 1023), 'tx': (-128, 127),
};

/// Whether the node gets the number that was meant; it may still refuse it.
bool settingNumberFits(String field, String value) {
  final range = _byteFields[field], n = num.tryParse(value.trim());
  return range == null || n == null || n >= range.$1 && n <= range.$2;
}

/// Bytes of the owner's text. The rest would be cut off without a word.
const maxOwnerInfoBytes = 119;

bool isSecretSetting(String field) => _secretFields.contains(field);

/// The line that writes [value] to [field]; null: it cannot be written. The
/// firmware cuts a long name or password off without a word.
String? settingLine(String field, String value) {
  if (field != 'password' && !repeaterSettingFields.contains(field)) return null;
  if (RegExp(r'[\x00-\x1f\x7f]').hasMatch(value)) return null;
  final v = value.trim();
  if (v.isEmpty && field != 'owner.info') return null;
  if (!_notNumbers.contains(field) &&
      v.toLowerCase().split(RegExp(r'[,\s]+')).any((p) => RegExp(r'^[+-]*(nan|inf)').hasMatch(p))) {
    return null;
  }
  if (_secretFields.contains(field) && (v != value || utf8.encode(v).length > 15)) return null;
  if (field == 'name' && utf8.encode(v).length > 31) return null;
  if (field == 'owner.info' && utf8.encode(v).length > maxOwnerInfoBytes) return null;
  if (!settingNumberFits(field, v)) return null;
  final line = field == 'password' ? 'password $v' : 'set $field $v';
  return cliBytes(line) > maxCliBytes ? null : line;
}

/// The node has no such setting, or its board cannot do it: no failure. Its
/// text is the only sign, as no version number tells.
bool _isUnsupported(String reply) {
  final r = reply.trim().toLowerCase();
  return r.startsWith('??:') || r.startsWith('unknown config:') || r.startsWith('error: unsupported');
}

/// The answer to `get`, as `RepeaterSettingRead` reads it.
Map<String, Object?> settingRead(String reply) {
  final r = reply.trim();
  if (r.startsWith('>')) return {'status': 'value', 'value': r.substring(1).trim()};
  return _isUnsupported(r) ? {'status': 'unsupported'} : {'status': 'failed', 'error': 'unexpected_reply'};
}

/// The answer to `set`, as `RepeaterSettingWritten` reads it. It names no field,
/// but the one to `password` repeats the password, which must be ours.
Map<String, Object?> settingWritten(String field, String value, String reply) {
  Map<String, Object?> failed(String error) => {'status': 'failed', 'error': error};
  final r = reply.trim(), low = r.toLowerCase();
  final echo = low.startsWith('password now');
  if (field == 'password' && echo) {
    final at = r.indexOf(':');
    return at >= 0 && r.substring(at + 1).trim() == value.trim() ? {'status': 'applied'} : failed('unexpected_reply');
  }
  // `>` begins the answer to a `get`.
  if (echo || low.startsWith('>') || field == 'password' && low.startsWith('ok')) return failed('unexpected_reply');
  if (_isUnsupported(r)) return {'status': 'unsupported'};
  if (low.contains('reboot')) return {'status': 'reboot_required'};
  if (low.startsWith('ok')) return {'status': 'applied'};
  if (r.isEmpty) return failed('empty_reply');
  return {...failed('refused'), if (!isSecretSetting(field)) 'message': cliReplyMasked('', r)};
}

// ------------------------------------------------------------------ actions

/// The line of an action. [now]: unix seconds. The time goes in the text: `clock
/// sync` would take the radio's clock instead.
String actionLine(RepeaterAction action, int now) => switch (action) {
      RepeaterAction.zerohopAdvert => 'advert.zerohop',
      RepeaterAction.floodAdvert => 'advert',
      RepeaterAction.clockSync => 'time $now',
      RepeaterAction.discoverNeighbours => 'discover.neighbors',
      RepeaterAction.reboot => 'reboot',
      RepeaterAction.poweroff => 'poweroff',
    };

/// The node acts at once and says nothing.
bool actionIsSilent(RepeaterAction action) => action == RepeaterAction.reboot || action == RepeaterAction.poweroff;

/// The line that removes the neighbours whose key starts with [prefix] (hex);
/// '' is all of them. Null: no prefix. The firmware would drop half a byte, and
/// match more than was meant.
String? neighbourRemoveLine(String prefix) =>
    prefix.length.isOdd || prefix.length > 64 || !RegExp(r'^[0-9a-fA-F]*$').hasMatch(prefix)
        ? null
        : 'neighbor.remove $prefix'; // the blank belongs to it, also before nothing

/// applied, refused, unsupported, or failed: an answer nobody knows.
String replyOutcome(String reply) {
  final low = reply.trim().toLowerCase();
  if (low.startsWith('ok')) return 'applied';
  if (low.startsWith('unknown command') || _isUnsupported(reply)) return 'unsupported';
  return low.replaceFirst(RegExp(r'^\(+'), '').startsWith('err') ? 'refused' : 'failed';
}

// ------------------------------------------------------------------ regions

/// The node cuts the whole tree off here, without a word; an older radio, or one
/// over BLE, cuts it even shorter.
const _treeBytes = 159;

/// The answer to `region`: a line for each, a blank more for each level, `^`
/// the home region, ` F` flood allowed. A region may be named `F` or end in `^`,
/// so the marks are taken from the right. A whole tree ends with a line break: without
/// one the last region is cut too.
({List<RepeaterRegion> entries, bool truncated}) parseRegionTree(String raw) {
  final out = <RepeaterRegion>[];
  final open = <({int depth, String name})>[];
  for (final line in raw.split('\n')) {
    final depth = line.length - line.trimLeft().length;
    var name = line.trim();
    final flood = name.endsWith(' F');
    if (flood) name = name.substring(0, name.length - 2).trimRight();
    final home = name.endsWith('^');
    if (home) name = name.substring(0, name.length - 1);
    if (name.isEmpty) continue;
    name = name.replaceFirst(RegExp('^#+'), '');
    while (open.isNotEmpty && open.last.depth >= depth) {
      open.removeLast();
    }
    out.add(RepeaterRegion(
        name: name,
        depth: depth,
        parent: open.lastOrNull?.name,
        floodAllowed: flood,
        isHome: home,
        isRoot: name == '*'));
    open.add((depth: depth, name: name));
  }
  return (entries: out, truncated: !raw.endsWith('\n') || utf8.encode(raw).length >= _treeBytes);
}

/// The answer to `region default`. Not [known]: it says something else.
({bool known, String? name}) parseDefaultScope(String reply) {
  const mark = 'default scope is';
  final at = reply.indexOf(mark);
  if (at < 0) return (known: false, name: null);
  final name = reply.substring(at + mark.length).trim();
  return (known: true, name: name.isEmpty || name == '<null>' ? null : name.replaceFirst(RegExp('^#+'), ''));
}

/// The line of a change; null: not possible. A move ([RegionEdit.move]) is an
/// `add` of what is there: the tree has to be read first.
String? regionLine(RegionEdit action, String name, String parent) {
  if (action == RegionEdit.save) return 'region save';
  if (action == RegionEdit.clearDefault) return 'region default <null>';
  if (name == '*') {
    // It is always there; only these two of it can be changed.
    if (!const {RegionEdit.allowFlood, RegionEdit.denyFlood, RegionEdit.setHome}.contains(action)) return null;
  } else if (regionNameError(name) != null) {
    return null;
  }
  final top = parent.isEmpty || parent == '*';
  return switch (action) {
    RegionEdit.add || RegionEdit.move =>
      top ? 'region put $name' : (regionNameError(parent) == null ? 'region put $name $parent' : null),
    RegionEdit.remove => 'region remove $name',
    RegionEdit.allowFlood => 'region allowf $name',
    RegionEdit.denyFlood => 'region denyf $name',
    RegionEdit.setHome => 'region home $name',
    RegionEdit.setDefault => 'region default $name',
    RegionEdit.save || RegionEdit.clearDefault => null,
  };
}

/// As [replyOutcome], with what the firmware says to each change. It takes the start of
/// a name for the whole: the answer has to be about [name].
String regionOutcome(RegionEdit action, String name, String reply) {
  final said = switch (action) {
    RegionEdit.setHome => 'home is now',
    RegionEdit.setDefault => 'default scope is now',
    RegionEdit.clearDefault => 'default scope is now <null>',
    _ => null,
  };
  final outcome = replyOutcome(reply);
  if (said == null) return outcome;
  final low = reply.trim().toLowerCase();
  String bare(String n) => n.trim().toLowerCase().replaceFirst(RegExp('^#+'), '');
  if (low.startsWith(said) && (action == RegionEdit.clearDefault || bare(low.substring(said.length)) == bare(name))) {
    return 'applied';
  }
  return outcome == 'applied' ? 'failed' : outcome;
}

/// Changes the node keeps in memory only, until a save.
bool regionUnsaved(RegionEdit action) => !const {RegionEdit.setDefault, RegionEdit.clearDefault, RegionEdit.save}.contains(action);
