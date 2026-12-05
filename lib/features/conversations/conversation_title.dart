import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';

/// The name to show for a conversation. The server names a direct
/// conversation of a contact it has no name for by the first 12 hex digits of
/// the key; that is shown as "Unknown contact" with the first 8 digits.
String conversationTitle(AppLocalizations l10n, ConversationSummary c) {
  if (c.id.startsWith('d:')) {
    final key = c.id.substring(2).toLowerCase();
    if (key.length >= 12 && c.name.toLowerCase() == key.substring(0, 12)) {
      return l10n.unknownContact(key.substring(0, 8));
    }
  }
  return c.name;
}
