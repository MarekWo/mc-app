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
    return 'The server at $address runs mc-webui $version, which has no API for this app. Upgrade the server to 3.0 (steps: meshcore.marwoj.net/mc-app) or keep using the web interface in the browser.';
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

  @override
  String actionFailed(String reason) {
    return 'Failed: $reason';
  }

  @override
  String get add => 'Add';

  @override
  String get addByKey => 'Add by key';

  @override
  String get addByLink => 'Add from a link';

  @override
  String get addByQr => 'Scan a QR code';

  @override
  String get addContactTitle => 'Add this contact?';

  @override
  String get addSavedPath => 'Save a path';

  @override
  String get addToCacheOnly => 'Only in the server\'s cache';

  @override
  String get addToCacheOnlyHint => 'Known to the server, not put on the radio';

  @override
  String advertAgo(String when) {
    return 'advert $when';
  }

  @override
  String get advertSent => 'Advert sent to neighbours';

  @override
  String agoDays(int n) {
    return '$n d ago';
  }

  @override
  String agoHours(int n) {
    return '$n h ago';
  }

  @override
  String agoMinutes(int n) {
    return '$n min ago';
  }

  @override
  String get agoNow => 'just now';

  @override
  String get applyPath => 'Use on the radio';

  @override
  String approveN(int n) {
    return 'Approve ($n)';
  }

  @override
  String approveProblems(String reasons) {
    return 'Not added: $reasons';
  }

  @override
  String approvedCount(int n) {
    return '$n added to the radio.';
  }

  @override
  String get autoAddAuto => 'New contacts are added automatically';

  @override
  String get autoAddManual => 'New contacts wait for approval';

  @override
  String get autoAddTap => 'Tap to read from the radio';

  @override
  String get autoAddTitle => 'Adding new contacts';

  @override
  String get autoAddTypes => 'Types added automatically';

  @override
  String get autoAddUnsupported =>
      'The radio\'s firmware has no per-type rules.';

  @override
  String get autoIgnore => 'Ignore adverts of unknown nodes';

  @override
  String get autoIgnoreHint =>
      'Nothing waits for approval; new nodes are marked ignored';

  @override
  String get blockContact => 'Block';

  @override
  String get blockContactHint => 'Its messages are hidden';

  @override
  String get contactAdded => 'Contact added';

  @override
  String get contactDeleted => 'Contact removed';

  @override
  String get contactGone => 'This contact is not known (any more).';

  @override
  String get contactName => 'Name';

  @override
  String get contactType => 'Type';

  @override
  String contactsCount(int shown, int onRadio) {
    return '$shown shown · $onRadio on the radio';
  }

  @override
  String get copyLink => 'Copy link';

  @override
  String get currentPath => 'Path on the radio';

  @override
  String get delete => 'Delete';

  @override
  String get deleteContact => 'Remove…';

  @override
  String deleteContactTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get deleteEverywhere => 'Forget it everywhere';

  @override
  String get deleteFromRadio => 'Off the radio (keep in the cache)';

  @override
  String get distance => 'Distance from the radio';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get errBadKey => '64 hex characters';

  @override
  String get errBadPath => 'Not a path of this hash size';

  @override
  String get errContactExists => 'Already known';

  @override
  String get errContactHidden => 'It is ignored or blocked';

  @override
  String get errContactsFull => 'The radio has no room for more contacts';

  @override
  String get errForbidden => 'Only the owner can do this';

  @override
  String get errNameTooLong => 'At most 31 bytes';

  @override
  String get errNotAContact => 'This is not a MeshCore contact.';

  @override
  String get errNotConnected => 'The server has no radio connected';

  @override
  String get errNotOnDevice => 'It is not on the radio';

  @override
  String get errOffline => 'The server cannot be reached';

  @override
  String get errOwnKey => 'That is the radio itself';

  @override
  String get errOwnUnknown => 'The radio\'s key is not known yet';

  @override
  String get errProtected => 'It is protected';

  @override
  String get errRadioBusy => 'The radio is busy, try again';

  @override
  String get errRadioChanged => 'The server now drives another radio';

  @override
  String get errRadioTimeout => 'The radio did not answer';

  @override
  String get favourite => 'Favourite';

  @override
  String get filterCache => 'Cache only';

  @override
  String get filterFavourites => 'Favourites';

  @override
  String get filterOnRadio => 'On the radio';

  @override
  String get firstSeen => 'First seen';

  @override
  String get hashSize => 'Path hash size';

  @override
  String hashSizeBytes(int n) {
    return '$n B';
  }

  @override
  String get hopLimit => 'Hop limit';

  @override
  String get hopLimitDirect => 'Direct only';

  @override
  String hopLimitN(int n) {
    return 'Up to $n';
  }

  @override
  String get hopLimitNone => 'No limit';

  @override
  String get ignoreContact => 'Ignore';

  @override
  String get ignoreContactHint => 'Never waits for approval again';

  @override
  String get keepPathHint => 'DM retries keep this path (no flood)';

  @override
  String get lastAdvert => 'Last advert';

  @override
  String get lastHeard => 'Last heard';

  @override
  String get linkHint => 'meshcore://contact/add?… or a public key';

  @override
  String get loading => 'Loading…';

  @override
  String get locationDenied => 'No permission for the location';

  @override
  String get locationUnavailable =>
      'The position is not available (is location on?)';

  @override
  String get loggedIn => 'Logged in';

  @override
  String get loggedOut => 'Logged out';

  @override
  String get loggingIn => 'Logging in… (the room answers over the air)';

  @override
  String get login => 'Log in';

  @override
  String get loginTimeout =>
      'No answer: wrong password, or the room is out of reach';

  @override
  String loginTitle(String name) {
    return 'Log in to $name';
  }

  @override
  String get logout => 'Log out';

  @override
  String get logoutBody =>
      'The radio stops logging in again; the room may still send posts.';

  @override
  String logoutTitle(String name) {
    return 'Log out of $name?';
  }

  @override
  String get makePrimary => 'Make primary';

  @override
  String get manualApproval => 'Approve new contacts by hand';

  @override
  String get manualApprovalHint => 'New nodes wait in this list';

  @override
  String get mapEmpty => 'No contacts with a position (for these filters).';

  @override
  String get maybeDone => 'It may have been done anyway.';

  @override
  String get moveToCache => 'Take off the radio';

  @override
  String get movedToCache => 'Taken off the radio (kept in the cache)';

  @override
  String get myContact => 'My contact (QR)';

  @override
  String get myLocation => 'My position';

  @override
  String get neverHeard => 'never';

  @override
  String get next => 'Next';

  @override
  String get noContacts => 'No contacts.';

  @override
  String get noPending => 'Nobody is waiting.';

  @override
  String get noPosition => 'unknown';

  @override
  String get noRooms => 'No room servers on the radio.';

  @override
  String get noSavedPaths => 'No saved paths.';

  @override
  String get openChat => 'Message';

  @override
  String get overwriteOldest => 'Replace the oldest when full';

  @override
  String get overwriteOldestHint => 'Favourites are kept';

  @override
  String get ownRadio => 'Own radio';

  @override
  String get path => 'Path';

  @override
  String get pathDirect => 'direct';

  @override
  String get pathFlood => 'flood';

  @override
  String pathHops(int n, String path) {
    return '$n hops: $path';
  }

  @override
  String get pathHops2 => 'Hops (hex, e.g. a1,b2)';

  @override
  String get pathInputHint => 'Empty: direct';

  @override
  String get pathLabel => 'Label';

  @override
  String get pathNotOnRadio => 'not on the radio';

  @override
  String get pathReset => 'Back to flood';

  @override
  String get pathSaved => 'Path saved';

  @override
  String get pathSet => 'Path set on the radio';

  @override
  String get paths => 'Paths';

  @override
  String pathsOf(String name) {
    return 'Paths: $name';
  }

  @override
  String get pendingTitle => 'Waiting for approval';

  @override
  String get pickServer => 'Add on which server?';

  @override
  String get position => 'Position';

  @override
  String get primaryPath => 'Primary (restored after retries)';

  @override
  String get protectContact => 'Protect';

  @override
  String get protectContactHint => 'Never removed, ignored or blocked';

  @override
  String get publicKey => 'Public key';

  @override
  String get publicKeyHint => '64 hex characters';

  @override
  String get pushToRadio => 'Put on the radio';

  @override
  String get pushedToRadio => 'Put on the radio';

  @override
  String get qrCode => 'QR code';

  @override
  String rejectN(int n) {
    return 'Reject ($n)';
  }

  @override
  String rejectedCount(int n) {
    return '$n rejected';
  }

  @override
  String get resetPath => 'Reset to flood';

  @override
  String get roleAdmin => 'admin';

  @override
  String get roleGuest => 'guest (cannot post)';

  @override
  String get roleReadOnly => 'read only';

  @override
  String get roleReadWrite => 'read and write';

  @override
  String roomHeard(String when) {
    return 'heard $when';
  }

  @override
  String roomLoggedIn(String role) {
    return 'Logged in: $role';
  }

  @override
  String get roomLoginToPost => 'Log in to this room to post.';

  @override
  String get roomNotLoggedIn => 'Not logged in';

  @override
  String get roomPassword => 'Room password';

  @override
  String get roomPasswordHint =>
      'Sent to your server only, never stored on the phone';

  @override
  String get roomStale => 'the radio reconnected: log in again';

  @override
  String get save => 'Save';

  @override
  String get saveCurrentPath => 'Save this path';

  @override
  String get savePasswordOnServer =>
      'Save the password on the server (auto re-login)';

  @override
  String get savedFromCurrent => 'saved from the radio';

  @override
  String get savedPaths => 'Saved paths';

  @override
  String get savedPathsHint => 'DM retries rotate through them';

  @override
  String get scanContactHint => 'Point at a MeshCore contact QR code';

  @override
  String get searchContacts => 'Search contacts';

  @override
  String get searchMap => 'Search on the map';

  @override
  String get selectAll => 'All';

  @override
  String get selectNone => 'None';

  @override
  String get setPath => 'Set path';

  @override
  String get share => 'Share';

  @override
  String get shareAdvert => 'Send its advert to neighbours';

  @override
  String get showOnMap => 'Map';

  @override
  String get signedAdvert => 'Signed advert';

  @override
  String get signedAdvertHint => 'The server checks its signature';

  @override
  String get storedInCache => 'only in the server\'s cache';

  @override
  String get storedOnRadio => 'on the radio';

  @override
  String get storedWhere => 'Stored';

  @override
  String get tabChats => 'Chats';

  @override
  String get tabContacts => 'Contacts';

  @override
  String get tabMap => 'Map';

  @override
  String get tabRooms => 'Rooms';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get themeTitle => 'Theme';

  @override
  String get typeChat => 'Chat';

  @override
  String get typeRepeater => 'Repeater';

  @override
  String get typeRoom => 'Room';

  @override
  String get typeSensor => 'Sensor';

  @override
  String get typeUnknown => 'Unknown';

  @override
  String get unfavourite => 'Remove from favourites';

  @override
  String get useSavedPassword => 'Use the password saved on the server';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterClear => 'Clear';

  @override
  String get filterAllTypes => 'All';

  @override
  String get filterAllPlaces => 'Anywhere';

  @override
  String get clockAhead => 'node clock ahead';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get unreadDivider => 'New messages';

  @override
  String get msgReply => 'Reply';

  @override
  String get msgQuote => 'Quote';

  @override
  String get msgEdit => 'Edit and send again';

  @override
  String get msgEditHint =>
      'Puts the text in the composer; sending makes a new message.';

  @override
  String get msgDetails => 'Details and paths';

  @override
  String get msgAnalyzer => 'Open in the analyzer';

  @override
  String msgAnalyzerIn(Object name) {
    return 'Open in $name';
  }

  @override
  String get msgAnalyzerNone => 'No analyzer is set on the server.';

  @override
  String get msgShowOnMap => 'Show the sender on the map';

  @override
  String msgBlock(Object name) {
    return 'Block $name';
  }

  @override
  String msgBlockBody(Object name) {
    return 'Messages from $name will be hidden on every device of this server. You can unblock in the web UI.';
  }

  @override
  String msgBlocked(Object name) {
    return '$name blocked.';
  }

  @override
  String msgIgnore(Object name) {
    return 'Ignore $name';
  }

  @override
  String msgIgnored(Object name) {
    return '$name ignored.';
  }

  @override
  String get resendStaleTitle => 'Repeat an old message?';

  @override
  String resendStaleBody(Object age) {
    return 'It was sent $age. Repeaters no longer remember it, so it will reach everyone in the channel as a new message.';
  }

  @override
  String get quoteTitle => 'Quote';

  @override
  String quoteBody(int bytes) {
    return 'The message is longer than $bytes bytes.';
  }

  @override
  String get quoteFull => 'Whole message';

  @override
  String get quoteShort => 'Shortened';

  @override
  String get quoteBytes => 'Bytes';

  @override
  String get routeDirect => 'Direct';

  @override
  String get routeDamaged => 'Path damaged';

  @override
  String get routeDelivered => 'decoded';

  @override
  String get routeCopied => 'Route copied.';

  @override
  String get detailsTitle => 'Message details';

  @override
  String get detailsSender => 'Sender';

  @override
  String get detailsTime => 'Received';

  @override
  String get detailsSentAt => 'Sent';

  @override
  String get detailsSenderClock => 'Sender\'s clock';

  @override
  String get detailsSnr => 'SNR';

  @override
  String get detailsHops => 'Hops';

  @override
  String get detailsHashSize => 'Hash size';

  @override
  String get detailsRegion => 'Region';

  @override
  String get detailsPacketHash => 'Packet hash';

  @override
  String get detailsPaths => 'Paths it arrived by';

  @override
  String get detailsEchoesNone => 'No copy heard.';

  @override
  String get detailsRepeatedBy => 'Repeated by';

  @override
  String get detailsMore => 'The server lists the first 200 copies only.';

  @override
  String get detailsDelivery => 'Delivery';

  @override
  String detailsAttempt(int n, int max) {
    return 'attempt $n of $max';
  }

  @override
  String get detailsRoute => 'Route';

  @override
  String detailsFailed(Object reason) {
    return 'Could not load the details ($reason).';
  }

  @override
  String hashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bytes',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String hashBytesShort(int count) {
    return '${count}B';
  }

  @override
  String echoRepeaters(int count, Object list) {
    return 'Heard repeated by $count: $list';
  }

  @override
  String get linkLive => 'Connected';

  @override
  String get linkConnecting => 'Connecting…';

  @override
  String get linkOffline => 'Offline';

  @override
  String get linkRevoked => 'Pairing revoked';

  @override
  String get regionNone => 'No region';

  @override
  String get regionTitle =>
      'Region of this channel\'s sends (set it in the web UI)';

  @override
  String get mentionsNone => 'No matching names';

  @override
  String get shareYouShared => 'You shared';

  @override
  String get shareAddContact => 'Add contact';

  @override
  String shareUpdateName(Object name) {
    return 'Rename to $name';
  }

  @override
  String get shareInContacts => 'In contacts';

  @override
  String get shareInCache => 'In the server\'s cache';

  @override
  String get shareChannelHashtag => 'Hashtag channel';

  @override
  String get shareChannelPrivate => 'Private channel';

  @override
  String shareChannelRegion(Object name) {
    return 'Region $name';
  }

  @override
  String get shareCopyLink => 'Copy link';

  @override
  String get shareOpenMaps => 'Open in maps';

  @override
  String get shareCopyCoords => 'Copy coordinates';

  @override
  String shareFromRadio(Object distance, Object bearing) {
    return '$distance $bearing of your radio';
  }

  @override
  String get cliCommand => 'Remote command (not run)';

  @override
  String channelNotHere(Object name) {
    return '#$name is not on this radio.';
  }

  @override
  String get linkFailed => 'Could not open the link.';
}
