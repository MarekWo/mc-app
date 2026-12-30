/// A link whose radio shows its name to everyone, also when it is not connected.
abstract interface class ShowsName {
  /// Lets go of the radio and listens for its name, until one [proves] what is
  /// looked for (true) or [limit] has passed. A name that proves nothing may be
  /// an old one that Android remembers, so it is listened to for [settle] more.
  /// After false the link comes back by itself; after true it stays down.
  Future<bool> watchName(String why, bool Function(String name) proves, {required Duration limit, Duration settle});
}

/// Whether [name], shown over Bluetooth by the radio that had [publicKey] and
/// was called [nameBefore], proves that it was wiped (B3): without a name of its
/// own the firmware shows "MeshCore-" and the first 8 digits of its key, a new
/// one after a wipe. One called so before proves nothing, whatever its key.
bool nameProvesWipe(String name, {required String publicKey, required String nameBefore}) {
  final digits = RegExp(r'^MeshCore-([0-9A-Fa-f]{8})$').firstMatch(name.trim())?[1]?.toLowerCase();
  return digits != null &&
      digits != publicKey.substring(0, 8).toLowerCase() &&
      digits != nameBefore.trim().toLowerCase();
}
