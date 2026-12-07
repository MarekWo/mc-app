// Accent colours of the chat, from the web UI's theme.css (light and dark).
import 'package:material_ui/material_ui.dart';

class ChatColors {
  const ChatColors._({
    required this.mention,
    required this.mentionOwn,
    required this.mentionMe,
    required this.channelLink,
    required this.channelLinkOwn,
    required this.quote,
    required this.quoteBg,
    required this.quoteBorder,
    required this.link,
    required this.linkOwn,
    required this.unread,
    required this.echo,
    required this.echoBg,
    required this.meta,
    required this.sender,
    required this.senderOwn,
    required this.hash1,
    required this.hash2,
    required this.hash3,
  });

  /// `--mention-bg`, `--mention-own-bg` (pills in own bubbles).
  final Color mention, mentionOwn;

  /// A mention of the own radio's name (the app's addition).
  final Color mentionMe;
  final Color channelLink, channelLinkOwn;
  final Color quote, quoteBg, quoteBorder;
  final Color link, linkOwn;

  /// The "New messages" line.
  final Color unread;

  /// The echo badge of own messages.
  final Color echo, echoBg;

  /// The status line under a message.
  final Color meta;
  final Color sender, senderOwn;

  /// Per-hop hash size: 1 byte collides on a big mesh (worst), 3 the best.
  final Color hash1, hash2, hash3;

  Color hash(int? size) => switch (size) {
        2 => hash2,
        3 => hash3,
        _ => hash1,
      };

  static const light = ChatColors._(
    mention: Color(0xFF0D6EFD),
    mentionOwn: Color(0xFF084298),
    mentionMe: Color(0xFFC2410C),
    channelLink: Color(0xFF198754),
    channelLinkOwn: Color(0xFF0F5132),
    quote: Color(0xFF6C757D),
    quoteBg: Color(0x1A6C757D),
    quoteBorder: Color(0xFF6C757D),
    link: Color(0xFF0D6EFD),
    linkOwn: Color(0xFF084298),
    unread: Color(0xFFDC3545),
    echo: Color(0xFF198754),
    echoBg: Color(0x1A198754),
    meta: Color(0xFF6C757D),
    sender: Color(0xFF0D6EFD),
    senderOwn: Color(0xFF084298),
    hash1: Color(0xFFB8433A),
    hash2: Color(0xFF9C5811),
    hash3: Color(0xFF207A45),
  );

  static const dark = ChatColors._(
    mention: Color(0xFF2563EB),
    mentionOwn: Color(0xFF1D4ED8),
    mentionMe: Color(0xFFC2410C),
    channelLink: Color(0xFF059669),
    channelLinkOwn: Color(0xFF047857),
    quote: Color(0xFF94A3B8),
    quoteBg: Color(0x1A94A3B8),
    quoteBorder: Color(0xFF64748B),
    link: Color(0xFF60A5FA),
    linkOwn: Color(0xFF93C5FD),
    unread: Color(0xFFFF6B6B),
    echo: Color(0xFF10B981),
    echoBg: Color(0x2610B981),
    meta: Color(0xFF8593A8),
    sender: Color(0xFF60A5FA),
    senderOwn: Color(0xFF93C5FD),
    hash1: Color(0xFFF08A80),
    hash2: Color(0xFFF0B061),
    hash3: Color(0xFF7DD39A),
  );

  static ChatColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// The web UI's avatar colour: hsl(hue, 65%, 45%).
Color avatarColor(int hue) => HSLColor.fromAHSL(1, hue.toDouble(), 0.65, 0.45).toColor();
