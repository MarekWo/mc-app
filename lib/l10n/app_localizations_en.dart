// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get imagePreviewsSwitch => 'Image previews in chats';

  @override
  String get imagePreviewsSubtitle =>
      'Shows a picture under a link to an image (.jpg, .png, .gif, .webp). The picture is downloaded straight from the site in the link, so that site sees your phone\'s IP address, also for messages from other people. Off: only the link is shown.';

  @override
  String get imagePreviewLabel => 'Image preview';

  @override
  String get imageOpenBrowser => 'Open in browser';

  @override
  String get imageLoadFailed => 'Could not load the image.';

  @override
  String get appTitle => 'mc-app';

  @override
  String get serversTitle => 'Servers';

  @override
  String get addServer => 'Add server';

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
  String get demoTitle => 'No server of your own?';

  @override
  String get demoHint =>
      'Try the public demo server as a guest: read the channels and write to them. Nothing to set up; your access is dropped after 14 days unused.';

  @override
  String get demoButton => 'Try the demo';

  @override
  String get demoRejoinHint =>
      'Your demo access was dropped (unused too long, or the demo was reset). Join again with one tap.';

  @override
  String get demoRejoinButton => 'Join the demo again';

  @override
  String get demoBadge => 'demo';

  @override
  String errDemoFailed(String reason) {
    return 'Could not join the demo ($reason).';
  }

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
      'Alerts for new messages from your servers and the connected radio. To receive them from servers, the app keeps a connection in the background; Android shows a permanent notification meanwhile. The connection to a radio, with its notification, stays on even when this is off.';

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
  String get serviceNoServers => 'No connection to keep';

  @override
  String get channelMessages => 'Messages';

  @override
  String get channelMessagesSilent => 'Messages (silent)';

  @override
  String get channelConnection => 'Connection';

  @override
  String get channelConnectionDescription =>
      'Permanent notice while mc-app keeps a connection to your servers or to a radio';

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
  String unreadAlerts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n unread notifications',
      one: '1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String composerHintAs(String name) {
    return 'Writing as $name';
  }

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
  String get pushAndSendAgain => 'Put on the radio and send again';

  @override
  String get outNotOnRadio => 'the contact is not on the radio';

  @override
  String get dmNotOnRadioHint =>
      'This contact is not on the radio, so messages will not go out.';

  @override
  String get outContactUnknown => 'the server does not know this contact';

  @override
  String get outChannelUnknown => 'the server no longer has this channel';

  @override
  String get outNotConnected => 'the server has no radio connected';

  @override
  String get outRadioTimeout => 'the radio did not answer';

  @override
  String get outRadioRejected => 'the radio refused it';

  @override
  String get outScopeTimeout => 'the radio did not take the region';

  @override
  String get outRadioChanged => 'the server now drives another radio';

  @override
  String get outLoginRequired => 'log in to this room first';

  @override
  String get outReadOnly => 'this room is read-only for you';

  @override
  String get outForbidden => 'this device may not send here';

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
  String get keepPath => 'Keep path';

  @override
  String get keepPathInfo =>
      'When a direct message gets no confirmation, the retries use the path on the radio and the saved paths, but never reset the path and never switch to flood. When the radio has no path for this contact, the first sends go by flood anyway, even with saved paths.';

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
  String pathMaxHops(int n) {
    return 'At most $n hops at this hash size';
  }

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
  String get batteryScaleTitle => 'Radio battery in percent';

  @override
  String get batteryScaleLinear => 'Linear';

  @override
  String get batteryScaleCurve => 'Discharge curve';

  @override
  String get batteryScaleHint =>
      'How the battery percentage over the chats is worked out from the voltage. Linear: 3.0 V is 0% and 4.2 V is 100%, close to what the MeshCore app shows. Discharge curve: closer to the charge that is left in a lithium battery, so it reads lower in the middle. The warning colours are the same in both.';

  @override
  String get batteryUnitHint =>
      'Radio battery: tap to switch between percent and volts';

  @override
  String get mapFromPhone => 'Phone\'s position on maps';

  @override
  String get mapFromPhoneHint =>
      'The maps show you where the phone is, not at the position stored in the radio. The phone\'s position is read only while a map is on the screen; it is not saved, sent or written to the radio. Switch it off for a radio that stays in one place. Without the location permission or a position the maps use the radio\'s.';

  @override
  String get routeMapOwnPhone =>
      'The blue dot is where the phone is now, not where the message was received.';

  @override
  String get routeMapOwnNow =>
      'The blue dot is where you are now. This message is older and may have been received or sent elsewhere, so the line to you is dashed.';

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
    return 'Messages from $name will be hidden on every device of this server. Contacts > menu > Blocked lists them, with an unblock.';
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
  String get copiesMissed =>
      'The route is not known: the phone has no report of this packet, for example because it was not connected to the radio then.';

  @override
  String get copiesTooLong =>
      'The routes are not known: the radio does not report packets this long.';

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
      'Region of this channel\'s sends (tap to see or change it)';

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

  @override
  String get tabRadio => 'Radio';

  @override
  String get radioTitle => 'My radio';

  @override
  String get radioViewerHint =>
      'The radio and repeaters are for the server\'s owner. As a viewer you can read chats and contacts.';

  @override
  String get radioConnected => 'connected';

  @override
  String get radioNotConnectedShort => 'not connected';

  @override
  String get radioLoadFailed => 'Could not read the radio';

  @override
  String get radioWebUiHint =>
      'Console, logs, Path Analyzer, backups and everything not in the app yet';

  @override
  String get radioNotConnected =>
      'The server is not connected to its radio now. Shown is what it stored last; changes are not possible.';

  @override
  String get radioUnknown => 'The server does not know its radio yet.';

  @override
  String get radioIdentity => 'Identity';

  @override
  String get radioName => 'Name';

  @override
  String get radioNameHint =>
      'Others see the new name after this radio\'s next advert. Up to 31 bytes.';

  @override
  String get radioNameTooLong => 'Too long';

  @override
  String get radioModel => 'Hardware';

  @override
  String get radioPositionSection => 'Position';

  @override
  String get radioPosition => 'Position';

  @override
  String get radioPositionShared =>
      'This radio\'s adverts carry its position: everyone who hears them will see the new one.';

  @override
  String get radioAdvertLocation => 'Position in adverts';

  @override
  String get radioAdvertLocationHint =>
      'Whether this radio\'s adverts tell others where it is.';

  @override
  String get advertLocNone => 'Not shared';

  @override
  String get advertLocShare => 'Shared';

  @override
  String get advertLocPrefs => 'Shared (stored position)';

  @override
  String get radioAdverts => 'Advert';

  @override
  String get advertZeroHop => 'Zero hop';

  @override
  String get advertFlood => 'Flood';

  @override
  String get advertFloodConfirm =>
      'A flood advert is repeated by every repeater and reaches the whole mesh. Send it?';

  @override
  String get advertSentOwn => 'Advert sent';

  @override
  String get radioParams => 'Radio parameters';

  @override
  String get radioTxPower => 'TX power';

  @override
  String get radioParamsChange => 'Change radio parameters';

  @override
  String get radioNetwork => 'Network';

  @override
  String get radioHashSize => 'Default path hash size';

  @override
  String get radioHashSizeHint =>
      'Bytes per hop in the paths of this radio\'s sends. 1 byte: shortest paths, most prefix collisions; 3 bytes: longest, fewest.';

  @override
  String get radioDefaultScope => 'Default region scope';

  @override
  String get radioDefaultScopeHint =>
      'Used for what is sent without a region of its own (channels without one). Regions are managed in the web UI.';

  @override
  String get radioNoScope => 'None (unscoped)';

  @override
  String radioScopeWarning(String warning) {
    return 'Stored on the server, but the radio did not take it: $warning';
  }

  @override
  String get radioWriting => 'Writing to the radio…';

  @override
  String get radioApplied => 'Done: the radio took it';

  @override
  String radioNotApplied(String fields) {
    return 'The radio did not take:\n$fields';
  }

  @override
  String get cfgRejected => 'refused by the radio';

  @override
  String get cfgTimeout => 'no answer from the radio (it may have taken it)';

  @override
  String get cfgNotStored => 'the radio said OK but kept another value';

  @override
  String get telemetryPolicy => 'Telemetry: who may ask';

  @override
  String get telemetryPolicyHint =>
      '\"Contacts with permission\" means the contacts where you switched the permission on (contact details).';

  @override
  String get telemetryBase => 'Base (battery)';

  @override
  String get telemetryLocation => 'Location';

  @override
  String get telemetryEnvironment => 'Environment (sensors)';

  @override
  String get telemetryNobody => 'Nobody';

  @override
  String get telemetryContacts => 'Contacts with permission';

  @override
  String get telemetryEveryone => 'Everyone';

  @override
  String get ownTelemetry => 'Own telemetry';

  @override
  String get telemetryRead => 'Read';

  @override
  String get telemetryMayBeDenied =>
      'A contact that does not let you read its telemetry does not answer either.';

  @override
  String get telemetryRequest => 'Request telemetry';

  @override
  String get telemetryNone => 'No values reported.';

  @override
  String telemetryChannel(int n) {
    return 'Channel $n';
  }

  @override
  String telemetryChannelSelf(int n) {
    return 'Channel $n · the node itself';
  }

  @override
  String get telemetryMcuTemp => 'MCU temperature';

  @override
  String get contactTelemetry => 'Telemetry';

  @override
  String get telemetryPermissionsHint =>
      'Counts only where the radio\'s telemetry setting is \"Contacts with permission\" (My radio).';

  @override
  String get radioStatus => 'Status';

  @override
  String get statsReadAt => 'Read';

  @override
  String get statsBattery => 'Battery';

  @override
  String get statsStorage => 'Storage used';

  @override
  String get statsUptime => 'Uptime';

  @override
  String get statsContacts => 'Contacts on the radio';

  @override
  String get statsChannels => 'Channels';

  @override
  String get statsRssi => 'Last RSSI';

  @override
  String get statsSnr => 'Last SNR';

  @override
  String get statsNoise => 'Noise floor';

  @override
  String get statsAirtime => 'Airtime';

  @override
  String get statsTxAir => 'TX airtime';

  @override
  String get statsRxAir => 'RX airtime';

  @override
  String get statsUtilisation => 'Channel use';

  @override
  String get statsSent => 'Packets sent';

  @override
  String get statsReceived => 'Packets received';

  @override
  String get statsDuplicates => 'Duplicates';

  @override
  String get statsRxErrors => 'Receive errors';

  @override
  String get statsPosts => 'Posts / pushes';

  @override
  String get statsQueue => 'Queue';

  @override
  String get statsErrors => 'Error flags';

  @override
  String get statusSystem => 'System';

  @override
  String get statusRadio => 'Radio';

  @override
  String get statusPackets => 'Packets';

  @override
  String get clockTitle => 'Clock';

  @override
  String get clockRadio => 'Radio\'s clock';

  @override
  String get clockServer => 'Server\'s clock';

  @override
  String get clockOffset => 'Difference';

  @override
  String get clockNotRead => 'not read yet';

  @override
  String get clockReadAt => 'Read at';

  @override
  String get clockInSync => 'in sync';

  @override
  String clockAheadBy(String d) {
    return 'radio ahead by $d';
  }

  @override
  String clockBehindBy(String d) {
    return 'radio behind by $d';
  }

  @override
  String get clockRead => 'Read clock';

  @override
  String get clockSync => 'Sync clock';

  @override
  String get clockSyncConfirm =>
      'Set the radio\'s clock from the server\'s. The server only moves it forward: a radio that is ahead keeps its time until it reboots.';

  @override
  String get clockOutcomeSet => 'Clock set from the server';

  @override
  String get clockOutcomeInSync => 'The clock was already in sync';

  @override
  String get clockOutcomeAhead =>
      'The radio is ahead of the server: nothing was changed (the firmware cannot go back). A reboot resets it.';

  @override
  String get rebootTitle => 'Reboot';

  @override
  String get rebootHint =>
      'Restarts the radio. It is off the mesh for a few seconds.';

  @override
  String get rebootConfirm =>
      'Reboot the radio?\n\nIt drops off the mesh for a few seconds while it restarts. Messages sent to you meanwhile may be lost. The server reconnects on its own.';

  @override
  String get rebootSent => 'Reboot sent: the radio is restarting';

  @override
  String get paramsWarning =>
      'Every node you talk to must use exactly the same frequency, bandwidth, SF and CR. With other values this radio drops off your mesh: no messages in or out until they are set back here.';

  @override
  String get paramsTxWarning =>
      'Less power: fewer nodes hear this radio. More power: within the legal limit of your region only.';

  @override
  String get paramsNoReboot =>
      'The radio takes the change at once (no reboot).';

  @override
  String get paramsConfirmTitle => 'Change the radio?';

  @override
  String get paramsApply => 'Apply to the radio';

  @override
  String paramsCurrent(String params) {
    return 'Now: $params';
  }

  @override
  String get paramsPreset => 'Regional preset';

  @override
  String get paramsFreq => 'Frequency';

  @override
  String get paramsBw => 'Bandwidth';

  @override
  String get paramsSf => 'Spreading factor';

  @override
  String get paramsCr => 'Coding rate';

  @override
  String paramsFreqInvalid(int min, int max) {
    return '$min to $max MHz';
  }

  @override
  String paramsTxInvalid(int min, int max) {
    return '$min to $max dBm';
  }

  @override
  String paramsTxRange(int min, int max) {
    return '$min to $max dBm on this radio';
  }

  @override
  String get paramsRepeatHint =>
      'With client repeat on, the firmware takes only its repeat frequencies. Switch repeat off in the web UI first.';

  @override
  String get positionPickHint =>
      'Tap the map, use the phone\'s position, or type the numbers.';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get myPosition => 'My position';

  @override
  String opWaiting(int s) {
    return 'Waiting for the mesh… $s s';
  }

  @override
  String get opTryAgain => 'Try again';

  @override
  String opFailedTimes(int n) {
    return '($n tries without an answer)';
  }

  @override
  String opReceivedAt(String time) {
    return 'Answer of $time';
  }

  @override
  String opShowingOlder(String time) {
    return 'Last answer, of $time:';
  }

  @override
  String get opCancelled => 'Cancelled';

  @override
  String get opNoReply => 'No reply. Replies often get lost on air: try again.';

  @override
  String get opLost => 'The server lost the request (restarted?). Try again.';

  @override
  String get opTraceTooLong =>
      'Too many hops for one trace over this radio. Use fewer or shorter ones.';

  @override
  String get opTooMany => 'Another request is running. Try again in a moment.';

  @override
  String get errLoginRequired => 'Log in to this repeater first.';

  @override
  String get errAdminRequired => 'Needs an admin login.';

  @override
  String get errPasswordRequired => 'No password is saved for it: type one.';

  @override
  String get errPasswordUnreadable =>
      'The saved password cannot be read on this server: type it.';

  @override
  String get errNotFoundOnRadio => 'Not found on the radio.';

  @override
  String get ownerOnly => 'For the server\'s owner only.';

  @override
  String get diagnostics => 'Diagnostics';

  @override
  String get traceTitle => 'Trace path';

  @override
  String traceTitleTo(String name) {
    return 'Trace to $name';
  }

  @override
  String get traceSubtitle => 'SNR at every hop of a path';

  @override
  String get traceHint =>
      'The repeaters the trace goes through, as hop hashes (the start of their keys). Each one notes how well it heard the packet.';

  @override
  String get traceHops => 'Hops';

  @override
  String get traceErrHex => 'Hex only, separated by commas';

  @override
  String get traceErrSize => 'All hops of one size: 1, 2, 4 or 8 bytes';

  @override
  String get traceErrLong => 'At most 64 hops';

  @override
  String get traceCut3Byte =>
      '3-byte hashes are cut to 2 bytes: a trace takes 1, 2, 4 or 8.';

  @override
  String get traceReturnPath => 'Come back the same way';

  @override
  String get traceReturnPathHint =>
      'Adds the way back, so the answer reaches this radio';

  @override
  String get traceStart => 'Send trace';

  @override
  String get traceEmpty => 'The answer has no hops.';

  @override
  String get traceSnrExplained => 'SNR at which each node heard the packet:';

  @override
  String get traceBackHere => 'Back at this radio';

  @override
  String get traceUnknownNode => 'Unknown node';

  @override
  String traceNodeOrMore(String name, int n) {
    return '$name or $n more';
  }

  @override
  String pingTitle(String name) {
    return 'Ping $name';
  }

  @override
  String get pingHint =>
      'A one-hop trace: works for direct neighbours that forward (repeaters, rooms; companions only with client repeat on).';

  @override
  String get pingStart => 'Ping';

  @override
  String get pingSnrThere => 'SNR there';

  @override
  String get pingSnrBack => 'SNR back';

  @override
  String get pingRtt => 'Round trip';

  @override
  String get pingHash => 'Hash';

  @override
  String get repeatersTitle => 'Repeaters';

  @override
  String get repeatersSubtitle => 'Login, status, telemetry';

  @override
  String get repeatersNone =>
      'No repeater on the radio and none in the server\'s list.';

  @override
  String get repeatersListed => 'My repeaters (server\'s list)';

  @override
  String get repeatersOnRadio => 'Other repeaters on the radio';

  @override
  String repeaterLoggedIn(String role) {
    return 'Logged in as $role';
  }

  @override
  String get repeaterPasswordSaved => 'password saved';

  @override
  String get repeaterManage => 'Repeater';

  @override
  String get repeaterMoreInWeb => 'More in the web UI';

  @override
  String get repeaterMoreInWebHint =>
      'The path analyzer and the rest: this repeater\'s page in the server\'s web UI.';

  @override
  String get repeaterSession => 'Session';

  @override
  String repeaterLastLogin(String time) {
    return 'Last login: $time';
  }

  @override
  String get repeaterStaleHint =>
      'The radio reconnected since the login. The repeater usually still knows us; log in again when it does not answer.';

  @override
  String get repeaterNotSaved =>
      'The password was not saved (another login was unanswered just before): log in again later to save it.';

  @override
  String get repeaterLoginTimeout =>
      'No answer: a wrong password and a lost reply look the same. Try again.';

  @override
  String get repeaterLoginAgain => 'Log in again';

  @override
  String get repeaterLogoutBody =>
      'The radio forgets the session; the repeater keeps us in its list.';

  @override
  String get repeaterNotOnRadio =>
      'This repeater is not on the radio: put it on the radio (contact details) to log in.';

  @override
  String get repeaterStatus => 'Status';

  @override
  String get repeaterRequestStatus => 'Request status';

  @override
  String get repeaterLoginFirst => 'Log in first.';

  @override
  String get repeaterTelemetry => 'Telemetry';

  @override
  String get repeaterClock => 'Clock';

  @override
  String get repeaterClockNode => 'Repeater\'s clock';

  @override
  String get repeaterClockOk => 'Its clock is about right.';

  @override
  String repeaterClockBehind(String d) {
    return 'Its clock is $d behind: sync it in the web UI.';
  }

  @override
  String repeaterClockAhead(String d) {
    return 'Its clock is $d ahead.';
  }

  @override
  String get repeaterPassword => 'Password';

  @override
  String get repeaterPasswordHint =>
      'Admin or guest password, at most 15 characters. Empty: the role the repeater keeps for this radio, else a guest login when the guest password is the default blank one. Sent to the server only, never stored on this phone.';

  @override
  String get permissionRemoteCli => 'Remote commands (CLI)';

  @override
  String get permissionRemoteCliHint =>
      'May run command-line commands on this radio (firmware 1.18+).';

  @override
  String permissionRemoteCliConfirm(String name) {
    return '$name will be able to run commands on the server\'s radio over the mesh, also ones that change its settings. Allow?';
  }

  @override
  String get contactPermissions => 'Permissions on this radio';

  @override
  String get allow => 'Allow';

  @override
  String get repeaterSessionUnknown =>
      'Not in the server\'s list: the session is not known here. Log in, or just request (it answers if you are logged in).';

  @override
  String get repeaterPasswordTooLong =>
      'At most 15 bytes (letters with accents count twice)';

  @override
  String get repeaterPasswordBlanks => 'No spaces at the start or the end';

  @override
  String traceEndsBefore(String name) {
    return '$name does not forward traces (a companion): the trace ends at the last repeater before it.';
  }

  @override
  String get positionInvalid => 'Enter a valid latitude and longitude';

  @override
  String get hopAddSearch => 'Add a repeater';

  @override
  String get hopAddMap => 'Pick on the map';

  @override
  String get hopSearch => 'Name or key';

  @override
  String get hopSearchHint =>
      'A piece of the name or of the key (hex). Repeaters on the radio and in the server\'s cache.';

  @override
  String get hopNoMatch => 'No known repeater matches';

  @override
  String get hopPickOnMap => 'Pick a repeater';

  @override
  String get hopPickOnMapHint =>
      'Tap a repeater to add it as the next hop. Only repeaters with a position are shown.';

  @override
  String get renameServer => 'Rename server';

  @override
  String get serverNameLabel => 'Name';

  @override
  String get serverNameHelper =>
      'Shown on this phone only. Leave it empty for the name from the address.';

  @override
  String get jumpToLatest => 'Newest messages';

  @override
  String get draftLabel => 'Draft';

  @override
  String get shareTitle => 'Share in the message';

  @override
  String get shareMyContact => 'My contact';

  @override
  String get shareContact => 'A contact';

  @override
  String get shareChannel => 'A channel';

  @override
  String get shareMyPosition => 'My radio\'s position';

  @override
  String get shareNoPosition => 'The radio has no position set';

  @override
  String get sharePositionFromMap => 'A position from the map';

  @override
  String get shareInsert => 'Insert';

  @override
  String get shareUnshareable =>
      'This contact cannot be shared (no name or a damaged key).';

  @override
  String get shareSearchHint => 'Name or key';

  @override
  String get shareMe => 'me';

  @override
  String get shareNothingFound => 'Nothing found';

  @override
  String shareTruncated(int shown, int total) {
    return 'Showing $shown of $total: type to narrow down';
  }

  @override
  String get shareChannelNoKey =>
      'The server does not know this channel\'s key, so it cannot be shared.';

  @override
  String shareTooLong(int bytes, int max) {
    return 'It takes $bytes bytes and a message can have $max: it cannot be shortened without breaking it.';
  }

  @override
  String shareOverBudget(int bytes, int max) {
    return 'The message is now $bytes of $max bytes: shorten the rest of the text.';
  }

  @override
  String get sharePreview => 'Shown to others as:';

  @override
  String get dmStopRetry => 'Stop retrying';

  @override
  String get dmStopRetryHint =>
      'The server stops sending it again; it shows as not delivered.';

  @override
  String get dmRetryStopped => 'Retrying stopped.';

  @override
  String get dmRetryNotRunning =>
      'Nothing to stop: the retries are over (it is only waiting for a late confirmation).';

  @override
  String get dmMutualHint =>
      'Direct messages reach the other side only when both of you have each other as contacts. Nothing has come back from this contact yet.';

  @override
  String get hideHint => 'Hide';

  @override
  String get blockedTitle => 'Blocked';

  @override
  String get blockedHint =>
      'Messages of blocked senders are hidden on every device of this server.';

  @override
  String get blockedNone => 'Nobody is blocked.';

  @override
  String get blockedContacts => 'Contacts';

  @override
  String get blockedNames => 'Sender names';

  @override
  String blockedSince(String time) {
    return 'since $time';
  }

  @override
  String get unblock => 'Unblock';

  @override
  String unblockTitle(String name) {
    return 'Unblock $name?';
  }

  @override
  String unblockBody(String name) {
    return 'Messages from $name will show again, also the ones stored while blocked.';
  }

  @override
  String unblocked(String name) {
    return '$name unblocked.';
  }

  @override
  String get channelInfo => 'Channel';

  @override
  String get channelAddTitle => 'Add a channel';

  @override
  String get channelSlotsLoading => 'Reading the radio\'s channel slots…';

  @override
  String get channelSlotsUnknown =>
      'Free channel slots on the radio: not known.';

  @override
  String channelSlotsFree(Object free, Object max) {
    return 'Free channel slots on the radio: $free of $max.';
  }

  @override
  String channelSlotsFull(Object max) {
    return 'All $max channel slots of the radio are taken. Delete a channel first.';
  }

  @override
  String get channelJoinHashtag => 'Hashtag channel';

  @override
  String get channelJoinHashtagHint =>
      'A public #name channel: its key comes from the name';

  @override
  String get channelScanQr => 'Scan a QR code';

  @override
  String get channelPasteLink => 'Join by link';

  @override
  String get channelJoinByKey => 'Join by name and key';

  @override
  String get channelJoinByKeyHint =>
      'A private channel someone gave you the key of';

  @override
  String get channelCreatePrivate => 'New private channel';

  @override
  String get channelCreatePrivateHint =>
      'A new random key; share it with the people who should read it';

  @override
  String get channelCreate => 'Create';

  @override
  String get channelName => 'Channel name';

  @override
  String get channelNameEmpty => 'Enter a name.';

  @override
  String get channelNameTooLong =>
      'At most 31 bytes (fewer with Polish letters or emoji).';

  @override
  String get channelNameChars => 'Only letters, digits, _ and - (no spaces).';

  @override
  String get channelNameControl =>
      'The name has characters that cannot be used.';

  @override
  String get channelNameCharsHint => 'Letters, digits, _ and -';

  @override
  String get channelHashtagCaseHint =>
      'Case matters: #Krakow and #krakow are different channels.';

  @override
  String get channelKeyLabel => 'Channel key';

  @override
  String get channelKeyOptionalHashtag =>
      '32 hex characters; leave it empty for a #name channel';

  @override
  String get channelKeyRequired => 'A channel without # needs its key.';

  @override
  String get channelKeyFormat => 'The key is 32 hex characters (0-9, a-f).';

  @override
  String get channelKeyZero => 'An all-zero key is not allowed.';

  @override
  String get channelLinkHint => 'meshcore://channel/add?… or #name';

  @override
  String get channelNotALink => 'This is not a channel link.';

  @override
  String get channelScanHint => 'Point the camera at a channel\'s QR code';

  @override
  String get channelJoinTitle => 'Join a channel';

  @override
  String get channelJoin => 'Join';

  @override
  String channelUseRegion(Object region) {
    return 'Send in region $region';
  }

  @override
  String get channelRegionShared =>
      'The person who shared it scoped the channel to this region.';

  @override
  String channelAddRegion(Object region) {
    return 'Add region $region and send in it';
  }

  @override
  String channelRegionUnknown(Object region) {
    return 'This server does not know region $region yet. Without it your messages in this channel go out without a region.';
  }

  @override
  String channelRegionsUnreadable(Object region) {
    return 'The regions could not be read: the channel is joined without region $region.';
  }

  @override
  String channelNameTaken(Object name) {
    return 'The radio has another channel called $name (another key). Delete or rename it first.';
  }

  @override
  String channelAlreadyJoined(Object name) {
    return '$name is already on the radio.';
  }

  @override
  String channelJoined(Object name) {
    return 'Joined $name.';
  }

  @override
  String channelCreated(Object name) {
    return 'Channel $name created.';
  }

  @override
  String get channelPublic => 'Public channel (cannot be deleted)';

  @override
  String get channelSlot => 'Slot on the radio';

  @override
  String get channelRegion => 'Region';

  @override
  String get channelRegionNone => 'None (the radio\'s default)';

  @override
  String channelRegionFor(Object name) {
    return 'Region of $name';
  }

  @override
  String get channelRegionHint =>
      'Only repeaters that allow the chosen region will pass on this channel\'s messages.';

  @override
  String get channelRegionCleared => 'The channel has no region now.';

  @override
  String channelRegionSetTo(Object region) {
    return 'Region set to $region.';
  }

  @override
  String get channelShare => 'Share (QR code and link)';

  @override
  String get channelShareHint => 'Others scan it to join';

  @override
  String get channelShareWarning =>
      'Anyone with this code or link can read and write in the channel.';

  @override
  String get channelCopyKey => 'Copy the key';

  @override
  String get channelDelete => 'Delete the channel';

  @override
  String channelDeleteTitle(Object name) {
    return 'Delete $name?';
  }

  @override
  String get channelDeleteBody =>
      'The channel is removed from the radio and the server deletes its messages. This cannot be undone; you can join it again later if you have its key.';

  @override
  String channelDeleted(Object name) {
    return '$name deleted.';
  }

  @override
  String get channelViewerHint =>
      'Only the server\'s owner can change, share or delete channels.';

  @override
  String get channelOpen => 'Open';

  @override
  String get channelAdd => 'Add channel';

  @override
  String get shareChannelJoined => 'Already on the radio';

  @override
  String get shareChannelConflict => 'Name taken by another key';

  @override
  String get errNoFreeSlot =>
      'The radio has no free channel slot. Delete a channel first.';

  @override
  String get errChannelExists => 'This channel is already on the radio.';

  @override
  String get errChannelChanged =>
      'The radio has another channel in that slot now. Pull to refresh and try again.';

  @override
  String get errChannelProtected => 'The Public channel cannot be deleted.';

  @override
  String get errRadioStarting =>
      'The radio is starting (reading its channels). Try again in a moment.';

  @override
  String errInvalidRequest(Object reason) {
    return 'The server refused it: $reason';
  }

  @override
  String get regionAdd => 'Add a region';

  @override
  String get regionName => 'Region name';

  @override
  String get regionNameHint =>
      'At most 30 bytes: letters, digits, -, \$, # and _ (e.g. pl, pl-ma).';

  @override
  String get regionIsDefault => 'The radio\'s default';

  @override
  String get regionListEmpty => 'This server has no regions yet.';

  @override
  String get searchChats => 'Search chats';

  @override
  String get chatSort => 'Sort';

  @override
  String get chatSortRecent => 'Recent first';

  @override
  String get chatSortName => 'A-Z';

  @override
  String get noChatMatches => 'No chat matches.';

  @override
  String channelDeletedOneSlot(Object name) {
    return '$name is in two slots of the radio: one was emptied, the channel stays.';
  }

  @override
  String channelNameExists(Object name) {
    return 'The radio already has a channel called $name. Pick another name.';
  }

  @override
  String get clear => 'Clear';

  @override
  String get close => 'Close';

  @override
  String get notifyChannelTitle => 'Notifications';

  @override
  String get notifyModeAll => 'Every message';

  @override
  String get notifyModeAllHint => 'Each new message alerts.';

  @override
  String get notifyModeAnyProfile => 'Any of the profiles';

  @override
  String get notifyModeAnyProfileHint =>
      'Alerts when a message passes at least one profile, also one added later.';

  @override
  String get notifyModeAnyProfileNone =>
      'There are no profiles, so every message alerts.';

  @override
  String get notifyModeMuted => 'Muted';

  @override
  String get notifyModeMutedHint =>
      'No alerts; unread messages are still counted.';

  @override
  String notifyModeProfile(Object name) {
    return 'Profile: $name';
  }

  @override
  String get notifySaved => 'Saved.';

  @override
  String get notifyProfilesTitle => 'Notification profiles';

  @override
  String get notifyProfilesManage => 'Manage profiles';

  @override
  String get notifyProfilesIntro =>
      'A profile lets a busy channel alert only for some messages: ones that mention this radio, contain a word, or come from a sender. Profiles are kept on the server and shared by every device; pick one for a channel on its page. The server decides what alerts, so the phone, the web UI and the unread badges always agree.';

  @override
  String get notifyProfilesEmpty => 'No profiles yet.';

  @override
  String get notifyProfilesViewerHint =>
      'Only the server\'s owner can change profiles and channel notifications.';

  @override
  String get notifyProfileAdd => 'New profile';

  @override
  String get notifyProfileEdit => 'Edit profile';

  @override
  String get notifyProfileName => 'Name';

  @override
  String get notifyProfileNameHint => 'e.g. Mentions only';

  @override
  String get notifyProfileMatch => 'Alert when';

  @override
  String get notifyMatchAny => 'Any rule matches';

  @override
  String get notifyMatchAll => 'All rules match';

  @override
  String get notifyProfileRules => 'Rules';

  @override
  String get notifyRuleMention => 'Mention';

  @override
  String get notifyRuleText => 'Text';

  @override
  String get notifyRuleSender => 'Sender';

  @override
  String get notifyRuleMentionHint =>
      'The message contains this radio\'s name.';

  @override
  String get notifyRuleTextHint => 'Word or phrase in the message';

  @override
  String get notifyRuleSenderHint => 'Part of the sender\'s name';

  @override
  String get notifyRuleAdd => 'Add rule';

  @override
  String get notifyRuleRemove => 'Remove rule';

  @override
  String get notifyProfileHelp =>
      'Letter case and Polish accents do not matter (\"Krakow\" matches \"Kraków\").';

  @override
  String get notifyRuleMentionShort => 'mention';

  @override
  String notifyRuleTextShort(Object value) {
    return 'text \"$value\"';
  }

  @override
  String notifyRuleSenderShort(Object value) {
    return 'sender \"$value\"';
  }

  @override
  String get notifyJoinAny => ' or ';

  @override
  String get notifyJoinAll => ' and ';

  @override
  String notifyProfileUsedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count channels',
      one: '1 channel',
    );
    return 'Used by $_temp0';
  }

  @override
  String get notifyProfileNameMissing => 'Give the profile a name.';

  @override
  String notifyProfileNameTooLong(int max) {
    return 'The name may have at most $max characters.';
  }

  @override
  String get notifyProfileNoRules => 'Add at least one rule.';

  @override
  String get notifyRuleValueMissing =>
      'Fill in the text of every text and sender rule.';

  @override
  String notifyRuleValueTooLong(int max) {
    return 'A rule\'s text may have at most $max characters.';
  }

  @override
  String get notifyProfileExists => 'Another profile has this name.';

  @override
  String notifyProfilesTooMany(int max) {
    return 'The server keeps at most $max profiles.';
  }

  @override
  String notifyProfileDeleteTitle(Object name) {
    return 'Delete $name?';
  }

  @override
  String get notifyProfileDeleteBody =>
      'The profile is deleted on the server for every device.';

  @override
  String notifyProfileDeleteUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count channels use it and will',
      one: '1 channel uses it and will',
    );
    return '$_temp0 alert for every message again.';
  }

  @override
  String notifyProfileDeleted(Object name) {
    return '$name deleted.';
  }

  @override
  String get roomSettings => 'Room settings';

  @override
  String get roomMute => 'Mute';

  @override
  String get roomMuteHint =>
      'Posts do not alert (on every device of this server).';

  @override
  String get roomAutoLogin => 'Log in automatically';

  @override
  String get roomAutoLoginHint =>
      'The server logs in again after the radio reconnects, and from time to time.';

  @override
  String get roomAutoLoginNeedsPassword => 'Needs a saved password.';

  @override
  String get roomSavedPassword => 'Saved password';

  @override
  String get roomPasswordSaved => 'Saved on the server';

  @override
  String get roomPasswordNone => 'None';

  @override
  String get roomPasswordSet => 'Save';

  @override
  String get roomPasswordChange => 'Change';

  @override
  String get roomPasswordForget => 'Remove';

  @override
  String roomPasswordForgetTitle(Object name) {
    return 'Remove the saved password of $name?';
  }

  @override
  String get roomPasswordForgetBody => 'The server will no longer keep it.';

  @override
  String get roomPasswordForgetAuto => 'Automatic login stops working.';

  @override
  String get roomPasswordForgotten => 'Saved password removed.';

  @override
  String get roomPasswordStored => 'Password saved.';

  @override
  String get roomPasswordSaveHint =>
      'Kept by the server for logins; it is not checked now. The phone never stores it.';

  @override
  String get roomViewers => 'What viewers may do';

  @override
  String get roomViewersHidden => 'Nothing (hidden from them)';

  @override
  String get roomViewersRead => 'Read posts';

  @override
  String get roomViewersPost => 'Read and post';

  @override
  String get roomViewersPostHint =>
      'Only while the server lets viewers send at all.';

  @override
  String get searchMessages => 'Search messages';

  @override
  String searchMessagesFor(Object query) {
    return 'Search messages for \"$query\"';
  }

  @override
  String get searchInChat => 'Search in this chat';

  @override
  String get searchMessagesHint => 'Search messages';

  @override
  String searchInChatHint(Object name) {
    return 'Search in $name';
  }

  @override
  String get searchMessagesIntro =>
      'Type words to find messages in every chat you can read. Every word must be in the message; the last one may be the start of a word. Letter case and accents do not matter.';

  @override
  String get searchNoResults => 'Nothing found.';

  @override
  String get searchMore => 'More results';

  @override
  String get searchTruncated =>
      'Part of the messages was not searched (it took too long). More or longer words help.';

  @override
  String get searchBusy =>
      'The server is busy with other searches. Try again in a moment.';

  @override
  String get searchInvalid =>
      'The server cannot search for this. Try other words.';

  @override
  String get searchYou => 'You';

  @override
  String get searchUnknownChat => 'Unknown chat';

  @override
  String get searchNotLoaded => 'This message is too far back to open here.';

  @override
  String get devicesTitle => 'Paired devices';

  @override
  String get devicesIntro =>
      'Apps paired with this server. Revoking a device ends its access at once; it has to be paired again.';

  @override
  String get devicesEmpty => 'No paired devices.';

  @override
  String get deviceThis => 'this app';

  @override
  String get deviceRoleOwner => 'Owner';

  @override
  String get deviceRoleViewer => 'Viewer';

  @override
  String get deviceRoleOwnerHint => 'Full control: sends, settings, the radio.';

  @override
  String get deviceRoleViewerHint =>
      'Reads; sends only when the server lets viewers send.';

  @override
  String get devicePairedCode => 'paired with a code';

  @override
  String get devicePairedPassword => 'paired with the password';

  @override
  String get devicePairedDemo => 'joined the demo';

  @override
  String deviceLastSeen(Object when) {
    return 'Last seen: $when';
  }

  @override
  String devicePairedOn(Object date) {
    return 'Paired: $date';
  }

  @override
  String get deviceRevoke => 'Revoke';

  @override
  String deviceRevokeTitle(Object name) {
    return 'Revoke $name?';
  }

  @override
  String get deviceRevokeBody =>
      'The device loses access at once and has to be paired again.';

  @override
  String deviceRevoked(Object name) {
    return '$name revoked.';
  }

  @override
  String get devicePairNew => 'Pair a device';

  @override
  String get deviceNameHint => 'e.g. Anna\'s phone (optional)';

  @override
  String get deviceRole => 'Role';

  @override
  String get devicePairCreate => 'Create code';

  @override
  String get devicePairTitleOwner => 'Pairing code (owner)';

  @override
  String get devicePairTitleViewer => 'Pairing code (viewer)';

  @override
  String get devicePairCode => 'Code';

  @override
  String devicePairExpiresIn(Object time) {
    return 'Valid for $time';
  }

  @override
  String get devicePairHint =>
      'On the new device: add a server and scan this QR, or type the code. It works once.';

  @override
  String get devicePairExpired => 'The code expired. Create a new one.';

  @override
  String get devicePairCancel => 'Cancel the code';

  @override
  String get devicePaired => 'The device is paired.';

  @override
  String get notifyProfileUnknownRules =>
      'Has rules this app does not know: edit it in the web UI.';

  @override
  String get routeMapTitle => 'Route on the map';

  @override
  String get routeMapShow => 'Show on the map';

  @override
  String get routeMapOtherCopies => 'All paths';

  @override
  String routeMapPaths(Object count) {
    return 'Message paths ($count)';
  }

  @override
  String get routeMapAllRepeaters => 'All repeaters';

  @override
  String get routeMapNoRouted =>
      'No copy came through a repeater: there is no route to draw.';

  @override
  String get routeMapNothingPlaced =>
      'No hop of this copy has a known position.';

  @override
  String get routeMapOwnNoPosition =>
      'Your radio has no position: no line is drawn to or from it.';

  @override
  String get routeMapHint =>
      'From the sender to your radio. Dashed: hops in between have no known position.';

  @override
  String get routeMapHintOwn =>
      'From your radio and back to it. Dashed: hops in between have no known position.';

  @override
  String get routeMapSender => 'Sender';

  @override
  String routeMapCandidates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidates',
      one: '1 candidate',
    );
    return '$_temp0';
  }

  @override
  String get routeMapUnknownPosition => 'position unknown';

  @override
  String get routeMapUnknownNode => 'no known node';

  @override
  String routeMapUnplaced(Object names) {
    return '$names: no position';
  }

  @override
  String routeMapCandidateOf(Object n, Object token) {
    return 'Candidate for hop $n ($token)';
  }

  @override
  String routeMapUsePick(Object n) {
    return 'Use it for hop $n';
  }

  @override
  String get routeMapUndoPick => 'Undo this choice';

  @override
  String get routeMapResetPicks => 'Reset choices';

  @override
  String routeMapNotDrawn(Object count) {
    return 'Not drawn: $count (straight from the sender, or damaged)';
  }

  @override
  String get routeMapCopyRoute => 'Copy the route';

  @override
  String get routeMapLoading => 'Loading contacts…';

  @override
  String get traceMapTitle => 'Trace on the map';

  @override
  String get traceMapHint =>
      'Out from your radio and back. SNR: how each node heard the packet.';

  @override
  String get discoverTitle => 'Discover nearby nodes';

  @override
  String get discoverSubtitle => 'Nodes that hear your radio directly';

  @override
  String get discoverHint =>
      'Your radio asks on air; repeaters and sensors in direct range answer within 30 seconds. Companions, rooms and nodes further away do not answer.';

  @override
  String get discoverStart => 'Discover';

  @override
  String get discoverTypeAll => 'All';

  @override
  String get discoverNone => 'No node answered.';

  @override
  String discoverFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nodes answered',
      one: '1 node answered',
    );
    return '$_temp0';
  }

  @override
  String discoverSnr(Object there, Object back) {
    return 'heard us: $there · we heard: $back';
  }

  @override
  String discoverRssi(Object rssi) {
    return 'RSSI $rssi dBm';
  }

  @override
  String get discoverNotContact => 'Not in contacts';

  @override
  String get discoverKeyPrefix => 'Only the start of its key was sent';

  @override
  String get discoverMapNone => 'None of them has a known position.';

  @override
  String discoverOnMap(Object shown, Object total) {
    return '$shown of $total on the map';
  }

  @override
  String get webUiSigningIn => 'Signing in…';

  @override
  String webUiSignOnFailed(Object reason) {
    return 'Automatic sign-in failed ($reason); the web UI\'s own login is shown.';
  }

  @override
  String get webToolsTitle => 'Web UI tools';

  @override
  String get webPathAnalyzer => 'Path Analyzer';

  @override
  String get webPathAnalyzerHint =>
      'Routes, repeaters and statistics of the messages heard';

  @override
  String get webArchive => 'Archive';

  @override
  String get webArchiveHint => 'Messages of one day';

  @override
  String get webChannelArchiveHint =>
      'This channel\'s messages of one day (web UI)';

  @override
  String get webContactCleanup => 'Contact cleanup';

  @override
  String get webContactCleanupHint =>
      'Remove old or unused contacts by filters';

  @override
  String get webAnalyzerTemplates => 'Analyzer links';

  @override
  String get webAnalyzerTemplatesHint =>
      'External packet analyzers opened from messages';

  @override
  String get webServerSection => 'Server';

  @override
  String get webObserver => 'Observer and MQTT';

  @override
  String get webObserverHint => 'Sharing heard packets with mesh maps';

  @override
  String get webDiagnostics => 'Diagnostics';

  @override
  String get webDiagnosticsHint => 'Capture a diagnostic report';

  @override
  String get webSystemLog => 'System log';

  @override
  String get webSystemLogHint => 'The server\'s own log';

  @override
  String get webConsole => 'Console';

  @override
  String get webConsoleHint => 'The radio\'s command line';

  @override
  String get webBackups => 'Backups';

  @override
  String get webBackupsHint => 'Database backups: create, download, restore';

  @override
  String get webUpdater => 'Updates';

  @override
  String get webUpdaterHint => 'Server version and update check';

  @override
  String get webFullHint => 'Everything, with the web UI\'s own menu';

  @override
  String get webRoutesFrom => 'Its messages\' routes (Path Analyzer)';

  @override
  String get searchChatsAndMessages => 'Search chats and messages';

  @override
  String get searchSectionChats => 'Chats';

  @override
  String get searchSectionMessages => 'Messages in every chat';

  @override
  String get searchInChatIntro =>
      'Type words to find messages in this chat. Every word must be in the message; the last one may be the start of a word. Letter case and accents do not matter.';

  @override
  String get chatFilterUnread => 'Unread';

  @override
  String get chatFilterKind => 'Kind';

  @override
  String get chatFilterDirect => 'Direct';

  @override
  String get chatFilterChannels => 'Channels';

  @override
  String get chatFilterRooms => 'Rooms';

  @override
  String get channelFavourite => 'Favourite';

  @override
  String get channelFavouriteHint =>
      'Marked with a star in the chats list; the filter can show favourites only.';

  @override
  String get chatSortNewest => 'Newest';

  @override
  String get saved => 'Saved.';

  @override
  String get copy => 'Copy';

  @override
  String get fieldRequired => 'Required.';

  @override
  String get fieldInvalid => 'Not a valid value.';

  @override
  String get fieldOutOfRange => 'Out of range.';

  @override
  String get fieldNameTaken => 'This name is taken.';

  @override
  String get analyzersTitle => 'Analyzers';

  @override
  String get analyzersSubtitle =>
      'Packet analyzer links under channel messages';

  @override
  String analyzersIntro(String placeholder) {
    return 'Packet analyzer services offered under a channel message. The URL must contain $placeholder: it is replaced with the message\'s packet hash.';
  }

  @override
  String get analyzersEmpty => 'No analyzers yet.';

  @override
  String get analyzersTip =>
      'Star one analyzer to open it without being asked; with no star the app asks every time. Switched-off analyzers stay in the list but are not offered.';

  @override
  String get analyzersViewerHint =>
      'Only the server\'s owner can change the analyzers.';

  @override
  String get analyzerAdd => 'Add analyzer';

  @override
  String get analyzerEdit => 'Edit analyzer';

  @override
  String get analyzerSetDefault => 'Mark as default';

  @override
  String get analyzerClearDefault => 'Clear default';

  @override
  String get analyzerOff => 'Switched off';

  @override
  String get analyzerName => 'Name';

  @override
  String get analyzerNameHint => 'e.g. MarWoj Analyzer';

  @override
  String get analyzerUrl => 'URL template';

  @override
  String analyzerUrlHint(String placeholder) {
    return 'Must contain $placeholder.';
  }

  @override
  String get analyzerUrlScheme =>
      'The URL must start with http:// or https://.';

  @override
  String analyzerUrlPlaceholder(String placeholder) {
    return 'The URL must contain $placeholder.';
  }

  @override
  String get analyzerEnabled => 'Enabled';

  @override
  String get analyzerEnabledHint => 'Offered under channel messages.';

  @override
  String analyzerDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get analyzerDeleteBody =>
      'The analyzer is removed for every device of this server.';

  @override
  String analyzerDeleted(String name) {
    return 'Deleted \"$name\".';
  }

  @override
  String get observerTitle => 'Observer (MQTT)';

  @override
  String get observerSubtitle =>
      'Publish the packets the radio hears to MQTT brokers';

  @override
  String get observerIntro =>
      'The server publishes every mesh packet its radio hears to MQTT brokers (meshcore-packet-capture format, topics meshcore/IATA/KEY/packets), for letsmesh-style packet analyzers.';

  @override
  String get observerEnable => 'Observer';

  @override
  String get observerOff => 'Off';

  @override
  String get observerRunning => 'Running';

  @override
  String get observerWaiting => 'Waiting';

  @override
  String observerCounters(int seen, int published) {
    return 'Packets captured: $seen, published: $published';
  }

  @override
  String get observerIata => 'Location code (IATA)';

  @override
  String get observerIataHint => 'e.g. KRK';

  @override
  String get observerIataHelp =>
      'Three letters, used in the MQTT topics. Empty: the flat meshcore/packets topics.';

  @override
  String get observerIataNone => 'None (flat topics)';

  @override
  String get observerIataInvalid => 'Empty or exactly 3 letters.';

  @override
  String get observerAdvert => 'Flood advert interval';

  @override
  String get observerAdvertHelp =>
      'Hours between scheduled flood adverts, 0 to 8760. 0: none.';

  @override
  String get observerAdvertOff => 'Off';

  @override
  String observerAdvertEvery(int hours) {
    return 'Every $hours h';
  }

  @override
  String get observerAdvertInvalid => 'A whole number from 0 to 8760.';

  @override
  String get observerBrokers => 'MQTT brokers';

  @override
  String get observerBrokersEmpty => 'No brokers yet.';

  @override
  String get observerBrokerAdd => 'Add broker';

  @override
  String get observerBrokerEdit => 'Edit broker';

  @override
  String get observerBrokerConnected => 'Connected';

  @override
  String get observerBrokerError => 'Not connected';

  @override
  String get observerBrokerOffline => 'Connecting…';

  @override
  String get observerBrokerIdle => 'Observer off';

  @override
  String get observerBrokerOff => 'Switched off';

  @override
  String get observerTokenTag => 'token';

  @override
  String get observerBrokerType => 'Broker type';

  @override
  String get observerBrokerCustom => 'Custom (host, port, login)';

  @override
  String get observerPresetToken =>
      'No login or password: the broker accepts a token the radio signs with its own key. Host, port and TLS are set by the server.';

  @override
  String get observerPresetIataRequired =>
      'This broker needs a location code (IATA). Set it on the observer page, otherwise the broker stays inactive.';

  @override
  String observerPresetApproval(String contact) {
    return 'This broker may need your node approved: send the node\'s public key below to $contact.';
  }

  @override
  String get observerPresetKeyUnknown => '(connect the radio to see its key)';

  @override
  String get observerPresetUnknown =>
      'This server does not know the broker type.';

  @override
  String get observerBrokerName => 'Name';

  @override
  String get observerBrokerNameHint => 'e.g. My MQTT server';

  @override
  String get observerHost => 'Host';

  @override
  String get observerPort => 'Port';

  @override
  String get observerPortInvalid => '1 to 65535.';

  @override
  String get observerPortsHint => 'Typical ports: 1883 (plain), 8883 (TLS).';

  @override
  String get observerUsername => 'Username';

  @override
  String get observerPassword => 'Password';

  @override
  String get observerPasswordKeep =>
      'A password is stored. Leave this empty to keep it.';

  @override
  String get observerPasswordClear => 'Remove the stored password';

  @override
  String get observerUseTls => 'Use TLS';

  @override
  String get observerVerifyTls => 'Verify the TLS certificate';

  @override
  String get observerBrokerEnabled => 'Enabled';

  @override
  String observerBrokerDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get observerBrokerDeleteBody =>
      'The server stops publishing to this broker.';

  @override
  String observerBrokerDeleted(String name) {
    return 'Deleted \"$name\".';
  }

  @override
  String get chatsMarkAllRead => 'Mark all as read';

  @override
  String get chatsMarkAllReadTitle => 'Mark all as read?';

  @override
  String chatsMarkAllReadBody(int count) {
    return 'Clears the unread count of the chats the list shows now (the filter applies). Chats with unread messages: $count.';
  }

  @override
  String get chatMarkRead => 'Mark as read';

  @override
  String get chatsNothingUnread => 'Nothing unread in the list.';

  @override
  String chatsMarkedRead(int count) {
    return 'Marked as read: $count';
  }

  @override
  String chatsMarkReadFailed(int failed, int total, String error) {
    return '$failed of $total chats could not be marked read: $error';
  }

  @override
  String get channelPublicNoDelete => 'The Public channel cannot be deleted.';

  @override
  String pushUnblockTitle(String name) {
    return 'Unblock $name?';
  }

  @override
  String get pushUnblockBody =>
      'A blocked contact cannot be on the radio. Putting it there unblocks it; its messages come back with the next sync.';

  @override
  String get pushUnblockOk => 'Unblock and put on the radio';

  @override
  String get pushedToRadioCleared =>
      'Put on the radio (no longer ignored or blocked)';

  @override
  String get consoleTitle => 'Command line';

  @override
  String get consoleHint => 'Commands to the repeater, with a history';

  @override
  String consoleIntro(String name) {
    return 'Commands go to $name exactly as typed, custom ones too. They need an admin login. Tap a command to edit it again.';
  }

  @override
  String get consoleInputHint => 'Command';

  @override
  String get consoleWaiting => 'Waiting for the reply…';

  @override
  String get consoleEmptyReply => '(empty reply)';

  @override
  String get consoleNotWaited => 'Sent; the reply was not waited for';

  @override
  String consoleElapsed(String s) {
    return '$s s';
  }

  @override
  String get consoleHistory => 'Command history';

  @override
  String get consoleHistoryEmpty => 'No commands yet.';

  @override
  String get consoleClearHistory => 'Clear the command history';

  @override
  String get consoleClearHistoryBody =>
      'The commands saved on this phone for this repeater are removed. The console window stays.';

  @override
  String get consoleClearOutput => 'Clear the console window';

  @override
  String consoleTooLong(int max) {
    return 'A command can have at most $max bytes.';
  }

  @override
  String get consoleConfirmTitle => 'Confirm with the name';

  @override
  String consoleConfirmBody(String name) {
    return 'The repeater may not come back from this command: it may switch off, become unreachable or get another key. To send it, type the repeater\'s name: $name';
  }

  @override
  String get consoleConfirmNoName =>
      'This repeater has no name to confirm with, so this command cannot be sent.';

  @override
  String get consoleNameLabel => 'Repeater name';

  @override
  String get consoleFavorites => 'Favourite commands';

  @override
  String get consoleFavoritesHint =>
      'The chips under the console window of every repeater. Hold a command and drag it to change the order.';

  @override
  String get consoleFavoriteAdd => 'Add';

  @override
  String get consoleFavoriteRemove => 'Remove';

  @override
  String get consoleFavoritesReset => 'Restore the defaults';

  @override
  String get consoleFavoritesNone => 'No favourite commands.';

  @override
  String consoleFavoriteNotAdded(int max) {
    return 'Not added: it is on the list already, or the list has $max commands.';
  }

  @override
  String get neighboursTitle => 'Neighbours';

  @override
  String get neighboursHint => 'Nodes it hears directly';

  @override
  String get neighboursLoadingHint =>
      'Long lists come in pages and can take a while.';

  @override
  String neighboursCount(int count) {
    return 'Neighbours: $count';
  }

  @override
  String neighboursPartial(int count) {
    return '$count read, the other answers were lost';
  }

  @override
  String get neighboursNone => 'No neighbours reported yet.';

  @override
  String get neighboursNoneHint =>
      'A repeater learns its neighbours from the zero-hop adverts of other repeaters.';

  @override
  String get neighbourHeard => 'Heard';

  @override
  String neighbourHeardAgo(String d) {
    return 'heard $d ago';
  }

  @override
  String get neighbourKeyPrefix => 'Key prefix';

  @override
  String get neighbourPosition => 'Position';

  @override
  String get neighbourOpenContact => 'Contact details';

  @override
  String get neighbourRemove => 'Remove from the list';

  @override
  String neighbourRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get neighbourRemoveBody =>
      'The list lives on the repeater: a removed neighbour comes back as soon as it is heard again.';

  @override
  String neighbourRemoved(String name) {
    return '$name removed from the neighbour list.';
  }

  @override
  String get neighboursRemoveAll => 'Remove all neighbours';

  @override
  String neighboursRemoveAllTitle(String name) {
    return 'Remove all neighbours of $name?';
  }

  @override
  String get neighboursRemoveAllBody =>
      'The list lives on the repeater and is emptied. Neighbours come back as soon as they are heard again.';

  @override
  String get neighboursRemovedAll => 'Neighbour list cleared.';

  @override
  String get neighboursRemoving => 'Removing…';

  @override
  String get neighboursDiscover => 'Discover neighbours';

  @override
  String get neighboursDiscovering => 'Sending the discovery request…';

  @override
  String get neighboursDiscoverSent =>
      'Discovery request sent. Nearby repeaters can take up to 60 seconds to answer: refresh the list to see new neighbours.';

  @override
  String neighboursOnMap(int placed, int total) {
    return 'On the map: $placed of $total (the others have no known position)';
  }

  @override
  String get neighboursMapNoCenter =>
      'The repeater has no known position: no lines to it.';

  @override
  String get repeaterOutcomeUnsupported =>
      'The repeater does not know this command.';

  @override
  String repeaterOutcomeRefused(String message) {
    return 'The repeater refused: $message';
  }

  @override
  String repeaterOutcomeUnclear(String message) {
    return 'The repeater answered: $message. Refresh to see whether it was done.';
  }

  @override
  String neighbourAgo(String d) {
    return '$d ago';
  }

  @override
  String get neighboursExport => 'Export as CSV';

  @override
  String neighboursExportSubject(String name) {
    return 'Neighbours of $name';
  }

  @override
  String get rsTitle => 'Settings';

  @override
  String get rsHint => 'Name, radio, adverts, passwords';

  @override
  String get rsIntro =>
      'Nothing is read until you ask: every field is one trip over the mesh. Values from an earlier read say when they were read. Tap a value to change it, hold it for help. Only what you change is written.';

  @override
  String get rsGroupIdentity => 'Identity';

  @override
  String get rsGroupPasswords => 'Passwords';

  @override
  String get rsGroupRadio => 'Radio';

  @override
  String get rsGroupAdverts => 'Adverts and flooding';

  @override
  String get rsGroupRepeating => 'Repeating';

  @override
  String get rsGroupAdvanced => 'Advanced';

  @override
  String get rsName => 'Repeater name';

  @override
  String get rsNameHelp =>
      'The name this repeater advertises to the mesh and shows up under in contact lists. The firmware rejects unusual characters. Others see the new name after the repeater\'s next advert. At most 31 bytes.';

  @override
  String get rsLat => 'Latitude';

  @override
  String get rsLon => 'Longitude';

  @override
  String get rsPositionHelp =>
      'Decimal degrees, sent out with the repeater\'s adverts and used to place it on maps. Pick on map fills both in.';

  @override
  String get rsPickOnMap => 'Pick on map';

  @override
  String get rsUsePosition => 'Use this position';

  @override
  String get rsOwnerInfo => 'Owner info';

  @override
  String get rsOwnerInfoHelp =>
      'Free-form operator or contact info shown to clients. Several lines allowed; it may be empty.';

  @override
  String get rsPassword => 'Admin password';

  @override
  String get rsPasswordHelp =>
      'Write-only: the current password is never shown. Changing it does not log out sessions already open. At most 15 bytes, no blanks at the start or end.';

  @override
  String get rsPasswordAgain => 'Repeat the password';

  @override
  String get rsGuestPassword => 'Guest password';

  @override
  String get rsGuestPasswordHelp =>
      'Password for read-only guest logins. At most 15 bytes. It is not kept on the phone.';

  @override
  String get rsRadio => 'Radio parameters';

  @override
  String get rsRadioHelp =>
      'Frequency in MHz, bandwidth in kHz, spreading factor and coding rate. They must match the rest of your mesh exactly, or the repeater becomes invisible to it, to you too. Firmware limits: 150–2500 MHz, 7–500 kHz, SF 5–12, CR 5–8. Takes effect after a reboot.';

  @override
  String get rsRadioNote =>
      'Frequency, bandwidth, SF and CR take effect after a reboot. TX power applies at once.';

  @override
  String get rsFreq => 'Frequency (MHz)';

  @override
  String get rsBw => 'Bandwidth (kHz)';

  @override
  String get rsSf => 'Spreading factor (SF)';

  @override
  String get rsCr => 'Coding rate (CR)';

  @override
  String get rsTx => 'TX power (dBm)';

  @override
  String get rsTxHelp =>
      'Transmit power in dBm, 0–30. The usable range depends on the board and on the power limits where the repeater stands. Takes effect at once.';

  @override
  String get rsRxgain => 'RX boosted gain';

  @override
  String get rsRxgainHelp =>
      'Boosted LNA gain on receive: a little more sensitivity for slightly higher current draw. Not every radio chip has it: nodes without it report the field as not supported.';

  @override
  String get rsAdvertInterval => 'Local advert interval (minutes)';

  @override
  String get rsAdvertIntervalHelp =>
      'The firmware takes 60–240 minutes, or 0 to switch it off.';

  @override
  String get rsFloodAdvertInterval => 'Flood advert interval (hours)';

  @override
  String get rsFloodAdvertIntervalHelp =>
      'How often the repeater floods its advert across the whole mesh, in hours. The firmware takes 3–168, or 0 to stop. Every one reaches the entire network, so a short interval costs everybody airtime.';

  @override
  String get rsFloodMax => 'Max flood hops';

  @override
  String get rsFloodMaxHelp =>
      'Hop limit for every flood packet the repeater forwards: one that has passed this many hops is dropped. Default 64. The two narrower limits apply on top of it.';

  @override
  String get rsFloodMaxUnscoped => 'Max flood hops (unscoped)';

  @override
  String get rsFloodMaxUnscopedHelp =>
      'Hop limit for flood packets without a region scope. Default 64.';

  @override
  String get rsFloodMaxAdvert => 'Max flood hops (adverts)';

  @override
  String get rsFloodMaxAdvertHelp =>
      'Hop limit for flooded adverts only. Default 8.';

  @override
  String get rsRepeat => 'Repeat packets';

  @override
  String get rsRepeatHelp =>
      'The master switch for forwarding. Off: the node stops repeating other people\'s packets; it still advertises itself and answers admin commands.';

  @override
  String get rsAllowReadOnly => 'Allow read-only (guest) access';

  @override
  String get rsAllowReadOnlyHelp =>
      'Lets anyone log in with the guest password to see status and settings, changing nothing.';

  @override
  String get rsMultiAcks => 'Send multiple ACKs';

  @override
  String get rsMultiAcksHelp =>
      'Off sends one acknowledgement for a packet it delivers, on sends it twice: it gets through more often at the cost of airtime.';

  @override
  String get rsLoopDetect => 'Loop detection';

  @override
  String get rsLoopDetectHelp =>
      'Drops flood packets that keep coming back to this node, which is what a routing loop looks like from here. Stricter levels catch a loop sooner but also drop a genuine packet that went a long way round sooner.';

  @override
  String get rsDutycycle => 'Duty cycle (%)';

  @override
  String get rsDutycycleHelp =>
      'The largest share of time the repeater may spend transmitting, 1–100 %. 100 means no throttling.';

  @override
  String get rsPathHashMode => 'Path hash mode (0–2)';

  @override
  String get rsPathHashModeHelp =>
      'Bytes per hop in the paths this repeater builds: 0 = 1 byte (most prefix collisions), 1 = 2 bytes, 2 = 3 bytes (fewest).';

  @override
  String get rsRxdelay => 'RX delay base (0–20)';

  @override
  String get rsRxdelayHelp =>
      'Staggers the repeating of flood packets by reception quality: a node that heard a packet well repeats it sooner. 0 switches it off (the firmware default).';

  @override
  String get rsTxdelay => 'TX delay factor (0–2)';

  @override
  String get rsTxdelayHelp =>
      'Random wait before repeating a flood packet, as a multiple of its airtime, so neighbouring repeaters do not collide. 0 repeats at once.';

  @override
  String get rsDirectTxdelay => 'Direct TX delay factor (0–2)';

  @override
  String get rsDirectTxdelayHelp =>
      'The same wait for packets repeated along a known direct route. Usually lower than the flood one.';

  @override
  String get rsIntThresh => 'Interference threshold (dB)';

  @override
  String get rsIntThreshHelp =>
      'dB above the noise floor: while the repeater hears something stronger it treats the channel as busy and waits. 0 switches the check off.';

  @override
  String get rsAgcReset => 'AGC reset interval';

  @override
  String get rsAgcResetHelp =>
      'A multiple of 4; 0 switches periodic AGC resets off.';

  @override
  String get rsCad => 'Channel activity detection (CAD)';

  @override
  String get rsCadHelp =>
      'The radio checks whether the channel is busy before transmitting and waits if it is. Firmware 1.17 or newer.';

  @override
  String rsCliName(String key) {
    return 'In the command line: $key';
  }

  @override
  String get rsOn => 'On';

  @override
  String get rsOff => 'Off';

  @override
  String get rsNotRead => 'Not read yet';

  @override
  String get rsWriteOnly => 'Write-only, never shown';

  @override
  String get rsUnsupported => 'Not supported by this repeater';

  @override
  String rsReadEarlier(String when) {
    return 'From an earlier read ($when), may be out of date';
  }

  @override
  String rsChangedTo(String value) {
    return 'New: $value';
  }

  @override
  String get rsReadNoReply => 'Not read: no reply';

  @override
  String get rsReadNotTried => 'Not read: an earlier field got no reply';

  @override
  String get rsReadCancelled => 'Not read: cancelled';

  @override
  String rsReadFailed(String code) {
    return 'Not read ($code)';
  }

  @override
  String rsReadFailedSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields were not read.',
      one: '1 field was not read.',
    );
    return '$_temp0';
  }

  @override
  String get rsReadAgain => 'Read them';

  @override
  String get rsReadGroup => 'Read';

  @override
  String get rsReadAll => 'Read all';

  @override
  String get rsReadField => 'Read this field';

  @override
  String rsReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields',
      one: '1 field',
    );
    return 'Reading $_temp0…';
  }

  @override
  String rsReadingStep(int done, int total, String field) {
    return 'Read $done of $total: $field';
  }

  @override
  String get rsReadingHint =>
      'One trip over the mesh per field, up to 30 s each.';

  @override
  String rsWriting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields',
      one: '1 field',
    );
    return 'Writing $_temp0…';
  }

  @override
  String rsWritingStep(int done, int total, String field) {
    return 'Written $done of $total: $field';
  }

  @override
  String get rsActing => 'Sending the command…';

  @override
  String get rsWritten => 'Written';

  @override
  String get rsWrittenReboot => 'Written: takes effect after a reboot';

  @override
  String get rsWriteUnsupported =>
      'Not supported by this repeater (it may be stored all the same)';

  @override
  String get rsWriteNoReply =>
      'No reply: it may have been written. Read it again to see.';

  @override
  String get rsWriteNoReplyPassword =>
      'No reply: the admin password may have changed. At the next login try the new one first.';

  @override
  String rsWriteRefused(String message) {
    return 'Refused: $message';
  }

  @override
  String get rsWriteNotTried =>
      'Not written: an earlier field got no reply or it was cancelled';

  @override
  String rsWriteFailed(String code) {
    return 'Not written ($code)';
  }

  @override
  String get rsWriteAllFailed => 'Nothing was written.';

  @override
  String rsWroteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settings written',
      one: '1 setting written',
    );
    return '$_temp0';
  }

  @override
  String rsUnsupportedCount(int count) {
    return '$count not supported';
  }

  @override
  String rsFailedCount(int count) {
    return '$count not written';
  }

  @override
  String rsApply(int count) {
    return 'Write ($count)';
  }

  @override
  String rsApplyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Write $count settings?',
      one: 'Write 1 setting?',
    );
    return '$_temp0';
  }

  @override
  String get rsApplyRadioWarning =>
      'Wrong radio parameters make the repeater unreachable over the mesh, for you too: only someone at the repeater can fix it. They take effect after a reboot.';

  @override
  String get rsApplyPasswordWarning =>
      'From now on you log in to this repeater with the new admin password. A password saved on the server follows it.';

  @override
  String get rsApplyNameNote =>
      'Others see the new name after the repeater\'s next advert; until then the server\'s lists keep the old one.';

  @override
  String get rsApplyRepeatOffWarning =>
      'With repeating off the node stops forwarding packets: it is no longer a repeater.';

  @override
  String get rsApplyPositionNote =>
      'The position is sent out with every advert of the repeater.';

  @override
  String rsTypeName(String name) {
    return 'Type the repeater name ($name) to confirm:';
  }

  @override
  String get rsUnderstood => 'I understand';

  @override
  String get rsWrite => 'Write';

  @override
  String get rsSetValue => 'Set';

  @override
  String get rsUndo => 'Undo the change';

  @override
  String get rsShow => 'Show';

  @override
  String get rsHide => 'Hide';

  @override
  String get rsLeaveTitle => 'Discard the changes?';

  @override
  String get rsLeaveBody =>
      'The changes made here have not been written to the repeater.';

  @override
  String get rsAdminOnly => 'Settings need an admin login to the repeater.';

  @override
  String get rsRebootNeeded => 'Some changes take effect after a reboot.';

  @override
  String get rsSavedPasswordUpdated =>
      'The password saved on the server is now the new one.';

  @override
  String get rsSavedPasswordNotStored =>
      'The password saved on the server could not be changed: the next automatic login will fail. Log in with the new password and save it.';

  @override
  String get rsRoomPasswordUpdated =>
      'The room\'s saved password is now the new one.';

  @override
  String get rsAutoLoginOff =>
      'The room\'s password could not be saved: its automatic login was switched off.';

  @override
  String get rsAutoLoginLeftOn =>
      'The room\'s password could not be saved and its automatic login is still on: it will fail.';

  @override
  String get rsErrEmpty => 'Cannot be empty';

  @override
  String get rsErrControl => 'No control characters';

  @override
  String rsErrLong(int max) {
    return 'At most $max bytes';
  }

  @override
  String get rsErrBlank => 'No blanks at the start or end';

  @override
  String get rsErrNumber => 'Not a number';

  @override
  String get rsErrInteger => 'A whole number';

  @override
  String rsErrRange(String min, String max) {
    return 'From $min to $max';
  }

  @override
  String rsErrMin(String min) {
    return 'At least $min';
  }

  @override
  String rsErrStep(int step) {
    return 'A multiple of $step';
  }

  @override
  String get rsErrRadio =>
      'Frequency 150–2500 MHz, bandwidth 7–500 kHz, SF 5–12, CR 5–8';

  @override
  String get rsErrCommand => 'Too long for one command (160 bytes)';

  @override
  String get rsErrMismatch => 'The two passwords differ';

  @override
  String get rsActZerohop => 'Send zero-hop advert';

  @override
  String get rsActFlood => 'Send flood advert';

  @override
  String get rsActFloodBody =>
      'The advert is flooded across the whole mesh, which loads the network. Usually a zero-hop advert is enough.';

  @override
  String get rsActSend => 'Send';

  @override
  String get rsActClockSync => 'Sync the clock with the server\'s';

  @override
  String get rsActReboot => 'Reboot the repeater';

  @override
  String get rsActRebootButton => 'Reboot';

  @override
  String rsRebootTitle(String name) {
    return 'Reboot $name?';
  }

  @override
  String get rsRebootBody =>
      'It drops off the mesh for a few seconds. The firmware does not answer this command.';

  @override
  String get rsRebootSent =>
      'Reboot sent: the repeater should be restarting (it does not answer this).';

  @override
  String get rsActPoweroff => 'Power off the repeater';

  @override
  String get rsActPoweroffButton => 'Power off';

  @override
  String get rsPoweroffBody =>
      'It cannot be switched on again over the mesh: it stays off until someone powers it on at the site. Firmware 1.17 or newer.';

  @override
  String get rsPoweroffNoName =>
      'This repeater has no name, so the power-off cannot be confirmed.';

  @override
  String get rsPoweroffSent =>
      'Power-off sent: the repeater should be shutting down.';

  @override
  String get rsActDone => 'Done.';

  @override
  String rsWarnUnusual(String rule) {
    return 'Unusual: $rule. The repeater may refuse it.';
  }

  @override
  String get moreInfo => 'More information';

  @override
  String get rgTitle => 'Regions';

  @override
  String get rgHint => 'Which regions it repeats';

  @override
  String get rgListTitle => 'Regions on the repeater';

  @override
  String get rgInfo =>
      'Which flood-scoped packets this repeater passes on. A region with flood allowed is repeated, one with flood denied is dropped. The * row is for packets without a region scope. Changes work at once, but live only in the repeater\'s memory until you save them. Tap a region for its actions.';

  @override
  String get rgWildcard => 'Packets without a region';

  @override
  String get rpAdvert => 'Advert';

  @override
  String get rpAdvertHint => 'Zero-hop: to the nodes that hear it directly';

  @override
  String get rpAdvertSent => 'Advert sent.';

  @override
  String get rpFloodAdvert => 'Flood advert';

  @override
  String get rpFloodAdvertHint => 'Across the whole mesh';

  @override
  String get rpFloodAdvertSent => 'Flood advert sent.';

  @override
  String get rgAnonHint => 'Read only: the regions it floods for';

  @override
  String get rgAnonRead => 'Read the regions';

  @override
  String get rgAnonInfo =>
      'Without an admin login the repeater gives only a flat list: the names of the regions it passes flood packets on for. No tree, no denied regions, no home region and no default scope. \"Packets without a region\" means it also floods packets with no region scope. The request goes without a login: the repeater answers it only over a direct route (not when the route to it is flood), and only 4 such requests per 3 minutes from everyone together.';

  @override
  String get rgAnonNone => 'The repeater floods for no region.';

  @override
  String get rgFloodAllowed => 'Flood allowed';

  @override
  String get rgFloodDenied => 'Flood denied';

  @override
  String get rgHome => 'home';

  @override
  String get rgNone => 'No regions yet: only the * row.';

  @override
  String get rgTruncated => 'The list may be incomplete.';

  @override
  String get rgTruncatedInfo =>
      'The repeater has more regions than fit in one reply (160 bytes): the end is missing and the last name may be cut. See the rest in the command line: region list allowed.';

  @override
  String get rgLastCut =>
      'The name may be cut (the list is incomplete): change this region in the command line.';

  @override
  String get rgUnsaved => 'Not saved: lost when the repeater restarts.';

  @override
  String get rgSave => 'Save';

  @override
  String get rgSaving => 'Saving…';

  @override
  String get rgSaved => 'Regions saved on the repeater.';

  @override
  String get rgWorking => 'Sending…';

  @override
  String get rgDone => 'Done.';

  @override
  String get rgReadAgain => 'Read the list again to check.';

  @override
  String get rgAdd => 'Add region';

  @override
  String get rgAddOk => 'Add';

  @override
  String get rgName => 'Name';

  @override
  String get rgNameInfo =>
      'Letters, digits and - \$ #, no spaces; up to 30 bytes.';

  @override
  String get rgNameEmpty => 'Enter a name.';

  @override
  String get rgNameLong => 'Too long: up to 30 bytes.';

  @override
  String get rgNameChar => 'Only letters, digits and - \$ #.';

  @override
  String get rgNameTaken => 'The repeater has this region already.';

  @override
  String get rgParent => 'Inside';

  @override
  String get rgTopLevel => 'Top level';

  @override
  String rgAdded(String name) {
    return 'Region $name added.';
  }

  @override
  String rgAddedUnder(String name, String parent) {
    return 'Region $name added inside $parent.';
  }

  @override
  String get rgAllowFlood => 'Allow flood';

  @override
  String get rgDenyFlood => 'Deny flood';

  @override
  String get rgSetHome => 'Set as home region';

  @override
  String rgHomeSet(String name) {
    return '$name is the home region now.';
  }

  @override
  String get rgMove => 'Move to another region';

  @override
  String rgMoveTitle(String name) {
    return 'Move $name into';
  }

  @override
  String get rgMoveInfo =>
      'Choose the region to nest it in, or the top level. The regions nested in it move along.';

  @override
  String get rgMoveOk => 'Move';

  @override
  String rgMoved(String name, String parent) {
    return '$name moved into $parent.';
  }

  @override
  String rgMovedTop(String name) {
    return '$name moved to the top level.';
  }

  @override
  String rgMovedFloodLost(String name) {
    return '$name was moved, but its flood could not be denied again: it allows flood now. Deny it again.';
  }

  @override
  String get rgRemove => 'Delete region';

  @override
  String rgRemoveTitle(String name) {
    return 'Delete region $name?';
  }

  @override
  String get rgRemoveBody =>
      'A region with regions nested in it cannot be deleted.';

  @override
  String rgRemoved(String name) {
    return 'Region $name deleted.';
  }

  @override
  String get rgDefaultTitle => 'Default scope';

  @override
  String get rgDefaultInfo =>
      'The region this repeater puts on the flood packets it sends itself: only repeaters that allow that region pass them on. Saved on the repeater at once, without Save. If its flood was denied, the repeater allows it.';

  @override
  String get rgDefaultNone => 'None (unscoped)';

  @override
  String get rgDefaultUnknown => 'Could not be read: refresh';

  @override
  String rgDefaultSet(String name) {
    return 'Default scope: $name.';
  }

  @override
  String get rgDefaultCleared =>
      'No default scope: its own floods go out unscoped.';

  @override
  String get rgApply => 'Apply';

  @override
  String get rgLeaveTitle => 'Leave without saving?';

  @override
  String get rgLeaveBody =>
      'The region changes work now, but the repeater forgets them when it restarts. You can save them later from this screen.';

  @override
  String get rgLeave => 'Leave';

  @override
  String get roleAdminShort => 'Admin';

  @override
  String get roleGuestShort => 'Guest';

  @override
  String get repeaterAnalyzer => 'Path analyzer';

  @override
  String get repeaterAnalyzerHint => 'Recent messages this repeater passed on';

  @override
  String get repeaterSessionUnknownShort => 'Session not known';

  @override
  String routeBubbleAdvert(String ago) {
    return 'advert $ago';
  }

  @override
  String get rgAddTruncated =>
      'The list is incomplete: the repeater may have this name already, and adding it again would move that region.';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get roleReadOnlyShort => 'Read only';

  @override
  String get roleReadWriteShort => 'Read and write';

  @override
  String get repeaterRoleGuest => 'guest';

  @override
  String get repeaterRoleGuestHelp =>
      'A guest login gets the status, the neighbours, the owner and version, and the base telemetry (battery, and the temperature on some boards). The console, the settings and the regions need an admin login.';

  @override
  String get repeaterRoleReadHelp =>
      'This login gets the status, the telemetry, the neighbours and the owner and version. The console, the settings and the regions need an admin login.';

  @override
  String get repeaterNotLoggedInHelp =>
      'Log in for the status, the telemetry and the neighbours. An empty password gets the role the repeater keeps for this radio, else a guest login when its guest password is the default blank one.';

  @override
  String get repeaterAdminToolHint =>
      'The repeater answers this for an admin login only; any other login gets no reply. Log in with the admin password.';

  @override
  String get repeaterNoReplyRelogin =>
      'No reply again. The repeater may have forgotten the login: a reboot ends it, and a guest login is the first to go when the repeater has many. Log in again.';

  @override
  String get neighboursNoReplyRelogin =>
      'No reply again. The repeater may have forgotten the login (a reboot, or many logins): log in again on the repeater\'s page.';

  @override
  String get rpOwnerRequest => 'Owner and version';

  @override
  String get rpOwnerName => 'Name';

  @override
  String get rpOwnerText => 'Owner';

  @override
  String get rpOwnerFirmware => 'Firmware';

  @override
  String get rpOwnerNone => '(none)';

  @override
  String get rpOwnerVersionNeedsServer => 'needs a server update';

  @override
  String get rpOwnerAnonNoReply =>
      'Asked without a login: the repeater answers only over a direct route, and only a few such requests (4 per 3 minutes from everyone). Try again later.';

  @override
  String get rpOwnerVersionTooOld =>
      'firmware older than 1.12 does not tell it';

  @override
  String get rpOwnerVersionLogin => 'log in to see it';

  @override
  String repeaterClockAheadBy(String d) {
    return 'repeater ahead by $d';
  }

  @override
  String repeaterClockBehindBy(String d) {
    return 'repeater behind by $d';
  }

  @override
  String get contactInfo => 'Contact';

  @override
  String get contactMenu => 'Contact actions';

  @override
  String get setDirect => 'Set direct';

  @override
  String get setDirectTitle => 'Set the path to direct?';

  @override
  String get setDirectBody =>
      'Messages will go straight to the node, with no repeater in between. This changes the path on the radio only; the saved paths are kept.';

  @override
  String get directSet => 'Path set to direct';

  @override
  String get routeMapHintDm =>
      'From your radio to the contact, the way the message went. Dashed: hops in between have no known position.';

  @override
  String get routeMapPeerNoPosition =>
      'The contact has no known position: the route ends at its last placed hop.';

  @override
  String get routeMapOpen => 'Show the route on the map';

  @override
  String get messageSettingsTitle => 'Message sending';

  @override
  String get messageSettingsSubtitle =>
      'Retries of direct messages, channel resend';

  @override
  String get messageSettingsSaved => 'Saved on the server';

  @override
  String get dmRetryTitle => 'Direct messages: retries';

  @override
  String get dmRetryIntro =>
      'When no acknowledgement comes, the server sends a direct message again. Retries are counted after the first send: 3 retries = 4 attempts.';

  @override
  String get dmRetryDirectHeader => 'When the path is known (direct)';

  @override
  String get dmRetryFloodHeader => 'When no path is known (flood)';

  @override
  String get dmRetryOtherHeader => 'Other';

  @override
  String get dmRetryDirectRetries => 'Direct retries';

  @override
  String get dmRetryDirectRetriesHint =>
      'Attempts via the known path before switching to flood';

  @override
  String get dmRetryFloodAfterDirect => 'Flood retries';

  @override
  String get dmRetryFloodAfterDirectHint =>
      'Flood attempts after the direct retries are used up (when the contact has no saved paths)';

  @override
  String get dmRetryInterval => 'Interval (s)';

  @override
  String get dmRetryDirectIntervalHint =>
      'Seconds to wait between direct retries';

  @override
  String get dmRetryFloodRetries => 'Max retries';

  @override
  String get dmRetryFloodRetriesHint =>
      'Flood retry attempts (also used after the saved paths were tried in turn)';

  @override
  String get dmRetryFloodIntervalHint =>
      'Seconds to wait between flood retries';

  @override
  String get dmRetryGrace => 'Grace period (s)';

  @override
  String get dmRetryGraceHint =>
      'Wait for a late acknowledgement after the last retry';

  @override
  String valueRange(int min, int max) {
    return 'From $min to $max';
  }

  @override
  String get echoNotHeard => 'No repeater was heard repeating it';

  @override
  String get echoNotHeardResent =>
      'No repeater was heard repeating it, also after the automatic resend';

  @override
  String get detailsRssi => 'RSSI';

  @override
  String get channelResendTitle => 'Channels: automatic resend';

  @override
  String get channelResendOn => 'Resend when no repeater repeats it';

  @override
  String get channelResendHint =>
      'After a channel send the server listens for a repeater repeating the message. When none is heard, it sends the same packet once more (as \"Repeat on air\" does), listens again, and marks the message as not heard if still nothing. Only once, never in a loop.';

  @override
  String get channelResendDelay => 'Delay (s)';

  @override
  String get channelResendDelayHint =>
      'Seconds to wait after the first check before sending again';

  @override
  String get cleanupWhere => 'Where';

  @override
  String get cleanupWhereInfo =>
      'Radio: contacts on the radio are taken off it, but the server still knows them. Memory: contacts only the server knows are forgotten. Both: off the radio and forgotten.';

  @override
  String get cleanupScopeRadio => 'Radio';

  @override
  String get cleanupScopeCache => 'Memory';

  @override
  String get cleanupScopeBoth => 'Both';

  @override
  String get cleanupFilters => 'Filters';

  @override
  String get cleanupFiltersInfo =>
      'A contact must match every filter that is set. Protected contacts, favourites, contacts with messages or with their own saved paths, My Repeaters, repeaters of saved paths and rooms in use are always kept.';

  @override
  String get cleanupNotHeard => 'Not heard for (days)';

  @override
  String get cleanupNotHeardInfo =>
      'By when the server last heard it. A contact without that date never matches.';

  @override
  String get cleanupFarther => 'Farther than (km)';

  @override
  String get cleanupFartherInfo =>
      'From the position of your radio. A contact without a position never matches.';

  @override
  String get cleanupNoPosition => 'Without a position';

  @override
  String get cleanupOneDay => 'Heard on one day only';

  @override
  String get cleanupOneDayInfo =>
      'First and last heard on the same day, which is over.';

  @override
  String get cleanupSameName => 'Same name as a newer one';

  @override
  String get cleanupSameNameInfo =>
      'Another contact of exactly this name was heard later (a node with a new key, for example). Only the most recently heard one stays.';

  @override
  String get cleanupNameContains => 'Name contains';

  @override
  String get cleanupNameExcludes => 'Name does not contain';

  @override
  String get cleanupNightly => 'Nightly cleanup';

  @override
  String get cleanupShow => 'Show contacts';

  @override
  String get cleanupPickFilter => 'Set a filter first';

  @override
  String get cleanupNoOwnPosition =>
      'Your radio has no position, so the distance is not known';

  @override
  String cleanupKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n matching contacts are kept',
      few: '$n matching contacts are kept',
      one: '1 matching contact is kept',
    );
    return '$_temp0';
  }

  @override
  String get cleanupKeptProtected => 'protected';

  @override
  String get cleanupKeptMessages => 'has messages';

  @override
  String get cleanupKeptMyRepeater => 'My Repeaters';

  @override
  String get cleanupKeptSavedPath => 'in a saved path';

  @override
  String get cleanupKeptRoom => 'room in use';

  @override
  String get cleanupKeptBlocked => 'blocked';

  @override
  String get cleanupKeptFavourite => 'favourites';

  @override
  String get cleanupKeptOwnPaths => 'has saved paths';

  @override
  String get cleanupKeptOther => 'other reason';

  @override
  String get cleanupNone => 'No matching contacts.';

  @override
  String cleanupSelected(int n, int total) {
    return 'Ticked: $n of $total';
  }

  @override
  String get cleanupSelectAll => 'All';

  @override
  String get cleanupSelectNone => 'None';

  @override
  String cleanupDelete(int n) {
    return 'Delete ticked ($n)';
  }

  @override
  String cleanupTooMany(int n) {
    return 'At most $n at once';
  }

  @override
  String cleanupConfirmTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Delete $n contacts?',
      few: 'Delete $n contacts?',
      one: 'Delete 1 contact?',
    );
    return '$_temp0';
  }

  @override
  String get cleanupConfirmDevice =>
      'Off the radio, but the server still knows them: they can be put back.';

  @override
  String get cleanupConfirmCache =>
      'The server forgets them until it hears them again.';

  @override
  String get cleanupConfirmAll =>
      'Off the radio, and the server forgets them until it hears them again.';

  @override
  String cleanupConfirmRepeaters(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n of them are repeaters. In message routes a forgotten repeater shows only as a hash until it is heard again.',
      few:
          '$n of them are repeaters. In message routes a forgotten repeater shows only as a hash until it is heard again.',
      one: '1 of them is a repeater. In message routes a forgotten repeater shows only as a hash until it is heard again.',
    );
    return '$_temp0';
  }

  @override
  String get cleanupConfirmBackup => 'The server backs up its database first.';

  @override
  String get cleanupReasonSilent => 'long silent';

  @override
  String get cleanupReasonFar => 'far away';

  @override
  String get cleanupReasonNoPosition => 'no position';

  @override
  String get cleanupReasonOneDay => 'heard on one day';

  @override
  String cleanupReasonOneDayOn(String date) {
    return 'heard only on $date';
  }

  @override
  String get cleanupReasonSameName => 'a newer one has this name';

  @override
  String cleanupReasonNewer(String key, String ago) {
    return 'newer one: $key ($ago)';
  }

  @override
  String get cleanupReasonName => 'name';

  @override
  String get cleanupReasonType => 'type';

  @override
  String get cleanupBackup => 'Backing up the database…';

  @override
  String cleanupProgress(int n, int total) {
    return 'Deleted $n of $total';
  }

  @override
  String cleanupFailed(int n) {
    return 'Not deleted: $n';
  }

  @override
  String get cleanupMayLeave =>
      'You may leave this screen, the server goes on.';

  @override
  String cleanupDone(int n) {
    return 'Deleted: $n';
  }

  @override
  String cleanupCancelled(int n) {
    return 'Stopped. Deleted before that: $n';
  }

  @override
  String cleanupBackupFile(String file) {
    return 'Backup: $file';
  }

  @override
  String get cleanupOutGone => 'no longer there';

  @override
  String get cleanupOutOnRadio => 'is on the radio now';

  @override
  String get cleanupOutNotOnRadio => 'was not on the radio';

  @override
  String get cleanupNightlyOn => 'Every night';

  @override
  String get cleanupNightlyInfo =>
      'The server deletes the matching contacts by itself, without asking. These filters are separate from the ones for a cleanup by hand, and \"Not heard for\" must be set.';

  @override
  String get cleanupNightlyHour => 'Hour';

  @override
  String get cleanupNightlyPaused =>
      'Switched off by the server\'s update: its old settings could not be carried over safely. Check the filters and switch it on again.';

  @override
  String get cleanupNightlyNeedsDays => 'Set \"Not heard for (days)\"';

  @override
  String get cleanupNightlyConfirmTitle => 'Clean up every night?';

  @override
  String cleanupNightlyConfirmBody(String hour) {
    return 'At $hour the server deletes all matching contacts, without asking.';
  }

  @override
  String serviceRadioConnected(String name) {
    return '$name connected';
  }

  @override
  String serviceRadioConnecting(String name) {
    return 'connecting to $name';
  }

  @override
  String get addDevice => 'Add device';

  @override
  String get devicesSection => 'Devices';

  @override
  String get startEmpty =>
      'Nothing here yet.\n\nServer: pair this phone with your mc-webui server. In its web UI open Devices and show a pairing code.\nDevice: connect straight to a MeshCore radio near you, over Bluetooth, USB or Wi-Fi.';

  @override
  String get deviceAddIntro =>
      'A radio talks to one app at a time. Disconnect it in other apps first, also on other phones and computers.';

  @override
  String get deviceBluetooth => 'Bluetooth';

  @override
  String get deviceSearch => 'Search for radios';

  @override
  String get deviceSearching => 'Searching… tap to stop';

  @override
  String get deviceSearchHint => 'Keep the radio switched on and close by';

  @override
  String get deviceSearchFailed =>
      'The search did not start. Wait a moment and try again.';

  @override
  String get deviceNoneFound =>
      'No radio found. A radio that is connected to another app or phone does not show up here. On Android 11 and older, Location must also be switched on.';

  @override
  String deviceSignal(int rssi) {
    return 'Signal $rssi dBm';
  }

  @override
  String get deviceUsb => 'USB';

  @override
  String get deviceUsbConnect => 'Connect by cable';

  @override
  String get deviceUsbHint =>
      'Plug the radio into the phone first. Its firmware must be the USB version.';

  @override
  String get deviceNetwork => 'Wi-Fi or network';

  @override
  String get deviceNetworkHint =>
      'For a radio with Wi-Fi firmware in the same network as the phone.';

  @override
  String get deviceHost => 'Address';

  @override
  String get devicePort => 'Port';

  @override
  String get deviceBadAddress =>
      'Enter an address like 192.168.1.20 and a port from 1 to 65535.';

  @override
  String get deviceConnect => 'Connect';

  @override
  String get deviceDisconnect => 'Disconnect';

  @override
  String get deviceRetry => 'Try again';

  @override
  String get deviceConnecting => 'Connecting to the radio…';

  @override
  String get devicePinHint =>
      'If Android asks for a PIN, enter the one shown on the radio\'s screen. A radio without a screen usually has 123456.';

  @override
  String deviceOtherRadio(String found, String wanted) {
    return '$found answered here, not $wanted. Nothing was changed.';
  }

  @override
  String get deviceSharedTitle => 'A server uses this radio';

  @override
  String deviceSharedBody(String name, String server) {
    return '$name is the radio of your server $server. A radio serves one connection: while the phone is connected, the server may miss messages, and the phone may miss those the server takes. Connect only when the server is not using it.';
  }

  @override
  String get deviceConnectAnyway => 'Connect anyway';

  @override
  String deviceDisconnectFirst(String name) {
    return 'Disconnect $name?';
  }

  @override
  String get deviceDisconnectFirstBody =>
      'The phone holds one radio at a time, so the current one is disconnected first. If you add nothing, it is connected again.';

  @override
  String get deviceNotConnected => 'Not connected. Saved messages are here.';

  @override
  String get deviceReading => 'Connected, reading…';

  @override
  String get deviceSettings => 'Name and connection';

  @override
  String get deviceRename => 'Rename device';

  @override
  String get deviceNameHelper =>
      'Only on this phone. The radio keeps its own name.';

  @override
  String get deviceRemove => 'Remove device';

  @override
  String deviceRemoveConfirm(String name) {
    return 'Remove $name from this phone? Its messages saved here are deleted for good. Nothing changes on the radio.';
  }

  @override
  String get deviceAddresses => 'Ways to connect';

  @override
  String get deviceAddressesHint =>
      'The first one is used. Tap another to switch to it; the history is the same.';

  @override
  String get deviceAddressUsed => 'in use';

  @override
  String get deviceAddAddress => 'Add a way to connect';

  @override
  String get deviceEditAddress => 'Change the address';

  @override
  String get bluetoothAskTitle => 'Access to Bluetooth';

  @override
  String get bluetoothAskBody =>
      'Android will now ask whether mc-app may find and connect to nearby devices. The app uses this only for your radio.\n\nAndroid 11 and older ask about location instead, because they do not allow a Bluetooth search without it. The app does not read your location for this.';

  @override
  String get bluetoothTurnOn => 'Turn on';

  @override
  String get continueButton => 'Continue';

  @override
  String get linkBluetoothOff => 'Bluetooth is off on the phone.';

  @override
  String get linkNoPermission =>
      'mc-app may not use Bluetooth. Allow \"Nearby devices\" for it in Android\'s settings (Android 11 and older: \"Location\").';

  @override
  String get linkNotFound =>
      'The radio does not answer. It may be off, too far away, or connected to another app or phone.';

  @override
  String get linkInUse =>
      'Another app or a server is using the radio. Disconnect it there, then try again.';

  @override
  String get linkPairing =>
      'Pairing failed: the PIN was wrong or the radio no longer knows this phone. Try again. A radio with a screen shows the PIN there, a new one after each reboot unless it has one of its own; a radio without a screen usually has 123456. If that does not help, remove the radio in Android\'s Bluetooth settings first.';

  @override
  String get linkUsbMissing =>
      'No radio on the USB port. Plug it in; the phone must support USB devices (OTG).';

  @override
  String get linkUsbRefused =>
      'Android was not allowed to use the USB radio. Unplug it, plug it in and allow it.';

  @override
  String get linkUnreachable =>
      'Nothing answers at this address. Check that the phone and the radio are in the same network.';

  @override
  String get linkWrongRadio =>
      'Another radio answers here. Nothing was read from it.';

  @override
  String get errRadioOffline => 'The radio is not connected now.';

  @override
  String get errNotSupported =>
      'This does not work over a direct connection to a radio yet.';

  @override
  String get outRadioOffline => 'the radio is not connected';

  @override
  String get outChannelNotOnRadio => 'this channel is no longer on the radio';

  @override
  String get storedOnPhone => 'only on this phone';

  @override
  String get batteryExplainRadio =>
      'To keep the connection to the radio while the phone sleeps, Android must not put mc-app to sleep. On the next screen show all apps, find mc-app and choose \"Don\'t optimise\" (Samsung: Apps, mc-app, Battery, Unrestricted).';

  @override
  String get batteryWarningRadio =>
      'The connection to the radio may break while the phone sleeps: battery optimisation is on for mc-app.';

  @override
  String get deviceStillBusy =>
      'The connection to the radio is still being closed. Try again in a moment.';

  @override
  String get deviceOff => 'Not connected';

  @override
  String get deviceLinkDown => 'Disconnected';

  @override
  String get sourceMute => 'Mute notifications';

  @override
  String get sourceUnmute => 'Unmute notifications';

  @override
  String get sourceMuted => 'Notifications muted';

  @override
  String get movedToPhone => 'Taken off the radio (kept on the phone)';

  @override
  String get deleteFromRadioPhone => 'Off the radio (keep on the phone)';

  @override
  String get filterPhone => 'Phone only';

  @override
  String get hopSearchHintRadio =>
      'A piece of the name or of the key (hex). Repeaters on the radio and on the phone.';

  @override
  String get signedAdvertHintRadio => 'The radio checks its signature';

  @override
  String msgBlockBodyRadio(String name) {
    return 'Messages from $name will be hidden in this app. Contacts > menu > Blocked lists them, with an unblock.';
  }

  @override
  String get blockedHintRadio =>
      'Messages of blocked senders are hidden in this app.';

  @override
  String get channelKeyMissing =>
      'The channel\'s key is not on this phone. Connect the radio and try again.';

  @override
  String get dmStopRetryHintRadio =>
      'It is not sent again; it shows as not delivered.';

  @override
  String get channelDeleteBodyRadio =>
      'The channel is removed from the radio, its messages from this phone. This cannot be undone; you can join it again later if you have its key.';

  @override
  String get dmRetryIntroRadio =>
      'When no acknowledgement comes, the app sends a direct message again. Retries are counted after the first send: 3 retries = 4 attempts.';

  @override
  String get messageSettingsSubtitleRadio => 'Retries of direct messages';

  @override
  String get messageSettingsSavedRadio => 'Saved on the phone';

  @override
  String permissionRemoteCliConfirmRadio(String name) {
    return '$name will be able to run commands on your radio over the mesh, also ones that change its settings. Allow?';
  }

  @override
  String get pushUnblockBodyRadio =>
      'This contact is blocked. Putting it on the radio unblocks it; its messages come back.';

  @override
  String channelRegionUnknownRadio(String region) {
    return 'Region $region is not on the app\'s list yet. Without it your messages in this channel go out in the radio\'s default region, if it has one.';
  }

  @override
  String get regionListEmptyRadio => 'There are no regions yet.';

  @override
  String get errRegionExists => 'This region is on the list already.';

  @override
  String get radioDefaultScopeHintRadio =>
      'Used for what is sent without a region of its own (channels without one). The radio remembers it. A region is added to the list in the details of a channel.';

  @override
  String get channelResendHintRadio =>
      'After a channel send the app listens for a repeater repeating the message. When none is heard, it sends the same packet once more (as \"Repeat on air\" does), listens again, and marks the message as not heard if still nothing. Only once, and only while the radio stays connected.';

  @override
  String get pickTarget => 'Where to add it?';

  @override
  String get errInvalidAdvert =>
      'The link is damaged or its signature is wrong.';

  @override
  String get errNoAdvert =>
      'The radio has not heard an advert of this contact yet.';

  @override
  String get errInvalidInput => 'This value is not valid.';

  @override
  String get errRadioRefused => 'The radio refused it.';

  @override
  String get errNotKnown => 'It is not in the app any more.';

  @override
  String get errDuplicatePath => 'This path is saved for the contact already.';

  @override
  String get errTooManyPaths =>
      'The contact has as many saved paths as it may.';

  @override
  String get errAppInternal => 'Something went wrong in the app. Try again.';

  @override
  String get telemetryPermissionsHintRadio =>
      'Counts only where the radio\'s own telemetry setting is \"Contacts with permission\" (Radio, My radio).';

  @override
  String get dmRetryNotRunningRadio => 'Nothing to stop: the retries are over.';

  @override
  String get radioNotConnectedRadio =>
      'The radio is not connected now. Shown is what it said last; changes are not possible.';

  @override
  String get radioUnknownRadio =>
      'Nothing is known of this radio yet. Connect it once.';

  @override
  String get clockPhone => 'Phone\'s clock';

  @override
  String get clockSyncConfirmRadio =>
      'Set the radio\'s clock from the phone\'s? It only goes forward: a radio that is ahead stays ahead.';

  @override
  String get clockOutcomeSetRadio => 'Clock set from the phone';

  @override
  String get clockOutcomeAheadRadio =>
      'The radio is ahead of the phone: nothing was changed, as the firmware cannot go back. A reboot usually does not help either.';

  @override
  String get clockAutoHint =>
      'The app keeps the radio\'s clock right by itself: at every connection and once an hour.';

  @override
  String get errPhoneClock =>
      'The phone\'s own clock looks wrong. Set it first.';

  @override
  String get rebootConfirmRadio =>
      'Reboot the radio?\n\nIt drops off the mesh for a few seconds while it restarts. Messages sent to you meanwhile may be lost. The app reconnects on its own.';

  @override
  String get paramsRepeatHintRadio =>
      'With client repeat on, the firmware takes only its repeat frequencies. This app cannot switch repeat off yet.';

  @override
  String get pinTitle => 'Bluetooth PIN';

  @override
  String get pinOwn => 'Your own';

  @override
  String get pinRadios => 'The radio\'s';

  @override
  String get pinHint =>
      'Six digits. The new PIN counts after a reboot of the radio, for phones paired from then on. A radio without Bluetooth has no use for it.';

  @override
  String get pinInvalid => 'Six digits, not starting with 0';

  @override
  String get pinUseRadios => 'Use the radio\'s';

  @override
  String get pinSaved => 'Saved. It counts after a reboot of the radio.';

  @override
  String get contactMute => 'Mute';

  @override
  String get contactUnmute => 'Unmute';

  @override
  String get contactMuted =>
      'Muted: no alerts, unread messages are still counted.';

  @override
  String get contactUnmuted => 'Alerts are on again.';

  @override
  String get notifyProfilesIntroRadio =>
      'A profile lets a busy channel alert only for some messages: ones that mention this radio, contain a word, or come from a sender. Profiles are kept on this phone and shared by all its radios; pick one for a channel on its page. The colour of the unread count follows it too.';

  @override
  String notifyProfilesTooManyRadio(int max) {
    return 'The app keeps at most $max profiles.';
  }

  @override
  String get notifyProfileDeleteBodyRadio =>
      'The profile is deleted for all radios of this phone. Channels that use it alert for every message again.';

  @override
  String get analyzerDeleteBodyRadio =>
      'The analyzer is removed for all radios of this phone.';

  @override
  String get searchInvalidRadio => 'Type at least one letter or digit.';

  @override
  String get notifyProfileUnknownRulesRadio =>
      'Has rules this version of the app does not know. Update the app to edit it.';

  @override
  String get libraryTitle => 'Settings from a server';

  @override
  String get librarySubtitle =>
      'Analyzers, notification profiles, regions and MQTT brokers of a paired server; copying channels and contacts';

  @override
  String get libraryIntro =>
      'Analyzers, notification profiles and MQTT brokers are shared by all radios of this phone. They can be your own, or a copy of a paired server\'s, refreshed when that server can be reached. Nothing is sent to the server.';

  @override
  String get libraryRegions => 'Regions';

  @override
  String get libraryOwn => 'Own';

  @override
  String get libraryOwnHint => 'Changed on this phone';

  @override
  String libraryFrom(String server) {
    return 'From $server';
  }

  @override
  String get libraryFromHint => 'Changed on the server, only read here';

  @override
  String libraryAsOf(String when) {
    return 'As of $when';
  }

  @override
  String get libraryReadOnly =>
      'Comes from a server: change it there, or switch to your own.';

  @override
  String get libraryRefresh => 'Refresh now';

  @override
  String get libraryReplaceTitle => 'Replace your own list?';

  @override
  String libraryReplaceAnalyzers(String server) {
    return 'The analyzers on this phone are replaced with those of $server.';
  }

  @override
  String libraryReplaceProfiles(String server) {
    return 'The profiles on this phone are replaced with those of $server. Channels that use one of yours alert for every message again, until you pick another.';
  }

  @override
  String get libraryReplaceOk => 'Replace';

  @override
  String get libraryNoServer => 'There is no paired server to read from now.';

  @override
  String get copyTitle => 'Copy to this radio';

  @override
  String get copySubtitle => 'Channels and contacts from a server, once';

  @override
  String get copyServer => 'Server';

  @override
  String copyIntro(String server) {
    return 'Copies from $server what you choose. It is done once: later changes on the server do not come along. Nothing is changed on the server or removed from the radio.';
  }

  @override
  String get copyChannels => 'Channels';

  @override
  String get copyOwnerOnly =>
      'Only an owner of the server can copy its channels.';

  @override
  String get copyNoChannels => 'The radio has every channel of this server.';

  @override
  String get copyContacts => 'Contacts';

  @override
  String get copyContactsHint => 'With their saved paths.';

  @override
  String get copyPathsOnly =>
      'On the radio already: only the saved paths are copied';

  @override
  String copyStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy ($count)',
      zero: 'Copy',
    );
    return '$_temp0';
  }

  @override
  String copyProgress(int done, int total) {
    return 'Copying: $done of $total';
  }

  @override
  String get copyStop => 'Stop';

  @override
  String copyDone(int done, int total) {
    return 'Copied $done of $total';
  }

  @override
  String get copyNotTried => 'Not copied';

  @override
  String get copyAgain => 'Copy more';

  @override
  String get libraryRefreshed => 'Refreshed';

  @override
  String get libraryStale =>
      'Not everything could be refreshed: the server did not answer or refused. The last copy stays.';

  @override
  String get libraryNotAsked =>
      'This server needs pairing again; the copy is not refreshed.';

  @override
  String copyPartly(String reason) {
    return 'The contact is on the radio, but not every path was copied: $reason';
  }

  @override
  String get notifyProfilesSubtitle => 'Which messages of a channel alert';

  @override
  String get regionsSubtitle => 'Where a channel\'s messages are passed on';

  @override
  String get regionsIntro =>
      'Regions a channel\'s messages can be sent into: only repeaters that allow the region pass them on. Pick one for a channel on its page, the radio\'s default on \"My radio\".';

  @override
  String regionUsedBy(String channels) {
    return 'Used by $channels';
  }

  @override
  String get regionFromServer => 'From the server';

  @override
  String regionDeleteTitle(String name) {
    return 'Delete region $name?';
  }

  @override
  String get regionDeleteBody =>
      'It goes off this radio\'s list. Stored messages keep its name.';

  @override
  String regionDeleted(String name) {
    return '$name deleted.';
  }

  @override
  String get errRegionInUse =>
      'A channel uses this region. Choose another one for the channel first.';

  @override
  String get errRegionDefault =>
      'This is the radio\'s default region. Choose another default on \"My radio\" first.';

  @override
  String get errRegionFromServer =>
      'This region comes from the server and would be added again. Switch to your own list first.';

  @override
  String get libraryRegionsNote =>
      'New regions of the server are added by themselves. You can add your own too.';

  @override
  String get librarySourceChange => 'Change source';

  @override
  String get libraryMakeOwn => 'Switch to own';

  @override
  String get libraryNowOwn => 'The list is your own now.';

  @override
  String get observerIntroRadio =>
      'Publishes every packet the radio hears to public packet analyzers, or to an MQTT broker of your own, as long as the phone is connected to the radio. Off by default.';

  @override
  String get observerInfoRadio =>
      'What becomes public: every packet your radio hears, its name and key, model, firmware and radio settings, the version of this app and the location code. The repeaters on the way of the packets tell roughly where the radio was, and when.\n\nPackets over 173 bytes are missing, because the radio does not report them to the phone.\n\nWith mobile data expect about 10 MB a day for each broker; on a busy mesh more.';

  @override
  String get observerPresetTokenRadio =>
      'No login or password: the broker accepts a token the radio signs with its own key.';

  @override
  String get observerBrokerDeleteRadio =>
      'All radios of this phone stop publishing to it.';

  @override
  String get observerRadioAway => 'the radio is not connected';

  @override
  String get observerNoBrokers => 'no broker is switched on';

  @override
  String get observerNeedsIata => 'A location code (IATA) is needed.';

  @override
  String get observerCannotSign =>
      'The firmware of the radio cannot sign the login.';

  @override
  String get observerSignFailed =>
      'The radio did not sign the login. Tried again in a few minutes.';

  @override
  String get observerRefused =>
      'The broker refused the login. Tried again every 10 minutes.';

  @override
  String get observerUnreachable => 'The broker cannot be reached.';

  @override
  String get observerLost => 'The connection was lost.';

  @override
  String get observerNeedsPassword =>
      'The password is missing: it is never copied. Open the broker and type it.';

  @override
  String get observerUnknownPreset =>
      'This version of the app does not know this kind of broker.';

  @override
  String libraryReplaceBrokers(String server) {
    return 'The MQTT brokers on this phone, and their passwords, are replaced with the list of $server. It comes without passwords.';
  }

  @override
  String get libraryBrokersNote =>
      'The list is only read here. The switch counts for this radio alone, and passwords are typed on the phone.';

  @override
  String get observerWifiOnly => 'Only over Wi-Fi';

  @override
  String get observerWifiOnlyHint => 'Nothing is published over mobile data.';

  @override
  String get observerNoWifi => 'the phone is not on Wi-Fi';

  @override
  String get observerDuplicate => 'This broker is on the list already.';

  @override
  String get observerBrokerChanged =>
      'This broker has changed meanwhile. Go back, open it again and check its address.';

  @override
  String get errLoginRefused => 'The node refused the login.';

  @override
  String get loginNotSaved =>
      'Logged in. The password was not saved, as it may not be the right one.';

  @override
  String get logoutBodyRadio =>
      'The phone stops logging in again; the room may still send posts.';

  @override
  String get roomAutoLoginHintRadio =>
      'The phone logs in again when the radio was restarted, a post got no answer, or the room was silent for 12 hours.';

  @override
  String get roomMuteHintRadio => 'Posts do not alert.';

  @override
  String get roomPasswordForgetBodyRadio => 'The phone will no longer keep it.';

  @override
  String get roomPasswordHintRadio =>
      'Leave it empty if the room already knows your radio.';

  @override
  String get roomPasswordSavedRadio => 'Saved on this phone';

  @override
  String get roomPasswordSaveHintRadio =>
      'Kept on this phone for logins; it is not checked now.';

  @override
  String get roomStaleRadio =>
      'the room may have forgotten the login: log in again';

  @override
  String get savePasswordOnPhone => 'Save the password on this phone';

  @override
  String get useSavedPasswordRadio => 'Use the saved password';

  @override
  String get searchRooms => 'Search rooms';

  @override
  String get cleanupFiltersInfoRadio =>
      'Without filters every contact is shown, none ticked. With them a contact must match all. These are always left where they are: protected contacts, favourites, contacts with messages or with their own saved paths, repeaters of saved paths and those you have logged in to, and rooms you are logged in to. Blocked contacts are never deleted.';

  @override
  String get cleanupNotHeardInfoRadio =>
      'By when the radio last heard it. A contact without that date never matches.';

  @override
  String get cleanupWhereManual =>
      'Radio: contacts on the radio. They can be moved to the server\'s memory or deleted for good. Memory: contacts only the server knows. They can be put on the radio or forgotten. Both: only to delete.';

  @override
  String get cleanupWhereRadio =>
      'Radio: contacts on the radio. They can be moved to the phone or deleted for good. Phone: contacts only this phone knows. They can be put on the radio or forgotten. Both: only to delete.';

  @override
  String get cleanupScopePhone => 'Phone';

  @override
  String cleanupMoveTickedCache(int n) {
    return 'Move ticked to the memory ($n)';
  }

  @override
  String cleanupPushTicked(int n) {
    return 'Put ticked on the radio ($n)';
  }

  @override
  String cleanupConfirmTitleCache(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Move $n contacts to the memory?',
      one: 'Move 1 contact to the memory?',
    );
    return '$_temp0';
  }

  @override
  String cleanupConfirmTitlePush(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Put $n contacts on the radio?',
      one: 'Put 1 contact on the radio?',
    );
    return '$_temp0';
  }

  @override
  String get cleanupConfirmPush =>
      'Ignored ones among them will no longer be ignored.';

  @override
  String cleanupFreePlaces(int n) {
    return 'Free places on the radio: $n.';
  }

  @override
  String cleanupNoRoom(int n, int free) {
    return 'Not enough room on the radio: $free free, $n ticked.';
  }

  @override
  String get cleanupPush => 'Put on radio';

  @override
  String get cleanupConfirmForgetRadio =>
      'Off the radio, and this phone forgets them until the radio hears them again.';

  @override
  String get cleanupConfirmForgetPhone =>
      'This phone forgets them until the radio hears them again.';

  @override
  String cleanupDoneCache(int n) {
    return 'Moved to the memory: $n';
  }

  @override
  String cleanupDonePush(int n) {
    return 'Put on the radio: $n';
  }

  @override
  String cleanupFailedPush(int n) {
    return 'Not put on the radio: $n';
  }

  @override
  String cleanupProgressPush(int n, int total) {
    return 'Put on the radio: $n of $total';
  }

  @override
  String get cleanupMayLeavePush =>
      'You may leave this screen, but keep the app open until it is done.';

  @override
  String get cleanupMove => 'Move';

  @override
  String cleanupMoveTicked(int n) {
    return 'Move ticked to the phone ($n)';
  }

  @override
  String cleanupConfirmTitleRadio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Move $n contacts to the phone?',
      one: 'Move 1 contact to the phone?',
    );
    return '$_temp0';
  }

  @override
  String get cleanupConfirmRadio =>
      'They leave the radio and stay on this phone. While they are there, the radio cannot write to them or read their messages.';

  @override
  String cleanupProgressRadio(int n, int total) {
    return 'Moved $n of $total';
  }

  @override
  String cleanupFailedRadio(int n) {
    return 'Not moved: $n';
  }

  @override
  String get cleanupMayLeaveRadio =>
      'You may leave this screen, the phone goes on.';

  @override
  String cleanupDoneRadio(int n) {
    return 'Moved to the phone: $n';
  }

  @override
  String cleanupCancelledRadio(int n) {
    return 'Stopped. Moved before that: $n';
  }

  @override
  String get errNoPath =>
      'The path to it is not known, and it answers this only along one. Log in first, or set its path.';

  @override
  String get errAnswerOpen =>
      'Not sent: the answer to the last command may still come, and would be taken for that of this one. Try again in half a minute.';

  @override
  String get errRegionLoad =>
      'Not sent: after region load the repeater reads every later command as a line of the list.';

  @override
  String get errBadAnswer =>
      'It answered something this app does not understand.';

  @override
  String get repeatersNoneRadio => 'No repeater on the radio.';

  @override
  String get repeatersListedRadio => 'My repeaters';

  @override
  String get repeaterPasswordHintRadio =>
      'Admin or guest password, at most 15 characters. Empty: the role the repeater keeps for this radio, else a guest login when the guest password is the default blank one.';

  @override
  String repeaterClockBehindRadio(Object d) {
    return 'Its clock is $d behind.';
  }

  @override
  String get rsApplyPasswordWarningRadio =>
      'From now on you log in to this repeater with the new admin password. A password saved on this phone follows it.';

  @override
  String get rsApplyNameNoteRadio =>
      'Others, and this phone too, see the new name after the repeater\'s next advert.';

  @override
  String get rsSavedPasswordUpdatedRadio =>
      'The password saved on this phone is now the new one.';

  @override
  String get rsSavedPasswordNotStoredRadio =>
      'The password saved on this phone could not be changed. Log in with the new password and save it.';

  @override
  String get rsActClockSyncRadio => 'Set its clock by this phone';

  @override
  String get errFloodUnsure =>
      'No reply. The region may have been moved, and may let flood through now, which was denied before.';

  @override
  String get radioAdvanced => 'Advanced';

  @override
  String get ownConsoleHint => 'Commands for this radio itself';

  @override
  String ownConsoleIntro(String name) {
    return 'Commands go to your radio $name exactly as typed. Nothing goes on air. Tap a command to edit it again.';
  }

  @override
  String get ownConsoleSilent =>
      'Done. The radio does not answer this command.';

  @override
  String ownConsoleConfirmBody(String name) {
    return 'The phone may lose the radio after this command: it switches off, or leaves the Wi-Fi. To send it, type the radio\'s name: $name';
  }

  @override
  String get ownConsoleClearHistoryBody =>
      'The commands saved on this phone for this radio are removed. The console window stays.';

  @override
  String get wifiTitle => 'Wi-Fi of the radio';

  @override
  String get wifiHint => 'The network the radio joins';

  @override
  String get wifiNone => 'This radio, or its firmware, has no Wi-Fi.';

  @override
  String get wifiEnabled => 'Wi-Fi on';

  @override
  String get wifiNetwork => 'Network name (SSID)';

  @override
  String get wifiNetworkBad => '1 to 32 bytes';

  @override
  String get wifiPassword => 'Password';

  @override
  String get wifiPasswordKept =>
      'Empty: the password stays as it is. The app does not read it from the radio.';

  @override
  String get wifiPasswordNew => 'Another network needs its password.';

  @override
  String get wifiPasswordBad => '8 to 63 characters';

  @override
  String get wifiOpen => 'Network without a password';

  @override
  String wifiConnectedAs(String ip) {
    return 'Connected, address $ip';
  }

  @override
  String get wifiNotConnected => 'Not connected';

  @override
  String get wifiSaved => 'Saved. It counts after a reboot of the radio.';

  @override
  String get wifiLoseTitle => 'Change the Wi-Fi?';

  @override
  String get wifiLoseBody =>
      'The phone reaches this radio over Wi-Fi. If the new settings are wrong, it is out of reach after a reboot, until you connect over Bluetooth or USB.';

  @override
  String get identityTitle => 'Identity key';

  @override
  String get identityHint => 'Copy it, or give the radio another one';

  @override
  String get identityExport => 'Show the private key';

  @override
  String get identityExportHint =>
      'A copy lets you bring this radio\'s identity back, also on other hardware.';

  @override
  String get identityExportConfirm =>
      'Whoever has this key can pose as you and read your direct messages. It cannot be revoked. Show it only where nobody else can see the screen.';

  @override
  String get identityShow => 'Show';

  @override
  String get identityCopyHint =>
      'Keep it in a password manager. What you copy may be read by other apps.';

  @override
  String get identityImport => 'Give the radio another key';

  @override
  String get identityImportHint =>
      'The radio becomes another node: with another key, and a new, empty entry in the app. The history so far stays under the old entry.';

  @override
  String get identityField => 'Private key (128 hex digits)';

  @override
  String get identityImportConfirm =>
      'The key the radio has now is overwritten. Without a copy it is gone for good, and your contacts will know the radio only by the new one.';

  @override
  String get identityImportButton => 'Overwrite the key';

  @override
  String get identitySame => 'The radio already has this key.';

  @override
  String identityChanged(String key) {
    return 'The radio has a new key: $key';
  }

  @override
  String get resetTitle => 'Factory reset';

  @override
  String get resetHint =>
      'Wipes the radio: settings, contacts, channels and the key';

  @override
  String resetBody(String name) {
    return 'Everything on the radio is wiped: settings, contacts, channels, waiting messages and the identity key. Without a copy of the key this identity is gone for good. The history on the phone stays.\n\nTo go on, type the radio\'s name: $name';
  }

  @override
  String get resetButton => 'Wipe';

  @override
  String get resetDoneTitle => 'The radio is wiped';

  @override
  String get resetDoneBody =>
      'It starts with a new key, so add it to the app again. A Bluetooth PIN of its own is gone too: enter the one on the radio\'s screen, or usually 123456 for a radio without one. If it does not connect over Bluetooth, first remove it from the paired devices in the phone\'s Bluetooth settings.';

  @override
  String get radioNameLabel => 'Radio name';

  @override
  String get errKeyDisabled =>
      'This radio\'s firmware does not give its key out or take another.';

  @override
  String get errInvalidKey => 'This is not a private key the radio can use.';

  @override
  String get packetsTitle => 'Live packet log';

  @override
  String get packetsSubtitle => 'Everything the radio hears, as it comes';

  @override
  String packetsHint(int max, int bytes) {
    return 'The last $max packets, kept only while this screen is open. Packets over $bytes bytes are missing: the radio does not report them.';
  }

  @override
  String get packetsWaiting =>
      'Listening. Packets show up here as the radio hears them.';

  @override
  String get packetsPause => 'Pause';

  @override
  String get packetsResume => 'Go on';

  @override
  String get packetsClear => 'Clear the list';

  @override
  String packetsBytes(int n) {
    return '$n B';
  }

  @override
  String packetsRegion(String name) {
    return 'region $name';
  }

  @override
  String get packetsRegionUnknown => 'unknown region';

  @override
  String get packetsFlood => 'flood';

  @override
  String get packetsDirect => 'direct';

  @override
  String packetsHops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hops',
      one: '1 hop',
      zero: 'no hops',
    );
    return '$_temp0';
  }

  @override
  String get packetsCut => 'incomplete';

  @override
  String get packetReq => 'Request';

  @override
  String get packetResponse => 'Response';

  @override
  String get packetText => 'Direct message';

  @override
  String get packetAck => 'Acknowledgement';

  @override
  String get packetAdvert => 'Advert';

  @override
  String get packetChannel => 'Channel message';

  @override
  String get packetChannelData => 'Channel data';

  @override
  String get packetAnonReq => 'Request without a login';

  @override
  String get packetPath => 'Path';

  @override
  String get packetTrace => 'Trace';

  @override
  String get packetMultipart => 'Part of a series';

  @override
  String get packetControl => 'Control';

  @override
  String get packetCustom => 'Custom';

  @override
  String get packetUnknown => 'Unreadable';

  @override
  String get resetUnsureTitle => 'The radio is probably wiped';

  @override
  String get resetUnsureBody =>
      'The radio took the command but has not come back, so this is not certain. If it connects again under this entry, it was not wiped. Otherwise add it to the app again: it has a new key. For Bluetooth, first remove it from the paired devices in the phone\'s Bluetooth settings, then enter the PIN on the radio\'s screen (without a screen usually 123456).';

  @override
  String get errNotWiped =>
      'The radio came back with its old key: it was not wiped.';

  @override
  String get errKeyUnsure =>
      'It is not certain whether the radio took the key. If this entry says that another radio answers, add the radio to the app again.';

  @override
  String get alertsOfferTitle => 'Alerts for new messages?';

  @override
  String get alertsOfferBody =>
      'The app can alert you while it is in the background. You can change this in Settings, and per channel.';

  @override
  String get alertsOfferBodyServers =>
      'The app can alert you while it is in the background: for this radio and for your servers. You can change this in Settings, and per channel.';

  @override
  String get alertsOfferNo => 'Not now';

  @override
  String get alertsOfferYes => 'Turn on';

  @override
  String toPhoneN(int n) {
    return 'To the phone ($n)';
  }

  @override
  String toRadioN(int n) {
    return 'To the radio ($n)';
  }

  @override
  String keptOnPhoneCount(int n) {
    return '$n kept on this phone only.';
  }

  @override
  String get takeTitle => 'Contacts of a server to the phone';

  @override
  String get takeSubtitle =>
      'All of them at once, for names and routes. Not onto the radio.';

  @override
  String takeIntro(String server) {
    return 'Keeps the contacts that $server knows, also the ignored ones, on this phone for this radio: names in chats, positions on the maps and routes. They do not go onto the radio. It is done once; do it again to get the new ones.';
  }

  @override
  String takeStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keep on the phone ($count)',
      zero: 'Keep on the phone',
    );
    return '$_temp0';
  }

  @override
  String takeDone(int added, int updated, int same) {
    return 'New: $added. Updated: $updated. There already: $same.';
  }

  @override
  String get newNodesTitle => 'New nodes';

  @override
  String get newNodesPhone => 'Keep them on the phone only';

  @override
  String get newNodesPhoneHint =>
      'New nodes go to the contacts of the phone: you see them in the list, on the map and in routes. They take no room on the radio.';

  @override
  String get newNodesAsk => 'Let them wait for my approval';

  @override
  String get newNodesAskHint =>
      'You decide on each of them: to the phone, to the radio, or reject.';

  @override
  String get newNodesRadio => 'Add them to the radio';

  @override
  String get newNodesRadioHint =>
      'The radio adds each node it hears, until its list is full.';

  @override
  String get newNodesFirstMessage =>
      'The radio can only read direct messages of its own contacts. Someone who is not on it cannot write to you first: the message is lost, and neither the radio nor the app says so. Put the people you want to hear from on the radio.';

  @override
  String get newNodesWhere =>
      'Whether the radio adds nodes by itself is stored in the radio and counts in other apps too. You can change this later: Contacts, Waiting for approval.';

  @override
  String get newNodesLeave => 'Leave as it is';

  @override
  String get manualApprovalHintRadio =>
      'The radio does not add new nodes by itself';

  @override
  String get autoIgnoreRadio => 'New nodes on the phone only';

  @override
  String get consoleOtaTitle => 'Start the firmware update?';

  @override
  String consoleOtaBody(String name) {
    return '$name goes on working and waits for new firmware, over a Wi-Fi network of its own (MeshCore-OTA) or over Bluetooth, depending on the board. You have to be near it to upload the file. A restart of the repeater ends the waiting.';
  }

  @override
  String get consoleOtaStart => 'Start';

  @override
  String get confirmNameLenient =>
      'Letters and digits are enough. Case, symbols and emoji do not count.';

  @override
  String get consoleTempRadioTitle => 'Change the radio settings for a while?';

  @override
  String consoleTempRadioBody(String name) {
    return '$name switches to these radio settings and cannot be reached with yours until the time you gave in minutes is over. Then it goes back by itself.';
  }

  @override
  String get consoleClockRebootTitle => 'Reset the clock and restart?';

  @override
  String consoleClockRebootBody(String name) {
    return '$name sets its clock back to 15 May 2024 and restarts. It does not answer this command. Set its clock afterwards, or other nodes may ignore its adverts.';
  }

  @override
  String get consoleRiskTitle => 'Send this command?';

  @override
  String consoleRiskBody(String name) {
    return '$name may not come back from this command: it may switch off, become unreachable or get another key.';
  }
}
