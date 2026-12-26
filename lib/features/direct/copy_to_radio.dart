// A one-time copy from a paired server to a radio of the phone's own: channels
// with their keys and regions, contacts and their saved paths. Nothing is
// changed on the server, and nothing is removed from the radio.
import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import 'direct_backend.dart';

final _log = Log('copy');

/// [error] null: it is on the radio now; [notTried]: the copy ended before it.
class CopyOutcome {
  const CopyOutcome(this.name, {this.error, this.maybeDone = false, this.partly = false});
  static const notTried = 'not_tried';
  final String name;
  final String? error;

  /// No answer came: it may be on the radio all the same.
  final bool maybeDone;

  /// A contact that is there, but without every path.
  final bool partly;
}

/// The contact was copied, a path was not.
class _PathsLeft implements Exception {
  const _PathsLeft(this.code);
  final String code;
}

/// Copies one thing after the other, as the radio takes one change at a time.
/// [onRadio]: contacts the radio has already; they only get the paths.
///
/// Without the radio or the server the rest is not tried, nor are further
/// channels or contacts when there is no room for one.
Future<List<CopyOutcome>> copyToRadio({
  required MeshBackend from,
  required MeshBackend to,
  required List<ConversationSummary> channels,
  required List<Contact> contacts,
  required Set<String> onRadio,
  void Function(int done)? onProgress,
  bool Function()? cancelled,
}) async {
  final out = <CopyOutcome>[];
  var stop = false;

  /// Returns the code of what went wrong.
  Future<String?> one(String name, Future<void> Function() work, {bool skip = false}) async {
    String? error;
    var maybeDone = false, partly = false;
    if (stop || skip || (cancelled?.call() ?? false)) {
      error = CopyOutcome.notTried;
    } else {
      try {
        await work();
      } on ActionFailed catch (e) {
        error = e.code;
        maybeDone = e.maybeDone;
        if (e.isNotReachable || e.code == 'radio_timeout' || e.code == 'radio_starting') stop = true;
      } on _PathsLeft catch (e) {
        error = e.code;
        partly = true;
      } catch (e) {
        // What was copied before is there, and must be told.
        _log.i('copy_failed', {'err': e.runtimeType});
        error = 'app_internal';
        maybeDone = true;
      }
    }
    out.add(CopyOutcome(name, error: error, maybeDone: maybeDone, partly: partly));
    onProgress?.call(out.length);
    return error;
  }

  var full = false;
  for (final c in channels) {
    final error = await one(c.name, () => _channel(from, to, c), skip: full);
    if (error == 'no_free_slot') full = true;
  }
  full = false;
  for (final c in contacts) {
    final there = onRadio.contains(c.publicKey);
    final error = await one(contactLabel(c), () => _contact(from, to, c, there: there), skip: full && !there);
    if (error == 'contacts_full') full = true;
  }
  return out;
}

String contactLabel(Contact c) => c.name.trim().isEmpty ? c.publicKey.substring(0, 12) : c.name.trim();

/// No longer than the app takes, and no emoji cut in half.
String _short(String label) {
  final runes = label.runes.toList();
  while (String.fromCharCodes(runes).length > DirectBackend.maxPathLabel) {
    runes.removeLast();
  }
  return String.fromCharCodes(runes);
}

Future<void> _channel(MeshBackend from, MeshBackend to, ConversationSummary c) async {
  final share = await from.channelShare(c.id);
  final region = share.region;
  if (region != null) {
    try {
      await to.addRegion(region);
    } on ActionFailed catch (e) {
      if (e.code != 'region_exists') rethrow;
    }
  }
  await to.addChannel(ChannelInvite(name: share.name, key: share.key.toLowerCase()), region: region);
}

Future<void> _contact(MeshBackend from, MeshBackend to, Contact c, {required bool there}) async {
  // Read first: with no answer from the server nothing is half done.
  final paths = await from.savedPaths(c.publicKey);
  if (!there) {
    await to.addContact(ContactInvite(publicKey: c.publicKey, name: contactLabel(c), type: c.type == NodeType.unknown ? NodeType.chat : c.type));
  }
  // The user's own choice on this phone stays.
  final mayChoose = paths.isNotEmpty && !(await to.savedPaths(c.publicKey)).any((p) => p.primary);
  String? left;
  for (final p in paths) {
    try {
      await to.addSavedPath(c.publicKey, p.path, p.hashSize,
          label: _short(p.label), primary: mayChoose && p.primary);
    } on ActionFailed catch (e) {
      if (e.code != 'duplicate_path') left ??= e.code;
    }
  }
  if (left != null) throw _PathsLeft(left);
}
