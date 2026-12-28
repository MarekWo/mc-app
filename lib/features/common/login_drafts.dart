import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What was entered in the login dialog of a repeater or a room.
class LoginDraft {
  const LoginDraft({required this.password, required this.save, required this.useSaved});
  final String password;
  final bool save;

  /// The try went out with the saved password, not with [password].
  final bool useSaved;
}

/// The last try to log in to each node, until one works: a distant node may
/// take a dozen tries, and the password had to be typed for each (B5).
/// In memory only, never written or logged; gone with the app's process.
/// Storing a password is a matter of a login that worked: silence does not
/// tell a wrong one from a lost answer.
class LoginDrafts {
  final _drafts = <(String, String), LoginDraft>{};

  LoginDraft? of(String serverId, String publicKey) => _drafts[(serverId, publicKey)];

  void keep(String serverId, String publicKey, LoginDraft draft) => _drafts[(serverId, publicKey)] = draft;

  /// [draft] worked. A later try with another password keeps its own.
  void worked(String serverId, String publicKey, LoginDraft draft) {
    if (identical(of(serverId, publicKey), draft)) _drafts.remove((serverId, publicKey));
  }
}

final loginDraftsProvider = Provider<LoginDrafts>((ref) => LoginDrafts());
