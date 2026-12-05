// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'mc-app';

  @override
  String get serversTitle => 'Servers';

  @override
  String get addServer => 'Add server';

  @override
  String get noServersYet =>
      'No server yet. Pair this phone with your mc-server: in its web UI open Devices and show a pairing code.';

  @override
  String get serverAddress => 'Server address';

  @override
  String get proxySection => 'Reverse proxy login (HTTP Basic)';

  @override
  String get proxySectionHint =>
      'Only if a proxy in front of the server asks for a user and password.';

  @override
  String get proxyUser => 'Proxy user';

  @override
  String get proxyPassword => 'Proxy password';

  @override
  String get pairingCode => 'Pairing code';

  @override
  String get deviceName => 'Device name';

  @override
  String get scanQr => 'Scan QR code';

  @override
  String get pairButton => 'Pair';

  @override
  String get errInvalidAddress =>
      'Enter an http or https address, without a user name.';

  @override
  String get errEnterCode => 'Enter the pairing code.';

  @override
  String get errProxyAuth =>
      'The proxy in front of the server asks for a login. Enter the proxy user and password.';

  @override
  String get errProxyAuthWrong => 'The proxy refused this user or password.';

  @override
  String get errSetupRequired =>
      'The server has no owner password yet. Finish its setup in the web UI first.';

  @override
  String get errAppTooOld =>
      'This server needs a newer mc-app. Update the app.';

  @override
  String get errApiUnsupported =>
      'This server speaks an API version this app does not know.';

  @override
  String get errPairingNotOffered =>
      'This server does not offer pairing codes.';

  @override
  String errPairFailed(String reason) {
    return 'Pairing failed ($reason).';
  }

  @override
  String errUnreachable(String reason) {
    return 'Cannot reach the server ($reason).';
  }

  @override
  String get errQrNotPairing =>
      'This QR code is not an mc-server pairing code.';

  @override
  String get plainHttpWarning =>
      'Plain HTTP: the token travels unencrypted. Use it only on your own network.';

  @override
  String get legacyTitle => 'Server update needed';

  @override
  String legacyBody(String address, String version) {
    return 'The server at $address runs mc-webui $version, which has no API for this app. Update the server to 3.0 (the one-click updater in its web UI), or keep using its web UI in a browser.';
  }

  @override
  String get noConversations => 'No conversations yet.';

  @override
  String get statusOffline => 'Offline: showing saved data';

  @override
  String get statusConnecting => 'Connecting…';

  @override
  String get statusLive => 'Live';

  @override
  String get statusRevoked =>
      'This device was removed on the server. Pair it again.';

  @override
  String syncFailed(String reason) {
    return 'Last sync failed ($reason).';
  }

  @override
  String get messagesEmpty => 'No messages stored yet.';

  @override
  String get you => 'You';

  @override
  String get deliveryPending => 'sending';

  @override
  String get deliveryDelivered => 'delivered';

  @override
  String get deliveryFailed => 'failed';

  @override
  String hops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hops',
      one: '1 hop',
      zero: 'direct',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get notificationsSwitch => 'Notifications';

  @override
  String get notificationsSwitchSubtitle =>
      'Keeps a connection to your servers in the background. Android shows a permanent notification while it runs.';

  @override
  String get notificationPermissionDenied =>
      'Android does not allow mc-app to show notifications. Allow them in the system settings.';

  @override
  String get batteryTitle => 'Battery optimisation';

  @override
  String get batteryExempt =>
      'mc-app is not battery-optimised: alerts arrive at once.';

  @override
  String get batteryNotExempt =>
      'mc-app is battery-optimised: on some phones (Samsung) alerts then arrive late, sometimes by an hour.';

  @override
  String get batteryExplain =>
      'To get alerts at once, Android must let mc-app keep its connection while the phone sleeps. On the next screen show all apps, find mc-app and choose \"Don\'t optimise\" (Samsung: Apps, mc-app, Battery, Unrestricted).';

  @override
  String get batteryOpenSettings => 'Open battery settings';

  @override
  String get batteryWarningBanner =>
      'Alerts may come late: battery optimisation is on for mc-app.';

  @override
  String get fix => 'Fix';

  @override
  String get removeServer => 'Remove server';

  @override
  String removeServerConfirm(String name) {
    return 'Remove $name from this phone? Its saved messages are deleted here. The device stays on the server\'s list until you revoke it there.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get remove => 'Remove';

  @override
  String get roleViewer => 'viewer';

  @override
  String get roleOwner => 'owner';

  @override
  String get serviceStarting => 'Starting…';

  @override
  String serviceConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connected to $count servers',
      one: 'Connected to the server',
    );
    return '$_temp0';
  }

  @override
  String serviceConnecting(int live, int total) {
    return 'Connected to $live of $total, reconnecting…';
  }

  @override
  String get serviceNoNetwork => 'Waiting for network';

  @override
  String get serviceNoServers => 'No paired server';

  @override
  String get channelMessages => 'Messages';

  @override
  String get channelMessagesSilent => 'Messages (silent)';

  @override
  String get channelConnection => 'Connection';

  @override
  String get channelConnectionDescription =>
      'Permanent notice while mc-app keeps a connection to your servers';

  @override
  String get scanTitle => 'Scan pairing code';

  @override
  String get scanHint =>
      'Point the camera at the QR code on the server\'s Devices screen.';

  @override
  String get refresh => 'Refresh';

  @override
  String get unknownSender => 'unknown';

  @override
  String get composerHint => 'Message';

  @override
  String get send => 'Send';

  @override
  String byteCounter(int used, int max) {
    return '$used/$max bytes';
  }

  @override
  String byteCounterNoLimit(int used) {
    return '$used bytes';
  }

  @override
  String textTooLongChannel(int max) {
    return 'Too long: the radio cuts a channel message after $max bytes (its name comes first).';
  }

  @override
  String textTooLong(int max) {
    return 'Too long: at most $max bytes.';
  }

  @override
  String get outgoingSending => 'sending…';

  @override
  String get outgoingStalled => 'not confirmed yet, tap to retry';

  @override
  String outgoingUnknown(String reason) {
    return 'may not have been sent ($reason), tap';
  }

  @override
  String outgoingFailed(String reason) {
    return 'not sent ($reason), tap';
  }

  @override
  String get retry => 'Retry';

  @override
  String get sendAgain => 'Send again';

  @override
  String get discard => 'Discard';

  @override
  String get sendAgainTitle => 'Send again?';

  @override
  String get sendAgainBody =>
      'The radio did not confirm this message. It may have gone out already; sending again can deliver it twice.';

  @override
  String get resend => 'Repeat on air';

  @override
  String get resendHint =>
      'The same packet again, for repeaters that missed it.';

  @override
  String get resendDone => 'Repeated.';

  @override
  String resendFailed(String reason) {
    return 'Not repeated ($reason).';
  }

  @override
  String get copyText => 'Copy text';

  @override
  String get copied => 'Copied.';

  @override
  String olderFailed(String reason) {
    return 'Could not load older messages ($reason).';
  }

  @override
  String get noOlder => 'Beginning of the conversation.';

  @override
  String unknownContact(String prefix) {
    return 'Unknown contact $prefix';
  }

  @override
  String echoes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'heard $count×',
      one: 'heard 1×',
    );
    return '$_temp0';
  }

  @override
  String get openWebUi => 'Full web UI';

  @override
  String get webUiOpenInBrowser => 'Open in browser';

  @override
  String webUiLoadFailed(String reason) {
    return 'The page did not load ($reason).';
  }

  @override
  String get legacyOpenWebUi => 'Open the web UI';

  @override
  String get legacySave => 'Keep this server in the list (web UI only)';

  @override
  String legacyServerSubtitle(String version) {
    return 'web UI only (server $version)';
  }

  @override
  String get wrapperImportTitle => 'Servers from the previous app';

  @override
  String get wrapperImportBody =>
      'mc-webui (the earlier version of this app) had these addresses saved. Tap one to pair this phone with it; you need a pairing code from the server\'s web UI (Devices).';

  @override
  String get wrapperImportDismiss => 'Not now';

  @override
  String get wrapperImportProxy => 'proxy login saved';

  @override
  String get diagnosticLog => 'Diagnostic log';

  @override
  String diagnosticLogSubtitle(String path) {
    return 'Writes connection events (no message texts, no passwords) to $path';
  }

  @override
  String version(String version) {
    return 'Version $version';
  }
}
