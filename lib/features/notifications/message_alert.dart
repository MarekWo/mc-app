/// A message the user is told about, whoever decided it: a server's notify
/// frame, or the app's own rules for a radio.
class MessageAlert {
  const MessageAlert({
    required this.message,
    required this.title,
    required this.preview,
    required this.sender,
    required this.group,
    required this.sound,
    this.conversation,
    this.ts,
  });

  /// `cm:<n>` or `dm:<n>`, unique per radio.
  final String message;

  /// `c:` or `d:`; null: not known, the alert stands alone.
  final String? conversation;
  final String title;
  final String preview;

  /// '' when not known.
  final String sender;

  /// More than one person writes there (a channel or a room).
  final bool group;
  final bool sound;

  /// Unix seconds.
  final int? ts;
}
