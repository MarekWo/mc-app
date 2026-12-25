import 'package:mc_protocol/mc_protocol.dart' show LinkTrouble;

import '../../l10n/app_localizations.dart';
import 'engine/radio_engine.dart' show EngineLink;

/// Another radio answers at the address.
const wrongRadioCode = 'link_wrong_radio';

extension LinkTroubleCode on LinkTrouble {
  /// As error codes are written elsewhere (`ActionFailed.code`).
  String get code => 'link_$name';
}

/// What a link problem means and what to do about it; null for other codes.
String? linkTroubleText(AppLocalizations l10n, String? code) {
  if (code == wrongRadioCode) return l10n.linkWrongRadio;
  for (final t in LinkTrouble.values) {
    if (t.code != code) continue;
    return switch (t) {
      LinkTrouble.bluetoothOff => l10n.linkBluetoothOff,
      LinkTrouble.noPermission => l10n.linkNoPermission,
      LinkTrouble.notFound => l10n.linkNotFound,
      LinkTrouble.inUse => l10n.linkInUse,
      LinkTrouble.pairing => l10n.linkPairing,
      LinkTrouble.usbMissing => l10n.linkUsbMissing,
      LinkTrouble.usbRefused => l10n.linkUsbRefused,
      LinkTrouble.unreachable => l10n.linkUnreachable,
    };
  }
  return null;
}

/// The state of a radio as the service reports it (`ServiceLink.stateName`):
/// the link, or the problem code while it cannot connect.
({EngineLink link, String? trouble}) parseLinkState(String name) {
  if (name == EngineLink.wrongRadio.name) return (link: EngineLink.wrongRadio, trouble: wrongRadioCode);
  final trouble = LinkTrouble.values.asNameMap()[name];
  if (trouble != null) return (link: EngineLink.connecting, trouble: trouble.code);
  return (link: EngineLink.values.asNameMap()[name] ?? EngineLink.connecting, trouble: null);
}
