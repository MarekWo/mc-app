import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
  ];

  /// No description provided for @imagePreviewsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Image previews in chats'**
  String get imagePreviewsSwitch;

  /// No description provided for @imagePreviewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows a picture under a link to an image (.jpg, .png, .gif, .webp). The picture is downloaded straight from the site in the link, so that site sees your phone\'s IP address, also for messages from other people. Off: only the link is shown.'**
  String get imagePreviewsSubtitle;

  /// No description provided for @imagePreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Image preview'**
  String get imagePreviewLabel;

  /// No description provided for @imageOpenBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get imageOpenBrowser;

  /// No description provided for @imageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the image.'**
  String get imageLoadFailed;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'mc-app'**
  String get appTitle;

  /// No description provided for @serversTitle.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get serversTitle;

  /// No description provided for @addServer.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get addServer;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @proxySection.
  ///
  /// In en, this message translates to:
  /// **'Reverse proxy login (HTTP Basic)'**
  String get proxySection;

  /// No description provided for @proxySectionHint.
  ///
  /// In en, this message translates to:
  /// **'Only if a proxy in front of the server asks for a user and password.'**
  String get proxySectionHint;

  /// No description provided for @proxyUser.
  ///
  /// In en, this message translates to:
  /// **'Proxy user'**
  String get proxyUser;

  /// No description provided for @proxyPassword.
  ///
  /// In en, this message translates to:
  /// **'Proxy password'**
  String get proxyPassword;

  /// No description provided for @pairingCode.
  ///
  /// In en, this message translates to:
  /// **'Pairing code'**
  String get pairingCode;

  /// No description provided for @deviceName.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get deviceName;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scanQr;

  /// No description provided for @pairButton.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pairButton;

  /// No description provided for @errInvalidAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter an http or https address, without a user name.'**
  String get errInvalidAddress;

  /// No description provided for @errEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the pairing code.'**
  String get errEnterCode;

  /// No description provided for @errProxyAuth.
  ///
  /// In en, this message translates to:
  /// **'The proxy in front of the server asks for a login. Enter the proxy user and password.'**
  String get errProxyAuth;

  /// No description provided for @errProxyAuthWrong.
  ///
  /// In en, this message translates to:
  /// **'The proxy refused this user or password.'**
  String get errProxyAuthWrong;

  /// No description provided for @errSetupRequired.
  ///
  /// In en, this message translates to:
  /// **'The server has no owner password yet. Finish its setup in the web UI first.'**
  String get errSetupRequired;

  /// No description provided for @errAppTooOld.
  ///
  /// In en, this message translates to:
  /// **'This server needs a newer mc-app. Update the app.'**
  String get errAppTooOld;

  /// No description provided for @errApiUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server speaks an API version this app does not know.'**
  String get errApiUnsupported;

  /// No description provided for @errPairingNotOffered.
  ///
  /// In en, this message translates to:
  /// **'This server does not offer pairing codes.'**
  String get errPairingNotOffered;

  /// No description provided for @demoTitle.
  ///
  /// In en, this message translates to:
  /// **'No server of your own?'**
  String get demoTitle;

  /// No description provided for @demoHint.
  ///
  /// In en, this message translates to:
  /// **'Try the public demo server as a guest: read the channels and write to them. Nothing to set up; your access is dropped after 14 days unused.'**
  String get demoHint;

  /// No description provided for @demoButton.
  ///
  /// In en, this message translates to:
  /// **'Try the demo'**
  String get demoButton;

  /// No description provided for @demoRejoinHint.
  ///
  /// In en, this message translates to:
  /// **'Your demo access was dropped (unused too long, or the demo was reset). Join again with one tap.'**
  String get demoRejoinHint;

  /// No description provided for @demoRejoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join the demo again'**
  String get demoRejoinButton;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'demo'**
  String get demoBadge;

  /// No description provided for @errDemoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not join the demo ({reason}).'**
  String errDemoFailed(String reason);

  /// No description provided for @errPairFailed.
  ///
  /// In en, this message translates to:
  /// **'Pairing failed ({reason}).'**
  String errPairFailed(String reason);

  /// No description provided for @errUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server ({reason}).'**
  String errUnreachable(String reason);

  /// No description provided for @errQrNotPairing.
  ///
  /// In en, this message translates to:
  /// **'This QR code is not an mc-server pairing code.'**
  String get errQrNotPairing;

  /// No description provided for @plainHttpWarning.
  ///
  /// In en, this message translates to:
  /// **'Plain HTTP: the token travels unencrypted. Use it only on your own network.'**
  String get plainHttpWarning;

  /// No description provided for @legacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Server update needed'**
  String get legacyTitle;

  /// No description provided for @legacyBody.
  ///
  /// In en, this message translates to:
  /// **'The server at {address} runs mc-webui {version}, which has no API for this app. Upgrade the server to 3.0 (steps: meshcore.marwoj.net/mc-app) or keep using the web interface in the browser.'**
  String legacyBody(String address, String version);

  /// No description provided for @noConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get noConversations;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved data'**
  String get statusOffline;

  /// No description provided for @statusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get statusConnecting;

  /// No description provided for @statusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get statusLive;

  /// No description provided for @statusRevoked.
  ///
  /// In en, this message translates to:
  /// **'This device was removed on the server. Pair it again.'**
  String get statusRevoked;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Last sync failed ({reason}).'**
  String syncFailed(String reason);

  /// No description provided for @messagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages stored yet.'**
  String get messagesEmpty;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @deliveryPending.
  ///
  /// In en, this message translates to:
  /// **'sending'**
  String get deliveryPending;

  /// No description provided for @deliveryDelivered.
  ///
  /// In en, this message translates to:
  /// **'delivered'**
  String get deliveryDelivered;

  /// No description provided for @deliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'failed'**
  String get deliveryFailed;

  /// No description provided for @hops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{direct} =1{1 hop} other{{count} hops}}'**
  String hops(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @notificationsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSwitch;

  /// No description provided for @notificationsSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts for new messages from your servers and the connected radio. To receive them from servers, the app keeps a connection in the background; Android shows a permanent notification meanwhile. The connection to a radio, with its notification, stays on even when this is off.'**
  String get notificationsSwitchSubtitle;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Android does not allow mc-app to show notifications. Allow them in the system settings.'**
  String get notificationPermissionDenied;

  /// No description provided for @batteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery optimisation'**
  String get batteryTitle;

  /// No description provided for @batteryExempt.
  ///
  /// In en, this message translates to:
  /// **'mc-app is not battery-optimised: alerts arrive at once.'**
  String get batteryExempt;

  /// No description provided for @batteryNotExempt.
  ///
  /// In en, this message translates to:
  /// **'mc-app is battery-optimised: on some phones (Samsung) alerts then arrive late, sometimes by an hour.'**
  String get batteryNotExempt;

  /// No description provided for @batteryExplain.
  ///
  /// In en, this message translates to:
  /// **'To get alerts at once, Android must let mc-app keep its connection while the phone sleeps. On the next screen show all apps, find mc-app and choose \"Don\'t optimise\" (Samsung: Apps, mc-app, Battery, Unrestricted).'**
  String get batteryExplain;

  /// No description provided for @batteryOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get batteryOpenSettings;

  /// No description provided for @batteryWarningBanner.
  ///
  /// In en, this message translates to:
  /// **'Alerts may come late: battery optimisation is on for mc-app.'**
  String get batteryWarningBanner;

  /// No description provided for @fix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fix;

  /// No description provided for @removeServer.
  ///
  /// In en, this message translates to:
  /// **'Remove server'**
  String get removeServer;

  /// No description provided for @removeServerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this phone? Its saved messages are deleted here. The device stays on the server\'s list until you revoke it there.'**
  String removeServerConfirm(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'viewer'**
  String get roleViewer;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'owner'**
  String get roleOwner;

  /// No description provided for @serviceStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get serviceStarting;

  /// No description provided for @serviceConnected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Connected to the server} other{Connected to {count} servers}}'**
  String serviceConnected(int count);

  /// No description provided for @serviceConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connected to {live} of {total}, reconnecting…'**
  String serviceConnecting(int live, int total);

  /// No description provided for @serviceNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'Waiting for network'**
  String get serviceNoNetwork;

  /// No description provided for @serviceNoServers.
  ///
  /// In en, this message translates to:
  /// **'No connection to keep'**
  String get serviceNoServers;

  /// No description provided for @channelMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get channelMessages;

  /// No description provided for @channelMessagesSilent.
  ///
  /// In en, this message translates to:
  /// **'Messages (silent)'**
  String get channelMessagesSilent;

  /// No description provided for @channelConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get channelConnection;

  /// No description provided for @channelConnectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Permanent notice while mc-app keeps a connection to your servers or to a radio'**
  String get channelConnectionDescription;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan pairing code'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code on the server\'s Devices screen.'**
  String get scanHint;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @unknownSender.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get unknownSender;

  /// No description provided for @composerHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get composerHint;

  /// No description provided for @unreadAlerts.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 unread notification} other{{n} unread notifications}}'**
  String unreadAlerts(int n);

  /// No description provided for @composerHintAs.
  ///
  /// In en, this message translates to:
  /// **'Writing as {name}'**
  String composerHintAs(String name);

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @byteCounter.
  ///
  /// In en, this message translates to:
  /// **'{used}/{max} bytes'**
  String byteCounter(int used, int max);

  /// No description provided for @byteCounterNoLimit.
  ///
  /// In en, this message translates to:
  /// **'{used} bytes'**
  String byteCounterNoLimit(int used);

  /// No description provided for @textTooLongChannel.
  ///
  /// In en, this message translates to:
  /// **'Too long: the radio cuts a channel message after {max} bytes (its name comes first).'**
  String textTooLongChannel(int max);

  /// No description provided for @textTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long: at most {max} bytes.'**
  String textTooLong(int max);

  /// No description provided for @outgoingSending.
  ///
  /// In en, this message translates to:
  /// **'sending…'**
  String get outgoingSending;

  /// No description provided for @outgoingStalled.
  ///
  /// In en, this message translates to:
  /// **'not confirmed yet, tap to retry'**
  String get outgoingStalled;

  /// No description provided for @outgoingUnknown.
  ///
  /// In en, this message translates to:
  /// **'may not have been sent ({reason}), tap'**
  String outgoingUnknown(String reason);

  /// No description provided for @outgoingFailed.
  ///
  /// In en, this message translates to:
  /// **'not sent ({reason}), tap'**
  String outgoingFailed(String reason);

  /// No description provided for @pushAndSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Put on the radio and send again'**
  String get pushAndSendAgain;

  /// No description provided for @outNotOnRadio.
  ///
  /// In en, this message translates to:
  /// **'the contact is not on the radio'**
  String get outNotOnRadio;

  /// No description provided for @dmNotOnRadioHint.
  ///
  /// In en, this message translates to:
  /// **'This contact is not on the radio, so messages will not go out.'**
  String get dmNotOnRadioHint;

  /// No description provided for @outContactUnknown.
  ///
  /// In en, this message translates to:
  /// **'the server does not know this contact'**
  String get outContactUnknown;

  /// No description provided for @outChannelUnknown.
  ///
  /// In en, this message translates to:
  /// **'the server no longer has this channel'**
  String get outChannelUnknown;

  /// No description provided for @outNotConnected.
  ///
  /// In en, this message translates to:
  /// **'the server has no radio connected'**
  String get outNotConnected;

  /// No description provided for @outRadioTimeout.
  ///
  /// In en, this message translates to:
  /// **'the radio did not answer'**
  String get outRadioTimeout;

  /// No description provided for @outRadioRejected.
  ///
  /// In en, this message translates to:
  /// **'the radio refused it'**
  String get outRadioRejected;

  /// No description provided for @outScopeTimeout.
  ///
  /// In en, this message translates to:
  /// **'the radio did not take the region'**
  String get outScopeTimeout;

  /// No description provided for @outRadioChanged.
  ///
  /// In en, this message translates to:
  /// **'the server now drives another radio'**
  String get outRadioChanged;

  /// No description provided for @outLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'log in to this room first'**
  String get outLoginRequired;

  /// No description provided for @outReadOnly.
  ///
  /// In en, this message translates to:
  /// **'this room is read-only for you'**
  String get outReadOnly;

  /// No description provided for @outForbidden.
  ///
  /// In en, this message translates to:
  /// **'this device may not send here'**
  String get outForbidden;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @sendAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Send again?'**
  String get sendAgainTitle;

  /// No description provided for @sendAgainBody.
  ///
  /// In en, this message translates to:
  /// **'The radio did not confirm this message. It may have gone out already; sending again can deliver it twice.'**
  String get sendAgainBody;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Repeat on air'**
  String get resend;

  /// No description provided for @resendHint.
  ///
  /// In en, this message translates to:
  /// **'The same packet again, for repeaters that missed it.'**
  String get resendHint;

  /// No description provided for @resendDone.
  ///
  /// In en, this message translates to:
  /// **'Repeated.'**
  String get resendDone;

  /// No description provided for @resendFailed.
  ///
  /// In en, this message translates to:
  /// **'Not repeated ({reason}).'**
  String resendFailed(String reason);

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copied;

  /// No description provided for @olderFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load older messages ({reason}).'**
  String olderFailed(String reason);

  /// No description provided for @noOlder.
  ///
  /// In en, this message translates to:
  /// **'Beginning of the conversation.'**
  String get noOlder;

  /// No description provided for @unknownContact.
  ///
  /// In en, this message translates to:
  /// **'Unknown contact {prefix}'**
  String unknownContact(String prefix);

  /// No description provided for @echoes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{heard 1×} other{heard {count}×}}'**
  String echoes(int count);

  /// No description provided for @openWebUi.
  ///
  /// In en, this message translates to:
  /// **'Full web UI'**
  String get openWebUi;

  /// No description provided for @webUiOpenInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get webUiOpenInBrowser;

  /// No description provided for @webUiLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The page did not load ({reason}).'**
  String webUiLoadFailed(String reason);

  /// No description provided for @legacyOpenWebUi.
  ///
  /// In en, this message translates to:
  /// **'Open the web UI'**
  String get legacyOpenWebUi;

  /// No description provided for @legacySave.
  ///
  /// In en, this message translates to:
  /// **'Keep this server in the list (web UI only)'**
  String get legacySave;

  /// No description provided for @legacyServerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'web UI only (server {version})'**
  String legacyServerSubtitle(String version);

  /// No description provided for @wrapperImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Servers from the previous app'**
  String get wrapperImportTitle;

  /// No description provided for @wrapperImportBody.
  ///
  /// In en, this message translates to:
  /// **'mc-webui (the earlier version of this app) had these addresses saved. Tap one to pair this phone with it; you need a pairing code from the server\'s web UI (Devices).'**
  String get wrapperImportBody;

  /// No description provided for @wrapperImportDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get wrapperImportDismiss;

  /// No description provided for @wrapperImportProxy.
  ///
  /// In en, this message translates to:
  /// **'proxy login saved'**
  String get wrapperImportProxy;

  /// No description provided for @diagnosticLog.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic log'**
  String get diagnosticLog;

  /// No description provided for @diagnosticLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Writes connection events (no message texts, no passwords) to {path}'**
  String diagnosticLogSubtitle(String path);

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {reason}'**
  String actionFailed(String reason);

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addByKey.
  ///
  /// In en, this message translates to:
  /// **'Add by key'**
  String get addByKey;

  /// No description provided for @addByLink.
  ///
  /// In en, this message translates to:
  /// **'Add from a link'**
  String get addByLink;

  /// No description provided for @addByQr.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get addByQr;

  /// No description provided for @addContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Add this contact?'**
  String get addContactTitle;

  /// No description provided for @addSavedPath.
  ///
  /// In en, this message translates to:
  /// **'Save a path'**
  String get addSavedPath;

  /// No description provided for @addToCacheOnly.
  ///
  /// In en, this message translates to:
  /// **'Only in the server\'s cache'**
  String get addToCacheOnly;

  /// No description provided for @addToCacheOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Known to the server, not put on the radio'**
  String get addToCacheOnlyHint;

  /// No description provided for @advertAgo.
  ///
  /// In en, this message translates to:
  /// **'advert {when}'**
  String advertAgo(String when);

  /// No description provided for @advertSent.
  ///
  /// In en, this message translates to:
  /// **'Advert sent to neighbours'**
  String get advertSent;

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{n} d ago'**
  String agoDays(int n);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String agoHours(int n);

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String agoMinutes(int n);

  /// No description provided for @agoNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get agoNow;

  /// No description provided for @applyPath.
  ///
  /// In en, this message translates to:
  /// **'Use on the radio'**
  String get applyPath;

  /// No description provided for @approveN.
  ///
  /// In en, this message translates to:
  /// **'Approve ({n})'**
  String approveN(int n);

  /// No description provided for @approveProblems.
  ///
  /// In en, this message translates to:
  /// **'Not added: {reasons}'**
  String approveProblems(String reasons);

  /// No description provided for @approvedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} added to the radio.'**
  String approvedCount(int n);

  /// No description provided for @autoAddAuto.
  ///
  /// In en, this message translates to:
  /// **'New contacts are added automatically'**
  String get autoAddAuto;

  /// No description provided for @autoAddManual.
  ///
  /// In en, this message translates to:
  /// **'New contacts wait for approval'**
  String get autoAddManual;

  /// No description provided for @autoAddTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to read from the radio'**
  String get autoAddTap;

  /// No description provided for @autoAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding new contacts'**
  String get autoAddTitle;

  /// No description provided for @autoAddTypes.
  ///
  /// In en, this message translates to:
  /// **'Types added automatically'**
  String get autoAddTypes;

  /// No description provided for @autoAddUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s firmware has no per-type rules.'**
  String get autoAddUnsupported;

  /// No description provided for @autoIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore adverts of unknown nodes'**
  String get autoIgnore;

  /// No description provided for @autoIgnoreHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing waits for approval; new nodes are marked ignored'**
  String get autoIgnoreHint;

  /// No description provided for @blockContact.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockContact;

  /// No description provided for @blockContactHint.
  ///
  /// In en, this message translates to:
  /// **'Its messages are hidden'**
  String get blockContactHint;

  /// No description provided for @contactAdded.
  ///
  /// In en, this message translates to:
  /// **'Contact added'**
  String get contactAdded;

  /// No description provided for @contactDeleted.
  ///
  /// In en, this message translates to:
  /// **'Contact removed'**
  String get contactDeleted;

  /// No description provided for @contactGone.
  ///
  /// In en, this message translates to:
  /// **'This contact is not known (any more).'**
  String get contactGone;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get contactType;

  /// No description provided for @contactsCount.
  ///
  /// In en, this message translates to:
  /// **'{shown} shown · {onRadio} on the radio'**
  String contactsCount(int shown, int onRadio);

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @currentPath.
  ///
  /// In en, this message translates to:
  /// **'Path on the radio'**
  String get currentPath;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Remove…'**
  String get deleteContact;

  /// No description provided for @deleteContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String deleteContactTitle(String name);

  /// No description provided for @deleteEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Forget it everywhere'**
  String get deleteEverywhere;

  /// No description provided for @deleteFromRadio.
  ///
  /// In en, this message translates to:
  /// **'Off the radio (keep in the cache)'**
  String get deleteFromRadio;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance from the radio'**
  String get distance;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @errBadKey.
  ///
  /// In en, this message translates to:
  /// **'64 hex characters'**
  String get errBadKey;

  /// No description provided for @errBadPath.
  ///
  /// In en, this message translates to:
  /// **'Not a path of this hash size'**
  String get errBadPath;

  /// No description provided for @errContactExists.
  ///
  /// In en, this message translates to:
  /// **'Already known'**
  String get errContactExists;

  /// No description provided for @errContactHidden.
  ///
  /// In en, this message translates to:
  /// **'It is ignored or blocked'**
  String get errContactHidden;

  /// No description provided for @errContactsFull.
  ///
  /// In en, this message translates to:
  /// **'The radio has no room for more contacts'**
  String get errContactsFull;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can do this'**
  String get errForbidden;

  /// No description provided for @errNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most 31 bytes'**
  String get errNameTooLong;

  /// No description provided for @errNotAContact.
  ///
  /// In en, this message translates to:
  /// **'This is not a MeshCore contact.'**
  String get errNotAContact;

  /// No description provided for @errNotConnected.
  ///
  /// In en, this message translates to:
  /// **'The server has no radio connected'**
  String get errNotConnected;

  /// No description provided for @errNotOnDevice.
  ///
  /// In en, this message translates to:
  /// **'It is not on the radio'**
  String get errNotOnDevice;

  /// No description provided for @errOffline.
  ///
  /// In en, this message translates to:
  /// **'The server cannot be reached'**
  String get errOffline;

  /// No description provided for @errOwnKey.
  ///
  /// In en, this message translates to:
  /// **'That is the radio itself'**
  String get errOwnKey;

  /// No description provided for @errOwnUnknown.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s key is not known yet'**
  String get errOwnUnknown;

  /// No description provided for @errProtected.
  ///
  /// In en, this message translates to:
  /// **'It is protected'**
  String get errProtected;

  /// No description provided for @errRadioBusy.
  ///
  /// In en, this message translates to:
  /// **'The radio is busy, try again'**
  String get errRadioBusy;

  /// No description provided for @errRadioChanged.
  ///
  /// In en, this message translates to:
  /// **'The server now drives another radio'**
  String get errRadioChanged;

  /// No description provided for @errRadioTimeout.
  ///
  /// In en, this message translates to:
  /// **'The radio did not answer'**
  String get errRadioTimeout;

  /// No description provided for @favourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get favourite;

  /// No description provided for @filterCache.
  ///
  /// In en, this message translates to:
  /// **'Cache only'**
  String get filterCache;

  /// No description provided for @filterFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get filterFavourites;

  /// No description provided for @filterOnRadio.
  ///
  /// In en, this message translates to:
  /// **'On the radio'**
  String get filterOnRadio;

  /// No description provided for @firstSeen.
  ///
  /// In en, this message translates to:
  /// **'First seen'**
  String get firstSeen;

  /// No description provided for @hashSize.
  ///
  /// In en, this message translates to:
  /// **'Path hash size'**
  String get hashSize;

  /// No description provided for @hashSizeBytes.
  ///
  /// In en, this message translates to:
  /// **'{n} B'**
  String hashSizeBytes(int n);

  /// No description provided for @hopLimit.
  ///
  /// In en, this message translates to:
  /// **'Hop limit'**
  String get hopLimit;

  /// No description provided for @hopLimitDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct only'**
  String get hopLimitDirect;

  /// No description provided for @hopLimitN.
  ///
  /// In en, this message translates to:
  /// **'Up to {n}'**
  String hopLimitN(int n);

  /// No description provided for @hopLimitNone.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get hopLimitNone;

  /// No description provided for @ignoreContact.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get ignoreContact;

  /// No description provided for @ignoreContactHint.
  ///
  /// In en, this message translates to:
  /// **'Never waits for approval again'**
  String get ignoreContactHint;

  /// No description provided for @keepPath.
  ///
  /// In en, this message translates to:
  /// **'Keep path'**
  String get keepPath;

  /// No description provided for @keepPathInfo.
  ///
  /// In en, this message translates to:
  /// **'When a direct message gets no confirmation, the retries use the path on the radio and the saved paths, but never reset the path and never switch to flood. When the radio has no path for this contact, the first sends go by flood anyway, even with saved paths.'**
  String get keepPathInfo;

  /// No description provided for @keepPathHint.
  ///
  /// In en, this message translates to:
  /// **'DM retries keep this path (no flood)'**
  String get keepPathHint;

  /// No description provided for @lastAdvert.
  ///
  /// In en, this message translates to:
  /// **'Last advert'**
  String get lastAdvert;

  /// No description provided for @lastHeard.
  ///
  /// In en, this message translates to:
  /// **'Last heard'**
  String get lastHeard;

  /// No description provided for @linkHint.
  ///
  /// In en, this message translates to:
  /// **'meshcore://contact/add?… or a public key'**
  String get linkHint;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'No permission for the location'**
  String get locationDenied;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The position is not available (is location on?)'**
  String get locationUnavailable;

  /// No description provided for @loggedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get loggedIn;

  /// No description provided for @loggedOut.
  ///
  /// In en, this message translates to:
  /// **'Logged out'**
  String get loggedOut;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in… (the room answers over the air)'**
  String get loggingIn;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @loginTimeout.
  ///
  /// In en, this message translates to:
  /// **'No answer: wrong password, or the room is out of reach'**
  String get loginTimeout;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to {name}'**
  String loginTitle(String name);

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutBody.
  ///
  /// In en, this message translates to:
  /// **'The radio stops logging in again; the room may still send posts.'**
  String get logoutBody;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of {name}?'**
  String logoutTitle(String name);

  /// No description provided for @makePrimary.
  ///
  /// In en, this message translates to:
  /// **'Make primary'**
  String get makePrimary;

  /// No description provided for @manualApproval.
  ///
  /// In en, this message translates to:
  /// **'Approve new contacts by hand'**
  String get manualApproval;

  /// No description provided for @manualApprovalHint.
  ///
  /// In en, this message translates to:
  /// **'New nodes wait in this list'**
  String get manualApprovalHint;

  /// No description provided for @mapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts with a position (for these filters).'**
  String get mapEmpty;

  /// No description provided for @maybeDone.
  ///
  /// In en, this message translates to:
  /// **'It may have been done anyway.'**
  String get maybeDone;

  /// No description provided for @moveToCache.
  ///
  /// In en, this message translates to:
  /// **'Take off the radio'**
  String get moveToCache;

  /// No description provided for @movedToCache.
  ///
  /// In en, this message translates to:
  /// **'Taken off the radio (kept in the cache)'**
  String get movedToCache;

  /// No description provided for @myContact.
  ///
  /// In en, this message translates to:
  /// **'My contact (QR)'**
  String get myContact;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My position'**
  String get myLocation;

  /// No description provided for @neverHeard.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get neverHeard;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @noContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts.'**
  String get noContacts;

  /// No description provided for @noPending.
  ///
  /// In en, this message translates to:
  /// **'Nobody is waiting.'**
  String get noPending;

  /// No description provided for @noPosition.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get noPosition;

  /// No description provided for @noRooms.
  ///
  /// In en, this message translates to:
  /// **'No room servers on the radio.'**
  String get noRooms;

  /// No description provided for @noSavedPaths.
  ///
  /// In en, this message translates to:
  /// **'No saved paths.'**
  String get noSavedPaths;

  /// No description provided for @openChat.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get openChat;

  /// No description provided for @overwriteOldest.
  ///
  /// In en, this message translates to:
  /// **'Replace the oldest when full'**
  String get overwriteOldest;

  /// No description provided for @overwriteOldestHint.
  ///
  /// In en, this message translates to:
  /// **'Favourites are kept'**
  String get overwriteOldestHint;

  /// No description provided for @ownRadio.
  ///
  /// In en, this message translates to:
  /// **'Own radio'**
  String get ownRadio;

  /// No description provided for @path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get path;

  /// No description provided for @pathDirect.
  ///
  /// In en, this message translates to:
  /// **'direct'**
  String get pathDirect;

  /// No description provided for @pathFlood.
  ///
  /// In en, this message translates to:
  /// **'flood'**
  String get pathFlood;

  /// No description provided for @pathHops.
  ///
  /// In en, this message translates to:
  /// **'{n} hops: {path}'**
  String pathHops(int n, String path);

  /// No description provided for @pathHops2.
  ///
  /// In en, this message translates to:
  /// **'Hops (hex, e.g. a1,b2)'**
  String get pathHops2;

  /// No description provided for @pathInputHint.
  ///
  /// In en, this message translates to:
  /// **'Empty: direct'**
  String get pathInputHint;

  /// No description provided for @pathMaxHops.
  ///
  /// In en, this message translates to:
  /// **'At most {n} hops at this hash size'**
  String pathMaxHops(int n);

  /// No description provided for @pathLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get pathLabel;

  /// No description provided for @pathNotOnRadio.
  ///
  /// In en, this message translates to:
  /// **'not on the radio'**
  String get pathNotOnRadio;

  /// No description provided for @pathReset.
  ///
  /// In en, this message translates to:
  /// **'Back to flood'**
  String get pathReset;

  /// No description provided for @pathSaved.
  ///
  /// In en, this message translates to:
  /// **'Path saved'**
  String get pathSaved;

  /// No description provided for @pathSet.
  ///
  /// In en, this message translates to:
  /// **'Path set on the radio'**
  String get pathSet;

  /// No description provided for @paths.
  ///
  /// In en, this message translates to:
  /// **'Paths'**
  String get paths;

  /// No description provided for @pathsOf.
  ///
  /// In en, this message translates to:
  /// **'Paths: {name}'**
  String pathsOf(String name);

  /// No description provided for @pendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get pendingTitle;

  /// No description provided for @pickServer.
  ///
  /// In en, this message translates to:
  /// **'Add on which server?'**
  String get pickServer;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position;

  /// No description provided for @primaryPath.
  ///
  /// In en, this message translates to:
  /// **'Primary (restored after retries)'**
  String get primaryPath;

  /// No description provided for @protectContact.
  ///
  /// In en, this message translates to:
  /// **'Protect'**
  String get protectContact;

  /// No description provided for @protectContactHint.
  ///
  /// In en, this message translates to:
  /// **'Never removed, ignored or blocked'**
  String get protectContactHint;

  /// No description provided for @publicKey.
  ///
  /// In en, this message translates to:
  /// **'Public key'**
  String get publicKey;

  /// No description provided for @publicKeyHint.
  ///
  /// In en, this message translates to:
  /// **'64 hex characters'**
  String get publicKeyHint;

  /// No description provided for @pushToRadio.
  ///
  /// In en, this message translates to:
  /// **'Put on the radio'**
  String get pushToRadio;

  /// No description provided for @pushedToRadio.
  ///
  /// In en, this message translates to:
  /// **'Put on the radio'**
  String get pushedToRadio;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrCode;

  /// No description provided for @rejectN.
  ///
  /// In en, this message translates to:
  /// **'Reject ({n})'**
  String rejectN(int n);

  /// No description provided for @rejectedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} rejected'**
  String rejectedCount(int n);

  /// No description provided for @resetPath.
  ///
  /// In en, this message translates to:
  /// **'Reset to flood'**
  String get resetPath;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'admin'**
  String get roleAdmin;

  /// No description provided for @roleGuest.
  ///
  /// In en, this message translates to:
  /// **'guest (cannot post)'**
  String get roleGuest;

  /// No description provided for @roleReadOnly.
  ///
  /// In en, this message translates to:
  /// **'read only'**
  String get roleReadOnly;

  /// No description provided for @roleReadWrite.
  ///
  /// In en, this message translates to:
  /// **'read and write'**
  String get roleReadWrite;

  /// No description provided for @roomHeard.
  ///
  /// In en, this message translates to:
  /// **'heard {when}'**
  String roomHeard(String when);

  /// No description provided for @roomLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged in: {role}'**
  String roomLoggedIn(String role);

  /// No description provided for @roomLoginToPost.
  ///
  /// In en, this message translates to:
  /// **'Log in to this room to post.'**
  String get roomLoginToPost;

  /// No description provided for @roomNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get roomNotLoggedIn;

  /// No description provided for @roomPassword.
  ///
  /// In en, this message translates to:
  /// **'Room password'**
  String get roomPassword;

  /// No description provided for @roomPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Sent to your server only, never stored on the phone'**
  String get roomPasswordHint;

  /// No description provided for @roomStale.
  ///
  /// In en, this message translates to:
  /// **'the radio reconnected: log in again'**
  String get roomStale;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveCurrentPath.
  ///
  /// In en, this message translates to:
  /// **'Save this path'**
  String get saveCurrentPath;

  /// No description provided for @savePasswordOnServer.
  ///
  /// In en, this message translates to:
  /// **'Save the password on the server (auto re-login)'**
  String get savePasswordOnServer;

  /// No description provided for @savedFromCurrent.
  ///
  /// In en, this message translates to:
  /// **'saved from the radio'**
  String get savedFromCurrent;

  /// No description provided for @savedPaths.
  ///
  /// In en, this message translates to:
  /// **'Saved paths'**
  String get savedPaths;

  /// No description provided for @savedPathsHint.
  ///
  /// In en, this message translates to:
  /// **'DM retries rotate through them'**
  String get savedPathsHint;

  /// No description provided for @scanContactHint.
  ///
  /// In en, this message translates to:
  /// **'Point at a MeshCore contact QR code'**
  String get scanContactHint;

  /// No description provided for @searchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search contacts'**
  String get searchContacts;

  /// No description provided for @searchMap.
  ///
  /// In en, this message translates to:
  /// **'Search on the map'**
  String get searchMap;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get selectAll;

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get selectNone;

  /// No description provided for @setPath.
  ///
  /// In en, this message translates to:
  /// **'Set path'**
  String get setPath;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareAdvert.
  ///
  /// In en, this message translates to:
  /// **'Send its advert to neighbours'**
  String get shareAdvert;

  /// No description provided for @showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get showOnMap;

  /// No description provided for @signedAdvert.
  ///
  /// In en, this message translates to:
  /// **'Signed advert'**
  String get signedAdvert;

  /// No description provided for @signedAdvertHint.
  ///
  /// In en, this message translates to:
  /// **'The server checks its signature'**
  String get signedAdvertHint;

  /// No description provided for @storedInCache.
  ///
  /// In en, this message translates to:
  /// **'only in the server\'s cache'**
  String get storedInCache;

  /// No description provided for @storedOnRadio.
  ///
  /// In en, this message translates to:
  /// **'on the radio'**
  String get storedOnRadio;

  /// No description provided for @storedWhere.
  ///
  /// In en, this message translates to:
  /// **'Stored'**
  String get storedWhere;

  /// No description provided for @tabChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get tabChats;

  /// No description provided for @tabContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get tabContacts;

  /// No description provided for @tabMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tabMap;

  /// No description provided for @tabRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get tabRooms;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @batteryScaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio battery in percent'**
  String get batteryScaleTitle;

  /// No description provided for @batteryScaleLinear.
  ///
  /// In en, this message translates to:
  /// **'Linear'**
  String get batteryScaleLinear;

  /// No description provided for @batteryScaleCurve.
  ///
  /// In en, this message translates to:
  /// **'Discharge curve'**
  String get batteryScaleCurve;

  /// No description provided for @batteryScaleHint.
  ///
  /// In en, this message translates to:
  /// **'How the battery percentage over the chats is worked out from the voltage. Linear: 3.0 V is 0% and 4.2 V is 100%, close to what the MeshCore app shows. Discharge curve: closer to the charge that is left in a lithium battery, so it reads lower in the middle. The warning colours are the same in both.'**
  String get batteryScaleHint;

  /// No description provided for @batteryUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Radio battery: tap to switch between percent and volts'**
  String get batteryUnitHint;

  /// No description provided for @mapFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s position on maps'**
  String get mapFromPhone;

  /// No description provided for @mapFromPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'The maps show you where the phone is, not at the position stored in the radio. The phone\'s position is read only while a map is on the screen; it is not saved, sent or written to the radio. Switch it off for a radio that stays in one place. Without the location permission or a position the maps use the radio\'s.'**
  String get mapFromPhoneHint;

  /// No description provided for @routeMapOwnPhone.
  ///
  /// In en, this message translates to:
  /// **'The blue dot is where the phone is now, not where the message was received.'**
  String get routeMapOwnPhone;

  /// No description provided for @routeMapOwnNow.
  ///
  /// In en, this message translates to:
  /// **'The blue dot is where you are now. This message is older and may have been received or sent elsewhere, so the line to you is dashed.'**
  String get routeMapOwnNow;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @typeChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get typeChat;

  /// No description provided for @typeRepeater.
  ///
  /// In en, this message translates to:
  /// **'Repeater'**
  String get typeRepeater;

  /// No description provided for @typeRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get typeRoom;

  /// No description provided for @typeSensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get typeSensor;

  /// No description provided for @typeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get typeUnknown;

  /// No description provided for @unfavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get unfavourite;

  /// No description provided for @useSavedPassword.
  ///
  /// In en, this message translates to:
  /// **'Use the password saved on the server'**
  String get useSavedPassword;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterTitle;

  /// No description provided for @filterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filterClear;

  /// No description provided for @filterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAllTypes;

  /// No description provided for @filterAllPlaces.
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get filterAllPlaces;

  /// No description provided for @clockAhead.
  ///
  /// In en, this message translates to:
  /// **'node clock ahead'**
  String get clockAhead;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @unreadDivider.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get unreadDivider;

  /// No description provided for @msgReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get msgReply;

  /// No description provided for @msgQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get msgQuote;

  /// No description provided for @msgEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit and send again'**
  String get msgEdit;

  /// No description provided for @msgEditHint.
  ///
  /// In en, this message translates to:
  /// **'Puts the text in the composer; sending makes a new message.'**
  String get msgEditHint;

  /// No description provided for @msgDetails.
  ///
  /// In en, this message translates to:
  /// **'Details and paths'**
  String get msgDetails;

  /// No description provided for @msgAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'Open in the analyzer'**
  String get msgAnalyzer;

  /// No description provided for @msgAnalyzerIn.
  ///
  /// In en, this message translates to:
  /// **'Open in {name}'**
  String msgAnalyzerIn(Object name);

  /// No description provided for @msgAnalyzerNone.
  ///
  /// In en, this message translates to:
  /// **'No analyzer is set on the server.'**
  String get msgAnalyzerNone;

  /// No description provided for @msgShowOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show the sender on the map'**
  String get msgShowOnMap;

  /// No description provided for @msgBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String msgBlock(Object name);

  /// No description provided for @msgBlockBody.
  ///
  /// In en, this message translates to:
  /// **'Messages from {name} will be hidden on every device of this server. Contacts > menu > Blocked lists them, with an unblock.'**
  String msgBlockBody(Object name);

  /// No description provided for @msgBlocked.
  ///
  /// In en, this message translates to:
  /// **'{name} blocked.'**
  String msgBlocked(Object name);

  /// No description provided for @msgIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore {name}'**
  String msgIgnore(Object name);

  /// No description provided for @msgIgnored.
  ///
  /// In en, this message translates to:
  /// **'{name} ignored.'**
  String msgIgnored(Object name);

  /// No description provided for @resendStaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat an old message?'**
  String get resendStaleTitle;

  /// No description provided for @resendStaleBody.
  ///
  /// In en, this message translates to:
  /// **'It was sent {age}. Repeaters no longer remember it, so it will reach everyone in the channel as a new message.'**
  String resendStaleBody(Object age);

  /// No description provided for @quoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get quoteTitle;

  /// No description provided for @quoteBody.
  ///
  /// In en, this message translates to:
  /// **'The message is longer than {bytes} bytes.'**
  String quoteBody(int bytes);

  /// No description provided for @quoteFull.
  ///
  /// In en, this message translates to:
  /// **'Whole message'**
  String get quoteFull;

  /// No description provided for @quoteShort.
  ///
  /// In en, this message translates to:
  /// **'Shortened'**
  String get quoteShort;

  /// No description provided for @quoteBytes.
  ///
  /// In en, this message translates to:
  /// **'Bytes'**
  String get quoteBytes;

  /// No description provided for @routeDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get routeDirect;

  /// No description provided for @routeDamaged.
  ///
  /// In en, this message translates to:
  /// **'Path damaged'**
  String get routeDamaged;

  /// No description provided for @routeDelivered.
  ///
  /// In en, this message translates to:
  /// **'decoded'**
  String get routeDelivered;

  /// No description provided for @routeCopied.
  ///
  /// In en, this message translates to:
  /// **'Route copied.'**
  String get routeCopied;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Message details'**
  String get detailsTitle;

  /// No description provided for @detailsSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get detailsSender;

  /// No description provided for @detailsTime.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get detailsTime;

  /// No description provided for @detailsSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get detailsSentAt;

  /// No description provided for @detailsSenderClock.
  ///
  /// In en, this message translates to:
  /// **'Sender\'s clock'**
  String get detailsSenderClock;

  /// No description provided for @detailsSnr.
  ///
  /// In en, this message translates to:
  /// **'SNR'**
  String get detailsSnr;

  /// No description provided for @detailsHops.
  ///
  /// In en, this message translates to:
  /// **'Hops'**
  String get detailsHops;

  /// No description provided for @detailsHashSize.
  ///
  /// In en, this message translates to:
  /// **'Hash size'**
  String get detailsHashSize;

  /// No description provided for @detailsRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get detailsRegion;

  /// No description provided for @detailsPacketHash.
  ///
  /// In en, this message translates to:
  /// **'Packet hash'**
  String get detailsPacketHash;

  /// No description provided for @detailsPaths.
  ///
  /// In en, this message translates to:
  /// **'Paths it arrived by'**
  String get detailsPaths;

  /// No description provided for @detailsEchoesNone.
  ///
  /// In en, this message translates to:
  /// **'No copy heard.'**
  String get detailsEchoesNone;

  /// No description provided for @copiesMissed.
  ///
  /// In en, this message translates to:
  /// **'The route is not known: the phone has no report of this packet, for example because it was not connected to the radio then.'**
  String get copiesMissed;

  /// No description provided for @copiesTooLong.
  ///
  /// In en, this message translates to:
  /// **'The routes are not known: the radio does not report packets this long.'**
  String get copiesTooLong;

  /// No description provided for @detailsRepeatedBy.
  ///
  /// In en, this message translates to:
  /// **'Repeated by'**
  String get detailsRepeatedBy;

  /// No description provided for @detailsMore.
  ///
  /// In en, this message translates to:
  /// **'The server lists the first 200 copies only.'**
  String get detailsMore;

  /// No description provided for @detailsDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get detailsDelivery;

  /// No description provided for @detailsAttempt.
  ///
  /// In en, this message translates to:
  /// **'attempt {n} of {max}'**
  String detailsAttempt(int n, int max);

  /// No description provided for @detailsRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get detailsRoute;

  /// No description provided for @detailsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the details ({reason}).'**
  String detailsFailed(Object reason);

  /// No description provided for @hashBytes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 byte} other{{count} bytes}}'**
  String hashBytes(int count);

  /// No description provided for @hashBytesShort.
  ///
  /// In en, this message translates to:
  /// **'{count}B'**
  String hashBytesShort(int count);

  /// No description provided for @echoRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Heard repeated by {count}: {list}'**
  String echoRepeaters(int count, Object list);

  /// No description provided for @linkLive.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get linkLive;

  /// No description provided for @linkConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get linkConnecting;

  /// No description provided for @linkOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get linkOffline;

  /// No description provided for @linkRevoked.
  ///
  /// In en, this message translates to:
  /// **'Pairing revoked'**
  String get linkRevoked;

  /// No description provided for @regionNone.
  ///
  /// In en, this message translates to:
  /// **'No region'**
  String get regionNone;

  /// No description provided for @regionTitle.
  ///
  /// In en, this message translates to:
  /// **'Region of this channel\'s sends (tap to see or change it)'**
  String get regionTitle;

  /// No description provided for @mentionsNone.
  ///
  /// In en, this message translates to:
  /// **'No matching names'**
  String get mentionsNone;

  /// No description provided for @shareYouShared.
  ///
  /// In en, this message translates to:
  /// **'You shared'**
  String get shareYouShared;

  /// No description provided for @shareAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get shareAddContact;

  /// No description provided for @shareUpdateName.
  ///
  /// In en, this message translates to:
  /// **'Rename to {name}'**
  String shareUpdateName(Object name);

  /// No description provided for @shareInContacts.
  ///
  /// In en, this message translates to:
  /// **'In contacts'**
  String get shareInContacts;

  /// No description provided for @shareInCache.
  ///
  /// In en, this message translates to:
  /// **'In the server\'s cache'**
  String get shareInCache;

  /// No description provided for @shareChannelHashtag.
  ///
  /// In en, this message translates to:
  /// **'Hashtag channel'**
  String get shareChannelHashtag;

  /// No description provided for @shareChannelPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private channel'**
  String get shareChannelPrivate;

  /// No description provided for @shareChannelRegion.
  ///
  /// In en, this message translates to:
  /// **'Region {name}'**
  String shareChannelRegion(Object name);

  /// No description provided for @shareCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get shareCopyLink;

  /// No description provided for @shareOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in maps'**
  String get shareOpenMaps;

  /// No description provided for @shareCopyCoords.
  ///
  /// In en, this message translates to:
  /// **'Copy coordinates'**
  String get shareCopyCoords;

  /// No description provided for @shareFromRadio.
  ///
  /// In en, this message translates to:
  /// **'{distance} {bearing} of your radio'**
  String shareFromRadio(Object distance, Object bearing);

  /// No description provided for @cliCommand.
  ///
  /// In en, this message translates to:
  /// **'Remote command (not run)'**
  String get cliCommand;

  /// No description provided for @channelNotHere.
  ///
  /// In en, this message translates to:
  /// **'#{name} is not on this radio.'**
  String channelNotHere(Object name);

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get linkFailed;

  /// No description provided for @tabRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get tabRadio;

  /// No description provided for @radioTitle.
  ///
  /// In en, this message translates to:
  /// **'My radio'**
  String get radioTitle;

  /// No description provided for @radioViewerHint.
  ///
  /// In en, this message translates to:
  /// **'The radio and repeaters are for the server\'s owner. As a viewer you can read chats and contacts.'**
  String get radioViewerHint;

  /// No description provided for @radioConnected.
  ///
  /// In en, this message translates to:
  /// **'connected'**
  String get radioConnected;

  /// No description provided for @radioNotConnectedShort.
  ///
  /// In en, this message translates to:
  /// **'not connected'**
  String get radioNotConnectedShort;

  /// No description provided for @radioLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the radio'**
  String get radioLoadFailed;

  /// No description provided for @radioWebUiHint.
  ///
  /// In en, this message translates to:
  /// **'Console, logs, Path Analyzer, backups and everything not in the app yet'**
  String get radioWebUiHint;

  /// No description provided for @radioNotConnected.
  ///
  /// In en, this message translates to:
  /// **'The server is not connected to its radio now. Shown is what it stored last; changes are not possible.'**
  String get radioNotConnected;

  /// No description provided for @radioUnknown.
  ///
  /// In en, this message translates to:
  /// **'The server does not know its radio yet.'**
  String get radioUnknown;

  /// No description provided for @radioIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get radioIdentity;

  /// No description provided for @radioName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get radioName;

  /// No description provided for @radioNameHint.
  ///
  /// In en, this message translates to:
  /// **'Others see the new name after this radio\'s next advert. Up to 31 bytes.'**
  String get radioNameHint;

  /// No description provided for @radioNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long'**
  String get radioNameTooLong;

  /// No description provided for @radioModel.
  ///
  /// In en, this message translates to:
  /// **'Hardware'**
  String get radioModel;

  /// No description provided for @radioPositionSection.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get radioPositionSection;

  /// No description provided for @radioPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get radioPosition;

  /// No description provided for @radioPositionShared.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s adverts carry its position: everyone who hears them will see the new one.'**
  String get radioPositionShared;

  /// No description provided for @radioAdvertLocation.
  ///
  /// In en, this message translates to:
  /// **'Position in adverts'**
  String get radioAdvertLocation;

  /// No description provided for @radioAdvertLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Whether this radio\'s adverts tell others where it is.'**
  String get radioAdvertLocationHint;

  /// No description provided for @advertLocNone.
  ///
  /// In en, this message translates to:
  /// **'Not shared'**
  String get advertLocNone;

  /// No description provided for @advertLocShare.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get advertLocShare;

  /// No description provided for @advertLocPrefs.
  ///
  /// In en, this message translates to:
  /// **'Shared (stored position)'**
  String get advertLocPrefs;

  /// No description provided for @radioAdverts.
  ///
  /// In en, this message translates to:
  /// **'Advert'**
  String get radioAdverts;

  /// No description provided for @advertZeroHop.
  ///
  /// In en, this message translates to:
  /// **'Zero hop'**
  String get advertZeroHop;

  /// No description provided for @advertFlood.
  ///
  /// In en, this message translates to:
  /// **'Flood'**
  String get advertFlood;

  /// No description provided for @advertFloodConfirm.
  ///
  /// In en, this message translates to:
  /// **'A flood advert is repeated by every repeater and reaches the whole mesh. Send it?'**
  String get advertFloodConfirm;

  /// No description provided for @advertSentOwn.
  ///
  /// In en, this message translates to:
  /// **'Advert sent'**
  String get advertSentOwn;

  /// No description provided for @radioParams.
  ///
  /// In en, this message translates to:
  /// **'Radio parameters'**
  String get radioParams;

  /// No description provided for @radioTxPower.
  ///
  /// In en, this message translates to:
  /// **'TX power'**
  String get radioTxPower;

  /// No description provided for @radioParamsChange.
  ///
  /// In en, this message translates to:
  /// **'Change radio parameters'**
  String get radioParamsChange;

  /// No description provided for @radioNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get radioNetwork;

  /// No description provided for @radioHashSize.
  ///
  /// In en, this message translates to:
  /// **'Default path hash size'**
  String get radioHashSize;

  /// No description provided for @radioHashSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Bytes per hop in the paths of this radio\'s sends. 1 byte: shortest paths, most prefix collisions; 3 bytes: longest, fewest.'**
  String get radioHashSizeHint;

  /// No description provided for @radioDefaultScope.
  ///
  /// In en, this message translates to:
  /// **'Default region scope'**
  String get radioDefaultScope;

  /// No description provided for @radioDefaultScopeHint.
  ///
  /// In en, this message translates to:
  /// **'Used for what is sent without a region of its own (channels without one). Regions are managed in the web UI.'**
  String get radioDefaultScopeHint;

  /// No description provided for @radioNoScope.
  ///
  /// In en, this message translates to:
  /// **'None (unscoped)'**
  String get radioNoScope;

  /// No description provided for @radioScopeWarning.
  ///
  /// In en, this message translates to:
  /// **'Stored on the server, but the radio did not take it: {warning}'**
  String radioScopeWarning(String warning);

  /// No description provided for @radioWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing to the radio…'**
  String get radioWriting;

  /// No description provided for @radioApplied.
  ///
  /// In en, this message translates to:
  /// **'Done: the radio took it'**
  String get radioApplied;

  /// No description provided for @radioNotApplied.
  ///
  /// In en, this message translates to:
  /// **'The radio did not take:\n{fields}'**
  String radioNotApplied(String fields);

  /// No description provided for @cfgRejected.
  ///
  /// In en, this message translates to:
  /// **'refused by the radio'**
  String get cfgRejected;

  /// No description provided for @cfgTimeout.
  ///
  /// In en, this message translates to:
  /// **'no answer from the radio (it may have taken it)'**
  String get cfgTimeout;

  /// No description provided for @cfgNotStored.
  ///
  /// In en, this message translates to:
  /// **'the radio said OK but kept another value'**
  String get cfgNotStored;

  /// No description provided for @telemetryPolicy.
  ///
  /// In en, this message translates to:
  /// **'Telemetry: who may ask'**
  String get telemetryPolicy;

  /// No description provided for @telemetryPolicyHint.
  ///
  /// In en, this message translates to:
  /// **'\"Contacts with permission\" means the contacts where you switched the permission on (contact details).'**
  String get telemetryPolicyHint;

  /// No description provided for @telemetryBase.
  ///
  /// In en, this message translates to:
  /// **'Base (battery)'**
  String get telemetryBase;

  /// No description provided for @telemetryLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get telemetryLocation;

  /// No description provided for @telemetryEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment (sensors)'**
  String get telemetryEnvironment;

  /// No description provided for @telemetryNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get telemetryNobody;

  /// No description provided for @telemetryContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts with permission'**
  String get telemetryContacts;

  /// No description provided for @telemetryEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get telemetryEveryone;

  /// No description provided for @ownTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Own telemetry'**
  String get ownTelemetry;

  /// No description provided for @telemetryRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get telemetryRead;

  /// No description provided for @telemetryMayBeDenied.
  ///
  /// In en, this message translates to:
  /// **'A contact that does not let you read its telemetry does not answer either.'**
  String get telemetryMayBeDenied;

  /// No description provided for @telemetryRequest.
  ///
  /// In en, this message translates to:
  /// **'Request telemetry'**
  String get telemetryRequest;

  /// No description provided for @telemetryNone.
  ///
  /// In en, this message translates to:
  /// **'No values reported.'**
  String get telemetryNone;

  /// No description provided for @telemetryChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel {n}'**
  String telemetryChannel(int n);

  /// No description provided for @telemetryChannelSelf.
  ///
  /// In en, this message translates to:
  /// **'Channel {n} · the node itself'**
  String telemetryChannelSelf(int n);

  /// No description provided for @telemetryMcuTemp.
  ///
  /// In en, this message translates to:
  /// **'MCU temperature'**
  String get telemetryMcuTemp;

  /// No description provided for @contactTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Telemetry'**
  String get contactTelemetry;

  /// No description provided for @telemetryPermissionsHint.
  ///
  /// In en, this message translates to:
  /// **'Counts only where the radio\'s telemetry setting is \"Contacts with permission\" (My radio).'**
  String get telemetryPermissionsHint;

  /// No description provided for @radioStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get radioStatus;

  /// No description provided for @statsReadAt.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get statsReadAt;

  /// No description provided for @statsBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get statsBattery;

  /// No description provided for @statsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage used'**
  String get statsStorage;

  /// No description provided for @statsUptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get statsUptime;

  /// No description provided for @statsContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts on the radio'**
  String get statsContacts;

  /// No description provided for @statsChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get statsChannels;

  /// No description provided for @statsRssi.
  ///
  /// In en, this message translates to:
  /// **'Last RSSI'**
  String get statsRssi;

  /// No description provided for @statsSnr.
  ///
  /// In en, this message translates to:
  /// **'Last SNR'**
  String get statsSnr;

  /// No description provided for @statsNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise floor'**
  String get statsNoise;

  /// No description provided for @statsAirtime.
  ///
  /// In en, this message translates to:
  /// **'Airtime'**
  String get statsAirtime;

  /// No description provided for @statsTxAir.
  ///
  /// In en, this message translates to:
  /// **'TX airtime'**
  String get statsTxAir;

  /// No description provided for @statsRxAir.
  ///
  /// In en, this message translates to:
  /// **'RX airtime'**
  String get statsRxAir;

  /// No description provided for @statsUtilisation.
  ///
  /// In en, this message translates to:
  /// **'Channel use'**
  String get statsUtilisation;

  /// No description provided for @statsSent.
  ///
  /// In en, this message translates to:
  /// **'Packets sent'**
  String get statsSent;

  /// No description provided for @statsReceived.
  ///
  /// In en, this message translates to:
  /// **'Packets received'**
  String get statsReceived;

  /// No description provided for @statsDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get statsDuplicates;

  /// No description provided for @statsRxErrors.
  ///
  /// In en, this message translates to:
  /// **'Receive errors'**
  String get statsRxErrors;

  /// No description provided for @statsPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts / pushes'**
  String get statsPosts;

  /// No description provided for @statsQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get statsQueue;

  /// No description provided for @statsErrors.
  ///
  /// In en, this message translates to:
  /// **'Error flags'**
  String get statsErrors;

  /// No description provided for @statusSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get statusSystem;

  /// No description provided for @statusRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get statusRadio;

  /// No description provided for @statusPackets.
  ///
  /// In en, this message translates to:
  /// **'Packets'**
  String get statusPackets;

  /// No description provided for @clockTitle.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get clockTitle;

  /// No description provided for @clockRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio\'s clock'**
  String get clockRadio;

  /// No description provided for @clockServer.
  ///
  /// In en, this message translates to:
  /// **'Server\'s clock'**
  String get clockServer;

  /// No description provided for @clockOffset.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get clockOffset;

  /// No description provided for @clockNotRead.
  ///
  /// In en, this message translates to:
  /// **'not read yet'**
  String get clockNotRead;

  /// No description provided for @clockReadAt.
  ///
  /// In en, this message translates to:
  /// **'Read at'**
  String get clockReadAt;

  /// No description provided for @clockInSync.
  ///
  /// In en, this message translates to:
  /// **'in sync'**
  String get clockInSync;

  /// No description provided for @clockAheadBy.
  ///
  /// In en, this message translates to:
  /// **'radio ahead by {d}'**
  String clockAheadBy(String d);

  /// No description provided for @clockBehindBy.
  ///
  /// In en, this message translates to:
  /// **'radio behind by {d}'**
  String clockBehindBy(String d);

  /// No description provided for @clockRead.
  ///
  /// In en, this message translates to:
  /// **'Read clock'**
  String get clockRead;

  /// No description provided for @clockSync.
  ///
  /// In en, this message translates to:
  /// **'Sync clock'**
  String get clockSync;

  /// No description provided for @clockSyncConfirm.
  ///
  /// In en, this message translates to:
  /// **'Set the radio\'s clock from the server\'s. The server only moves it forward: a radio that is ahead keeps its time until it reboots.'**
  String get clockSyncConfirm;

  /// No description provided for @clockOutcomeSet.
  ///
  /// In en, this message translates to:
  /// **'Clock set from the server'**
  String get clockOutcomeSet;

  /// No description provided for @clockOutcomeInSync.
  ///
  /// In en, this message translates to:
  /// **'The clock was already in sync'**
  String get clockOutcomeInSync;

  /// No description provided for @clockOutcomeAhead.
  ///
  /// In en, this message translates to:
  /// **'The radio is ahead of the server: nothing was changed (the firmware cannot go back). A reboot resets it.'**
  String get clockOutcomeAhead;

  /// No description provided for @rebootTitle.
  ///
  /// In en, this message translates to:
  /// **'Reboot'**
  String get rebootTitle;

  /// No description provided for @rebootHint.
  ///
  /// In en, this message translates to:
  /// **'Restarts the radio. It is off the mesh for a few seconds.'**
  String get rebootHint;

  /// No description provided for @rebootConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reboot the radio?\n\nIt drops off the mesh for a few seconds while it restarts. Messages sent to you meanwhile may be lost. The server reconnects on its own.'**
  String get rebootConfirm;

  /// No description provided for @rebootSent.
  ///
  /// In en, this message translates to:
  /// **'Reboot sent: the radio is restarting'**
  String get rebootSent;

  /// No description provided for @paramsWarning.
  ///
  /// In en, this message translates to:
  /// **'Every node you talk to must use exactly the same frequency, bandwidth, SF and CR. With other values this radio drops off your mesh: no messages in or out until they are set back here.'**
  String get paramsWarning;

  /// No description provided for @paramsTxWarning.
  ///
  /// In en, this message translates to:
  /// **'Less power: fewer nodes hear this radio. More power: within the legal limit of your region only.'**
  String get paramsTxWarning;

  /// No description provided for @paramsNoReboot.
  ///
  /// In en, this message translates to:
  /// **'The radio takes the change at once (no reboot).'**
  String get paramsNoReboot;

  /// No description provided for @paramsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the radio?'**
  String get paramsConfirmTitle;

  /// No description provided for @paramsApply.
  ///
  /// In en, this message translates to:
  /// **'Apply to the radio'**
  String get paramsApply;

  /// No description provided for @paramsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now: {params}'**
  String paramsCurrent(String params);

  /// No description provided for @paramsPreset.
  ///
  /// In en, this message translates to:
  /// **'Regional preset'**
  String get paramsPreset;

  /// No description provided for @paramsFreq.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get paramsFreq;

  /// No description provided for @paramsBw.
  ///
  /// In en, this message translates to:
  /// **'Bandwidth'**
  String get paramsBw;

  /// No description provided for @paramsSf.
  ///
  /// In en, this message translates to:
  /// **'Spreading factor'**
  String get paramsSf;

  /// No description provided for @paramsCr.
  ///
  /// In en, this message translates to:
  /// **'Coding rate'**
  String get paramsCr;

  /// No description provided for @paramsFreqInvalid.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} MHz'**
  String paramsFreqInvalid(int min, int max);

  /// No description provided for @paramsTxInvalid.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} dBm'**
  String paramsTxInvalid(int min, int max);

  /// No description provided for @paramsTxRange.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} dBm on this radio'**
  String paramsTxRange(int min, int max);

  /// No description provided for @paramsRepeatHint.
  ///
  /// In en, this message translates to:
  /// **'With client repeat on, the firmware takes only its repeat frequencies. Switch repeat off in the web UI first.'**
  String get paramsRepeatHint;

  /// No description provided for @positionPickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map, use the phone\'s position, or type the numbers.'**
  String get positionPickHint;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @myPosition.
  ///
  /// In en, this message translates to:
  /// **'My position'**
  String get myPosition;

  /// No description provided for @opWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the mesh… {s} s'**
  String opWaiting(int s);

  /// No description provided for @opTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get opTryAgain;

  /// No description provided for @opFailedTimes.
  ///
  /// In en, this message translates to:
  /// **'({n} tries without an answer)'**
  String opFailedTimes(int n);

  /// No description provided for @opReceivedAt.
  ///
  /// In en, this message translates to:
  /// **'Answer of {time}'**
  String opReceivedAt(String time);

  /// No description provided for @opShowingOlder.
  ///
  /// In en, this message translates to:
  /// **'Last answer, of {time}:'**
  String opShowingOlder(String time);

  /// No description provided for @opCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get opCancelled;

  /// No description provided for @opNoReply.
  ///
  /// In en, this message translates to:
  /// **'No reply. Replies often get lost on air: try again.'**
  String get opNoReply;

  /// No description provided for @opLost.
  ///
  /// In en, this message translates to:
  /// **'The server lost the request (restarted?). Try again.'**
  String get opLost;

  /// No description provided for @opTraceTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too many hops for one trace over this radio. Use fewer or shorter ones.'**
  String get opTraceTooLong;

  /// No description provided for @opTooMany.
  ///
  /// In en, this message translates to:
  /// **'Another request is running. Try again in a moment.'**
  String get opTooMany;

  /// No description provided for @errLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Log in to this repeater first.'**
  String get errLoginRequired;

  /// No description provided for @errAdminRequired.
  ///
  /// In en, this message translates to:
  /// **'Needs an admin login.'**
  String get errAdminRequired;

  /// No description provided for @errPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'No password is saved for it: type one.'**
  String get errPasswordRequired;

  /// No description provided for @errPasswordUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The saved password cannot be read on this server: type it.'**
  String get errPasswordUnreadable;

  /// No description provided for @errNotFoundOnRadio.
  ///
  /// In en, this message translates to:
  /// **'Not found on the radio.'**
  String get errNotFoundOnRadio;

  /// No description provided for @ownerOnly.
  ///
  /// In en, this message translates to:
  /// **'For the server\'s owner only.'**
  String get ownerOnly;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnostics;

  /// No description provided for @traceTitle.
  ///
  /// In en, this message translates to:
  /// **'Trace path'**
  String get traceTitle;

  /// No description provided for @traceTitleTo.
  ///
  /// In en, this message translates to:
  /// **'Trace to {name}'**
  String traceTitleTo(String name);

  /// No description provided for @traceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SNR at every hop of a path'**
  String get traceSubtitle;

  /// No description provided for @traceHint.
  ///
  /// In en, this message translates to:
  /// **'The repeaters the trace goes through, as hop hashes (the start of their keys). Each one notes how well it heard the packet.'**
  String get traceHint;

  /// No description provided for @traceHops.
  ///
  /// In en, this message translates to:
  /// **'Hops'**
  String get traceHops;

  /// No description provided for @traceErrHex.
  ///
  /// In en, this message translates to:
  /// **'Hex only, separated by commas'**
  String get traceErrHex;

  /// No description provided for @traceErrSize.
  ///
  /// In en, this message translates to:
  /// **'All hops of one size: 1, 2, 4 or 8 bytes'**
  String get traceErrSize;

  /// No description provided for @traceErrLong.
  ///
  /// In en, this message translates to:
  /// **'At most 64 hops'**
  String get traceErrLong;

  /// No description provided for @traceCut3Byte.
  ///
  /// In en, this message translates to:
  /// **'3-byte hashes are cut to 2 bytes: a trace takes 1, 2, 4 or 8.'**
  String get traceCut3Byte;

  /// No description provided for @traceReturnPath.
  ///
  /// In en, this message translates to:
  /// **'Come back the same way'**
  String get traceReturnPath;

  /// No description provided for @traceReturnPathHint.
  ///
  /// In en, this message translates to:
  /// **'Adds the way back, so the answer reaches this radio'**
  String get traceReturnPathHint;

  /// No description provided for @traceStart.
  ///
  /// In en, this message translates to:
  /// **'Send trace'**
  String get traceStart;

  /// No description provided for @traceEmpty.
  ///
  /// In en, this message translates to:
  /// **'The answer has no hops.'**
  String get traceEmpty;

  /// No description provided for @traceSnrExplained.
  ///
  /// In en, this message translates to:
  /// **'SNR at which each node heard the packet:'**
  String get traceSnrExplained;

  /// No description provided for @traceBackHere.
  ///
  /// In en, this message translates to:
  /// **'Back at this radio'**
  String get traceBackHere;

  /// No description provided for @traceUnknownNode.
  ///
  /// In en, this message translates to:
  /// **'Unknown node'**
  String get traceUnknownNode;

  /// No description provided for @traceNodeOrMore.
  ///
  /// In en, this message translates to:
  /// **'{name} or {n} more'**
  String traceNodeOrMore(String name, int n);

  /// No description provided for @pingTitle.
  ///
  /// In en, this message translates to:
  /// **'Ping {name}'**
  String pingTitle(String name);

  /// No description provided for @pingHint.
  ///
  /// In en, this message translates to:
  /// **'A one-hop trace: works for direct neighbours that forward (repeaters, rooms; companions only with client repeat on).'**
  String get pingHint;

  /// No description provided for @pingStart.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get pingStart;

  /// No description provided for @pingSnrThere.
  ///
  /// In en, this message translates to:
  /// **'SNR there'**
  String get pingSnrThere;

  /// No description provided for @pingSnrBack.
  ///
  /// In en, this message translates to:
  /// **'SNR back'**
  String get pingSnrBack;

  /// No description provided for @pingRtt.
  ///
  /// In en, this message translates to:
  /// **'Round trip'**
  String get pingRtt;

  /// No description provided for @pingHash.
  ///
  /// In en, this message translates to:
  /// **'Hash'**
  String get pingHash;

  /// No description provided for @repeatersTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeaters'**
  String get repeatersTitle;

  /// No description provided for @repeatersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login, status, telemetry'**
  String get repeatersSubtitle;

  /// No description provided for @repeatersNone.
  ///
  /// In en, this message translates to:
  /// **'No repeater on the radio and none in the server\'s list.'**
  String get repeatersNone;

  /// No description provided for @repeatersListed.
  ///
  /// In en, this message translates to:
  /// **'My repeaters (server\'s list)'**
  String get repeatersListed;

  /// No description provided for @repeatersOnRadio.
  ///
  /// In en, this message translates to:
  /// **'Other repeaters on the radio'**
  String get repeatersOnRadio;

  /// No description provided for @repeaterLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged in as {role}'**
  String repeaterLoggedIn(String role);

  /// No description provided for @repeaterPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'password saved'**
  String get repeaterPasswordSaved;

  /// No description provided for @repeaterManage.
  ///
  /// In en, this message translates to:
  /// **'Repeater'**
  String get repeaterManage;

  /// No description provided for @repeaterMoreInWeb.
  ///
  /// In en, this message translates to:
  /// **'More in the web UI'**
  String get repeaterMoreInWeb;

  /// No description provided for @repeaterMoreInWebHint.
  ///
  /// In en, this message translates to:
  /// **'The path analyzer and the rest: this repeater\'s page in the server\'s web UI.'**
  String get repeaterMoreInWebHint;

  /// No description provided for @repeaterSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get repeaterSession;

  /// No description provided for @repeaterLastLogin.
  ///
  /// In en, this message translates to:
  /// **'Last login: {time}'**
  String repeaterLastLogin(String time);

  /// No description provided for @repeaterStaleHint.
  ///
  /// In en, this message translates to:
  /// **'The radio reconnected since the login. The repeater usually still knows us; log in again when it does not answer.'**
  String get repeaterStaleHint;

  /// No description provided for @repeaterNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The password was not saved (another login was unanswered just before): log in again later to save it.'**
  String get repeaterNotSaved;

  /// No description provided for @repeaterLoginTimeout.
  ///
  /// In en, this message translates to:
  /// **'No answer: a wrong password and a lost reply look the same. Try again.'**
  String get repeaterLoginTimeout;

  /// No description provided for @repeaterLoginAgain.
  ///
  /// In en, this message translates to:
  /// **'Log in again'**
  String get repeaterLoginAgain;

  /// No description provided for @repeaterLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'The radio forgets the session; the repeater keeps us in its list.'**
  String get repeaterLogoutBody;

  /// No description provided for @repeaterNotOnRadio.
  ///
  /// In en, this message translates to:
  /// **'This repeater is not on the radio: put it on the radio (contact details) to log in.'**
  String get repeaterNotOnRadio;

  /// No description provided for @repeaterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get repeaterStatus;

  /// No description provided for @repeaterRequestStatus.
  ///
  /// In en, this message translates to:
  /// **'Request status'**
  String get repeaterRequestStatus;

  /// No description provided for @repeaterLoginFirst.
  ///
  /// In en, this message translates to:
  /// **'Log in first.'**
  String get repeaterLoginFirst;

  /// No description provided for @repeaterTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Telemetry'**
  String get repeaterTelemetry;

  /// No description provided for @repeaterClock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get repeaterClock;

  /// No description provided for @repeaterClockNode.
  ///
  /// In en, this message translates to:
  /// **'Repeater\'s clock'**
  String get repeaterClockNode;

  /// No description provided for @repeaterClockOk.
  ///
  /// In en, this message translates to:
  /// **'Its clock is about right.'**
  String get repeaterClockOk;

  /// No description provided for @repeaterClockBehind.
  ///
  /// In en, this message translates to:
  /// **'Its clock is {d} behind: sync it in the web UI.'**
  String repeaterClockBehind(String d);

  /// No description provided for @repeaterClockAhead.
  ///
  /// In en, this message translates to:
  /// **'Its clock is {d} ahead.'**
  String repeaterClockAhead(String d);

  /// No description provided for @repeaterPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get repeaterPassword;

  /// No description provided for @repeaterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Admin or guest password, at most 15 characters. Empty: the role the repeater keeps for this radio, else a guest login when the guest password is the default blank one. Sent to the server only, never stored on this phone.'**
  String get repeaterPasswordHint;

  /// No description provided for @permissionRemoteCli.
  ///
  /// In en, this message translates to:
  /// **'Remote commands (CLI)'**
  String get permissionRemoteCli;

  /// No description provided for @permissionRemoteCliHint.
  ///
  /// In en, this message translates to:
  /// **'May run command-line commands on this radio (firmware 1.18+).'**
  String get permissionRemoteCliHint;

  /// No description provided for @permissionRemoteCliConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to run commands on the server\'s radio over the mesh, also ones that change its settings. Allow?'**
  String permissionRemoteCliConfirm(String name);

  /// No description provided for @contactPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions on this radio'**
  String get contactPermissions;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @repeaterSessionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not in the server\'s list: the session is not known here. Log in, or just request (it answers if you are logged in).'**
  String get repeaterSessionUnknown;

  /// No description provided for @repeaterPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most 15 bytes (letters with accents count twice)'**
  String get repeaterPasswordTooLong;

  /// No description provided for @repeaterPasswordBlanks.
  ///
  /// In en, this message translates to:
  /// **'No spaces at the start or the end'**
  String get repeaterPasswordBlanks;

  /// No description provided for @traceEndsBefore.
  ///
  /// In en, this message translates to:
  /// **'{name} does not forward traces (a companion): the trace ends at the last repeater before it.'**
  String traceEndsBefore(String name);

  /// No description provided for @positionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid latitude and longitude'**
  String get positionInvalid;

  /// No description provided for @hopAddSearch.
  ///
  /// In en, this message translates to:
  /// **'Add a repeater'**
  String get hopAddSearch;

  /// No description provided for @hopAddMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on the map'**
  String get hopAddMap;

  /// No description provided for @hopSearch.
  ///
  /// In en, this message translates to:
  /// **'Name or key'**
  String get hopSearch;

  /// No description provided for @hopSearchHint.
  ///
  /// In en, this message translates to:
  /// **'A piece of the name or of the key (hex). Repeaters on the radio and in the server\'s cache.'**
  String get hopSearchHint;

  /// No description provided for @hopNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No known repeater matches'**
  String get hopNoMatch;

  /// No description provided for @hopPickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick a repeater'**
  String get hopPickOnMap;

  /// No description provided for @hopPickOnMapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a repeater to add it as the next hop. Only repeaters with a position are shown.'**
  String get hopPickOnMapHint;

  /// No description provided for @renameServer.
  ///
  /// In en, this message translates to:
  /// **'Rename server'**
  String get renameServer;

  /// No description provided for @serverNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get serverNameLabel;

  /// No description provided for @serverNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown on this phone only. Leave it empty for the name from the address.'**
  String get serverNameHelper;

  /// No description provided for @jumpToLatest.
  ///
  /// In en, this message translates to:
  /// **'Newest messages'**
  String get jumpToLatest;

  /// No description provided for @draftLabel.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftLabel;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share in the message'**
  String get shareTitle;

  /// No description provided for @shareMyContact.
  ///
  /// In en, this message translates to:
  /// **'My contact'**
  String get shareMyContact;

  /// No description provided for @shareContact.
  ///
  /// In en, this message translates to:
  /// **'A contact'**
  String get shareContact;

  /// No description provided for @shareChannel.
  ///
  /// In en, this message translates to:
  /// **'A channel'**
  String get shareChannel;

  /// No description provided for @shareMyPosition.
  ///
  /// In en, this message translates to:
  /// **'My radio\'s position'**
  String get shareMyPosition;

  /// No description provided for @shareNoPosition.
  ///
  /// In en, this message translates to:
  /// **'The radio has no position set'**
  String get shareNoPosition;

  /// No description provided for @sharePositionFromMap.
  ///
  /// In en, this message translates to:
  /// **'A position from the map'**
  String get sharePositionFromMap;

  /// No description provided for @shareInsert.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get shareInsert;

  /// No description provided for @shareUnshareable.
  ///
  /// In en, this message translates to:
  /// **'This contact cannot be shared (no name or a damaged key).'**
  String get shareUnshareable;

  /// No description provided for @shareSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name or key'**
  String get shareSearchHint;

  /// No description provided for @shareMe.
  ///
  /// In en, this message translates to:
  /// **'me'**
  String get shareMe;

  /// No description provided for @shareNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get shareNothingFound;

  /// No description provided for @shareTruncated.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}: type to narrow down'**
  String shareTruncated(int shown, int total);

  /// No description provided for @shareChannelNoKey.
  ///
  /// In en, this message translates to:
  /// **'The server does not know this channel\'s key, so it cannot be shared.'**
  String get shareChannelNoKey;

  /// No description provided for @shareTooLong.
  ///
  /// In en, this message translates to:
  /// **'It takes {bytes} bytes and a message can have {max}: it cannot be shortened without breaking it.'**
  String shareTooLong(int bytes, int max);

  /// No description provided for @shareOverBudget.
  ///
  /// In en, this message translates to:
  /// **'The message is now {bytes} of {max} bytes: shorten the rest of the text.'**
  String shareOverBudget(int bytes, int max);

  /// No description provided for @sharePreview.
  ///
  /// In en, this message translates to:
  /// **'Shown to others as:'**
  String get sharePreview;

  /// No description provided for @dmStopRetry.
  ///
  /// In en, this message translates to:
  /// **'Stop retrying'**
  String get dmStopRetry;

  /// No description provided for @dmStopRetryHint.
  ///
  /// In en, this message translates to:
  /// **'The server stops sending it again; it shows as not delivered.'**
  String get dmStopRetryHint;

  /// No description provided for @dmRetryStopped.
  ///
  /// In en, this message translates to:
  /// **'Retrying stopped.'**
  String get dmRetryStopped;

  /// No description provided for @dmRetryNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Nothing to stop: the retries are over (it is only waiting for a late confirmation).'**
  String get dmRetryNotRunning;

  /// No description provided for @dmMutualHint.
  ///
  /// In en, this message translates to:
  /// **'Direct messages reach the other side only when both of you have each other as contacts. Nothing has come back from this contact yet.'**
  String get dmMutualHint;

  /// No description provided for @hideHint.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideHint;

  /// No description provided for @blockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blockedTitle;

  /// No description provided for @blockedHint.
  ///
  /// In en, this message translates to:
  /// **'Messages of blocked senders are hidden on every device of this server.'**
  String get blockedHint;

  /// No description provided for @blockedNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody is blocked.'**
  String get blockedNone;

  /// No description provided for @blockedContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get blockedContacts;

  /// No description provided for @blockedNames.
  ///
  /// In en, this message translates to:
  /// **'Sender names'**
  String get blockedNames;

  /// No description provided for @blockedSince.
  ///
  /// In en, this message translates to:
  /// **'since {time}'**
  String blockedSince(String time);

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @unblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}?'**
  String unblockTitle(String name);

  /// No description provided for @unblockBody.
  ///
  /// In en, this message translates to:
  /// **'Messages from {name} will show again, also the ones stored while blocked.'**
  String unblockBody(String name);

  /// No description provided for @unblocked.
  ///
  /// In en, this message translates to:
  /// **'{name} unblocked.'**
  String unblocked(String name);

  /// No description provided for @channelInfo.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get channelInfo;

  /// No description provided for @channelAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a channel'**
  String get channelAddTitle;

  /// No description provided for @channelSlotsLoading.
  ///
  /// In en, this message translates to:
  /// **'Reading the radio\'s channel slots…'**
  String get channelSlotsLoading;

  /// No description provided for @channelSlotsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Free channel slots on the radio: not known.'**
  String get channelSlotsUnknown;

  /// No description provided for @channelSlotsFree.
  ///
  /// In en, this message translates to:
  /// **'Free channel slots on the radio: {free} of {max}.'**
  String channelSlotsFree(Object free, Object max);

  /// No description provided for @channelSlotsFull.
  ///
  /// In en, this message translates to:
  /// **'All {max} channel slots of the radio are taken. Delete a channel first.'**
  String channelSlotsFull(Object max);

  /// No description provided for @channelJoinHashtag.
  ///
  /// In en, this message translates to:
  /// **'Hashtag channel'**
  String get channelJoinHashtag;

  /// No description provided for @channelJoinHashtagHint.
  ///
  /// In en, this message translates to:
  /// **'A public #name channel: its key comes from the name'**
  String get channelJoinHashtagHint;

  /// No description provided for @channelScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get channelScanQr;

  /// No description provided for @channelPasteLink.
  ///
  /// In en, this message translates to:
  /// **'Join by link'**
  String get channelPasteLink;

  /// No description provided for @channelJoinByKey.
  ///
  /// In en, this message translates to:
  /// **'Join by name and key'**
  String get channelJoinByKey;

  /// No description provided for @channelJoinByKeyHint.
  ///
  /// In en, this message translates to:
  /// **'A private channel someone gave you the key of'**
  String get channelJoinByKeyHint;

  /// No description provided for @channelCreatePrivate.
  ///
  /// In en, this message translates to:
  /// **'New private channel'**
  String get channelCreatePrivate;

  /// No description provided for @channelCreatePrivateHint.
  ///
  /// In en, this message translates to:
  /// **'A new random key; share it with the people who should read it'**
  String get channelCreatePrivateHint;

  /// No description provided for @channelCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get channelCreate;

  /// No description provided for @channelName.
  ///
  /// In en, this message translates to:
  /// **'Channel name'**
  String get channelName;

  /// No description provided for @channelNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get channelNameEmpty;

  /// No description provided for @channelNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most 31 bytes (fewer with Polish letters or emoji).'**
  String get channelNameTooLong;

  /// No description provided for @channelNameChars.
  ///
  /// In en, this message translates to:
  /// **'Only letters, digits, _ and - (no spaces).'**
  String get channelNameChars;

  /// No description provided for @channelNameControl.
  ///
  /// In en, this message translates to:
  /// **'The name has characters that cannot be used.'**
  String get channelNameControl;

  /// No description provided for @channelNameCharsHint.
  ///
  /// In en, this message translates to:
  /// **'Letters, digits, _ and -'**
  String get channelNameCharsHint;

  /// No description provided for @channelHashtagCaseHint.
  ///
  /// In en, this message translates to:
  /// **'Case matters: #Krakow and #krakow are different channels.'**
  String get channelHashtagCaseHint;

  /// No description provided for @channelKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Channel key'**
  String get channelKeyLabel;

  /// No description provided for @channelKeyOptionalHashtag.
  ///
  /// In en, this message translates to:
  /// **'32 hex characters; leave it empty for a #name channel'**
  String get channelKeyOptionalHashtag;

  /// No description provided for @channelKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'A channel without # needs its key.'**
  String get channelKeyRequired;

  /// No description provided for @channelKeyFormat.
  ///
  /// In en, this message translates to:
  /// **'The key is 32 hex characters (0-9, a-f).'**
  String get channelKeyFormat;

  /// No description provided for @channelKeyZero.
  ///
  /// In en, this message translates to:
  /// **'An all-zero key is not allowed.'**
  String get channelKeyZero;

  /// No description provided for @channelLinkHint.
  ///
  /// In en, this message translates to:
  /// **'meshcore://channel/add?… or #name'**
  String get channelLinkHint;

  /// No description provided for @channelNotALink.
  ///
  /// In en, this message translates to:
  /// **'This is not a channel link.'**
  String get channelNotALink;

  /// No description provided for @channelScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a channel\'s QR code'**
  String get channelScanHint;

  /// No description provided for @channelJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a channel'**
  String get channelJoinTitle;

  /// No description provided for @channelJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get channelJoin;

  /// No description provided for @channelUseRegion.
  ///
  /// In en, this message translates to:
  /// **'Send in region {region}'**
  String channelUseRegion(Object region);

  /// No description provided for @channelRegionShared.
  ///
  /// In en, this message translates to:
  /// **'The person who shared it scoped the channel to this region.'**
  String get channelRegionShared;

  /// No description provided for @channelAddRegion.
  ///
  /// In en, this message translates to:
  /// **'Add region {region} and send in it'**
  String channelAddRegion(Object region);

  /// No description provided for @channelRegionUnknown.
  ///
  /// In en, this message translates to:
  /// **'This server does not know region {region} yet. Without it your messages in this channel go out without a region.'**
  String channelRegionUnknown(Object region);

  /// No description provided for @channelRegionsUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The regions could not be read: the channel is joined without region {region}.'**
  String channelRegionsUnreadable(Object region);

  /// No description provided for @channelNameTaken.
  ///
  /// In en, this message translates to:
  /// **'The radio has another channel called {name} (another key). Delete or rename it first.'**
  String channelNameTaken(Object name);

  /// No description provided for @channelAlreadyJoined.
  ///
  /// In en, this message translates to:
  /// **'{name} is already on the radio.'**
  String channelAlreadyJoined(Object name);

  /// No description provided for @channelJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {name}.'**
  String channelJoined(Object name);

  /// No description provided for @channelCreated.
  ///
  /// In en, this message translates to:
  /// **'Channel {name} created.'**
  String channelCreated(Object name);

  /// No description provided for @channelPublic.
  ///
  /// In en, this message translates to:
  /// **'Public channel (cannot be deleted)'**
  String get channelPublic;

  /// No description provided for @channelSlot.
  ///
  /// In en, this message translates to:
  /// **'Slot on the radio'**
  String get channelSlot;

  /// No description provided for @channelRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get channelRegion;

  /// No description provided for @channelRegionNone.
  ///
  /// In en, this message translates to:
  /// **'None (the radio\'s default)'**
  String get channelRegionNone;

  /// No description provided for @channelRegionFor.
  ///
  /// In en, this message translates to:
  /// **'Region of {name}'**
  String channelRegionFor(Object name);

  /// No description provided for @channelRegionHint.
  ///
  /// In en, this message translates to:
  /// **'Only repeaters that allow the chosen region will pass on this channel\'s messages.'**
  String get channelRegionHint;

  /// No description provided for @channelRegionCleared.
  ///
  /// In en, this message translates to:
  /// **'The channel has no region now.'**
  String get channelRegionCleared;

  /// No description provided for @channelRegionSetTo.
  ///
  /// In en, this message translates to:
  /// **'Region set to {region}.'**
  String channelRegionSetTo(Object region);

  /// No description provided for @channelShare.
  ///
  /// In en, this message translates to:
  /// **'Share (QR code and link)'**
  String get channelShare;

  /// No description provided for @channelShareHint.
  ///
  /// In en, this message translates to:
  /// **'Others scan it to join'**
  String get channelShareHint;

  /// No description provided for @channelShareWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this code or link can read and write in the channel.'**
  String get channelShareWarning;

  /// No description provided for @channelCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy the key'**
  String get channelCopyKey;

  /// No description provided for @channelDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the channel'**
  String get channelDelete;

  /// No description provided for @channelDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String channelDeleteTitle(Object name);

  /// No description provided for @channelDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The channel is removed from the radio and the server deletes its messages. This cannot be undone; you can join it again later if you have its key.'**
  String get channelDeleteBody;

  /// No description provided for @channelDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted.'**
  String channelDeleted(Object name);

  /// No description provided for @channelViewerHint.
  ///
  /// In en, this message translates to:
  /// **'Only the server\'s owner can change, share or delete channels.'**
  String get channelViewerHint;

  /// No description provided for @channelOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get channelOpen;

  /// No description provided for @channelAdd.
  ///
  /// In en, this message translates to:
  /// **'Add channel'**
  String get channelAdd;

  /// No description provided for @shareChannelJoined.
  ///
  /// In en, this message translates to:
  /// **'Already on the radio'**
  String get shareChannelJoined;

  /// No description provided for @shareChannelConflict.
  ///
  /// In en, this message translates to:
  /// **'Name taken by another key'**
  String get shareChannelConflict;

  /// No description provided for @errNoFreeSlot.
  ///
  /// In en, this message translates to:
  /// **'The radio has no free channel slot. Delete a channel first.'**
  String get errNoFreeSlot;

  /// No description provided for @errChannelExists.
  ///
  /// In en, this message translates to:
  /// **'This channel is already on the radio.'**
  String get errChannelExists;

  /// No description provided for @errChannelChanged.
  ///
  /// In en, this message translates to:
  /// **'The radio has another channel in that slot now. Pull to refresh and try again.'**
  String get errChannelChanged;

  /// No description provided for @errChannelProtected.
  ///
  /// In en, this message translates to:
  /// **'The Public channel cannot be deleted.'**
  String get errChannelProtected;

  /// No description provided for @errRadioStarting.
  ///
  /// In en, this message translates to:
  /// **'The radio is starting (reading its channels). Try again in a moment.'**
  String get errRadioStarting;

  /// No description provided for @errInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'The server refused it: {reason}'**
  String errInvalidRequest(Object reason);

  /// No description provided for @regionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a region'**
  String get regionAdd;

  /// No description provided for @regionName.
  ///
  /// In en, this message translates to:
  /// **'Region name'**
  String get regionName;

  /// No description provided for @regionNameHint.
  ///
  /// In en, this message translates to:
  /// **'At most 30 bytes: letters, digits, -, \$, # and _ (e.g. pl, pl-ma).'**
  String get regionNameHint;

  /// No description provided for @regionIsDefault.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s default'**
  String get regionIsDefault;

  /// No description provided for @regionListEmpty.
  ///
  /// In en, this message translates to:
  /// **'This server has no regions yet.'**
  String get regionListEmpty;

  /// No description provided for @searchChats.
  ///
  /// In en, this message translates to:
  /// **'Search chats'**
  String get searchChats;

  /// No description provided for @chatSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get chatSort;

  /// No description provided for @chatSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent first'**
  String get chatSortRecent;

  /// No description provided for @chatSortName.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get chatSortName;

  /// No description provided for @noChatMatches.
  ///
  /// In en, this message translates to:
  /// **'No chat matches.'**
  String get noChatMatches;

  /// No description provided for @channelDeletedOneSlot.
  ///
  /// In en, this message translates to:
  /// **'{name} is in two slots of the radio: one was emptied, the channel stays.'**
  String channelDeletedOneSlot(Object name);

  /// No description provided for @channelNameExists.
  ///
  /// In en, this message translates to:
  /// **'The radio already has a channel called {name}. Pick another name.'**
  String channelNameExists(Object name);

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @notifyChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifyChannelTitle;

  /// No description provided for @notifyModeAll.
  ///
  /// In en, this message translates to:
  /// **'Every message'**
  String get notifyModeAll;

  /// No description provided for @notifyModeAllHint.
  ///
  /// In en, this message translates to:
  /// **'Each new message alerts.'**
  String get notifyModeAllHint;

  /// No description provided for @notifyModeAnyProfile.
  ///
  /// In en, this message translates to:
  /// **'Any of the profiles'**
  String get notifyModeAnyProfile;

  /// No description provided for @notifyModeAnyProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Alerts when a message passes at least one profile, also one added later.'**
  String get notifyModeAnyProfileHint;

  /// No description provided for @notifyModeAnyProfileNone.
  ///
  /// In en, this message translates to:
  /// **'There are no profiles, so every message alerts.'**
  String get notifyModeAnyProfileNone;

  /// No description provided for @notifyModeMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get notifyModeMuted;

  /// No description provided for @notifyModeMutedHint.
  ///
  /// In en, this message translates to:
  /// **'No alerts; unread messages are still counted.'**
  String get notifyModeMutedHint;

  /// No description provided for @notifyModeProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile: {name}'**
  String notifyModeProfile(Object name);

  /// No description provided for @notifySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get notifySaved;

  /// No description provided for @notifyProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification profiles'**
  String get notifyProfilesTitle;

  /// No description provided for @notifyProfilesManage.
  ///
  /// In en, this message translates to:
  /// **'Manage profiles'**
  String get notifyProfilesManage;

  /// No description provided for @notifyProfilesIntro.
  ///
  /// In en, this message translates to:
  /// **'A profile lets a busy channel alert only for some messages: ones that mention this radio, contain a word, or come from a sender. Profiles are kept on the server and shared by every device; pick one for a channel on its page. The server decides what alerts, so the phone, the web UI and the unread badges always agree.'**
  String get notifyProfilesIntro;

  /// No description provided for @notifyProfilesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No profiles yet.'**
  String get notifyProfilesEmpty;

  /// No description provided for @notifyProfilesViewerHint.
  ///
  /// In en, this message translates to:
  /// **'Only the server\'s owner can change profiles and channel notifications.'**
  String get notifyProfilesViewerHint;

  /// No description provided for @notifyProfileAdd.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get notifyProfileAdd;

  /// No description provided for @notifyProfileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get notifyProfileEdit;

  /// No description provided for @notifyProfileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get notifyProfileName;

  /// No description provided for @notifyProfileNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mentions only'**
  String get notifyProfileNameHint;

  /// No description provided for @notifyProfileMatch.
  ///
  /// In en, this message translates to:
  /// **'Alert when'**
  String get notifyProfileMatch;

  /// No description provided for @notifyMatchAny.
  ///
  /// In en, this message translates to:
  /// **'Any rule matches'**
  String get notifyMatchAny;

  /// No description provided for @notifyMatchAll.
  ///
  /// In en, this message translates to:
  /// **'All rules match'**
  String get notifyMatchAll;

  /// No description provided for @notifyProfileRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get notifyProfileRules;

  /// No description provided for @notifyRuleMention.
  ///
  /// In en, this message translates to:
  /// **'Mention'**
  String get notifyRuleMention;

  /// No description provided for @notifyRuleText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get notifyRuleText;

  /// No description provided for @notifyRuleSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get notifyRuleSender;

  /// No description provided for @notifyRuleMentionHint.
  ///
  /// In en, this message translates to:
  /// **'The message contains this radio\'s name.'**
  String get notifyRuleMentionHint;

  /// No description provided for @notifyRuleTextHint.
  ///
  /// In en, this message translates to:
  /// **'Word or phrase in the message'**
  String get notifyRuleTextHint;

  /// No description provided for @notifyRuleSenderHint.
  ///
  /// In en, this message translates to:
  /// **'Part of the sender\'s name'**
  String get notifyRuleSenderHint;

  /// No description provided for @notifyRuleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get notifyRuleAdd;

  /// No description provided for @notifyRuleRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove rule'**
  String get notifyRuleRemove;

  /// No description provided for @notifyProfileHelp.
  ///
  /// In en, this message translates to:
  /// **'Letter case and Polish accents do not matter (\"Krakow\" matches \"Kraków\").'**
  String get notifyProfileHelp;

  /// No description provided for @notifyRuleMentionShort.
  ///
  /// In en, this message translates to:
  /// **'mention'**
  String get notifyRuleMentionShort;

  /// No description provided for @notifyRuleTextShort.
  ///
  /// In en, this message translates to:
  /// **'text \"{value}\"'**
  String notifyRuleTextShort(Object value);

  /// No description provided for @notifyRuleSenderShort.
  ///
  /// In en, this message translates to:
  /// **'sender \"{value}\"'**
  String notifyRuleSenderShort(Object value);

  /// No description provided for @notifyJoinAny.
  ///
  /// In en, this message translates to:
  /// **' or '**
  String get notifyJoinAny;

  /// No description provided for @notifyJoinAll.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get notifyJoinAll;

  /// No description provided for @notifyProfileUsedBy.
  ///
  /// In en, this message translates to:
  /// **'Used by {count, plural, =1{1 channel} other{{count} channels}}'**
  String notifyProfileUsedBy(int count);

  /// No description provided for @notifyProfileNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the profile a name.'**
  String get notifyProfileNameMissing;

  /// No description provided for @notifyProfileNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The name may have at most {max} characters.'**
  String notifyProfileNameTooLong(int max);

  /// No description provided for @notifyProfileNoRules.
  ///
  /// In en, this message translates to:
  /// **'Add at least one rule.'**
  String get notifyProfileNoRules;

  /// No description provided for @notifyRuleValueMissing.
  ///
  /// In en, this message translates to:
  /// **'Fill in the text of every text and sender rule.'**
  String get notifyRuleValueMissing;

  /// No description provided for @notifyRuleValueTooLong.
  ///
  /// In en, this message translates to:
  /// **'A rule\'s text may have at most {max} characters.'**
  String notifyRuleValueTooLong(int max);

  /// No description provided for @notifyProfileExists.
  ///
  /// In en, this message translates to:
  /// **'Another profile has this name.'**
  String get notifyProfileExists;

  /// No description provided for @notifyProfilesTooMany.
  ///
  /// In en, this message translates to:
  /// **'The server keeps at most {max} profiles.'**
  String notifyProfilesTooMany(int max);

  /// No description provided for @notifyProfileDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String notifyProfileDeleteTitle(Object name);

  /// No description provided for @notifyProfileDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The profile is deleted on the server for every device.'**
  String get notifyProfileDeleteBody;

  /// No description provided for @notifyProfileDeleteUsed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 channel uses it and will} other{{count} channels use it and will}} alert for every message again.'**
  String notifyProfileDeleteUsed(int count);

  /// No description provided for @notifyProfileDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted.'**
  String notifyProfileDeleted(Object name);

  /// No description provided for @roomSettings.
  ///
  /// In en, this message translates to:
  /// **'Room settings'**
  String get roomSettings;

  /// No description provided for @roomMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get roomMute;

  /// No description provided for @roomMuteHint.
  ///
  /// In en, this message translates to:
  /// **'Posts do not alert (on every device of this server).'**
  String get roomMuteHint;

  /// No description provided for @roomAutoLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in automatically'**
  String get roomAutoLogin;

  /// No description provided for @roomAutoLoginHint.
  ///
  /// In en, this message translates to:
  /// **'The server logs in again after the radio reconnects, and from time to time.'**
  String get roomAutoLoginHint;

  /// No description provided for @roomAutoLoginNeedsPassword.
  ///
  /// In en, this message translates to:
  /// **'Needs a saved password.'**
  String get roomAutoLoginNeedsPassword;

  /// No description provided for @roomSavedPassword.
  ///
  /// In en, this message translates to:
  /// **'Saved password'**
  String get roomSavedPassword;

  /// No description provided for @roomPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on the server'**
  String get roomPasswordSaved;

  /// No description provided for @roomPasswordNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get roomPasswordNone;

  /// No description provided for @roomPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get roomPasswordSet;

  /// No description provided for @roomPasswordChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get roomPasswordChange;

  /// No description provided for @roomPasswordForget.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get roomPasswordForget;

  /// No description provided for @roomPasswordForgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the saved password of {name}?'**
  String roomPasswordForgetTitle(Object name);

  /// No description provided for @roomPasswordForgetBody.
  ///
  /// In en, this message translates to:
  /// **'The server will no longer keep it.'**
  String get roomPasswordForgetBody;

  /// No description provided for @roomPasswordForgetAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic login stops working.'**
  String get roomPasswordForgetAuto;

  /// No description provided for @roomPasswordForgotten.
  ///
  /// In en, this message translates to:
  /// **'Saved password removed.'**
  String get roomPasswordForgotten;

  /// No description provided for @roomPasswordStored.
  ///
  /// In en, this message translates to:
  /// **'Password saved.'**
  String get roomPasswordStored;

  /// No description provided for @roomPasswordSaveHint.
  ///
  /// In en, this message translates to:
  /// **'Kept by the server for logins; it is not checked now. The phone never stores it.'**
  String get roomPasswordSaveHint;

  /// No description provided for @roomViewers.
  ///
  /// In en, this message translates to:
  /// **'What viewers may do'**
  String get roomViewers;

  /// No description provided for @roomViewersHidden.
  ///
  /// In en, this message translates to:
  /// **'Nothing (hidden from them)'**
  String get roomViewersHidden;

  /// No description provided for @roomViewersRead.
  ///
  /// In en, this message translates to:
  /// **'Read posts'**
  String get roomViewersRead;

  /// No description provided for @roomViewersPost.
  ///
  /// In en, this message translates to:
  /// **'Read and post'**
  String get roomViewersPost;

  /// No description provided for @roomViewersPostHint.
  ///
  /// In en, this message translates to:
  /// **'Only while the server lets viewers send at all.'**
  String get roomViewersPostHint;

  /// No description provided for @searchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessages;

  /// No description provided for @searchMessagesFor.
  ///
  /// In en, this message translates to:
  /// **'Search messages for \"{query}\"'**
  String searchMessagesFor(Object query);

  /// No description provided for @searchInChat.
  ///
  /// In en, this message translates to:
  /// **'Search in this chat'**
  String get searchInChat;

  /// No description provided for @searchMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessagesHint;

  /// No description provided for @searchInChatHint.
  ///
  /// In en, this message translates to:
  /// **'Search in {name}'**
  String searchInChatHint(Object name);

  /// No description provided for @searchMessagesIntro.
  ///
  /// In en, this message translates to:
  /// **'Type words to find messages in every chat you can read. Every word must be in the message; the last one may be the start of a word. Letter case and accents do not matter.'**
  String get searchMessagesIntro;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get searchNoResults;

  /// No description provided for @searchMore.
  ///
  /// In en, this message translates to:
  /// **'More results'**
  String get searchMore;

  /// No description provided for @searchTruncated.
  ///
  /// In en, this message translates to:
  /// **'Part of the messages was not searched (it took too long). More or longer words help.'**
  String get searchTruncated;

  /// No description provided for @searchBusy.
  ///
  /// In en, this message translates to:
  /// **'The server is busy with other searches. Try again in a moment.'**
  String get searchBusy;

  /// No description provided for @searchInvalid.
  ///
  /// In en, this message translates to:
  /// **'The server cannot search for this. Try other words.'**
  String get searchInvalid;

  /// No description provided for @searchYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get searchYou;

  /// No description provided for @searchUnknownChat.
  ///
  /// In en, this message translates to:
  /// **'Unknown chat'**
  String get searchUnknownChat;

  /// No description provided for @searchNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'This message is too far back to open here.'**
  String get searchNotLoaded;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Paired devices'**
  String get devicesTitle;

  /// No description provided for @devicesIntro.
  ///
  /// In en, this message translates to:
  /// **'Apps paired with this server. Revoking a device ends its access at once; it has to be paired again.'**
  String get devicesIntro;

  /// No description provided for @devicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No paired devices.'**
  String get devicesEmpty;

  /// No description provided for @deviceThis.
  ///
  /// In en, this message translates to:
  /// **'this app'**
  String get deviceThis;

  /// No description provided for @deviceRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get deviceRoleOwner;

  /// No description provided for @deviceRoleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get deviceRoleViewer;

  /// No description provided for @deviceRoleOwnerHint.
  ///
  /// In en, this message translates to:
  /// **'Full control: sends, settings, the radio.'**
  String get deviceRoleOwnerHint;

  /// No description provided for @deviceRoleViewerHint.
  ///
  /// In en, this message translates to:
  /// **'Reads; sends only when the server lets viewers send.'**
  String get deviceRoleViewerHint;

  /// No description provided for @devicePairedCode.
  ///
  /// In en, this message translates to:
  /// **'paired with a code'**
  String get devicePairedCode;

  /// No description provided for @devicePairedPassword.
  ///
  /// In en, this message translates to:
  /// **'paired with the password'**
  String get devicePairedPassword;

  /// No description provided for @devicePairedDemo.
  ///
  /// In en, this message translates to:
  /// **'joined the demo'**
  String get devicePairedDemo;

  /// No description provided for @deviceLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen: {when}'**
  String deviceLastSeen(Object when);

  /// No description provided for @devicePairedOn.
  ///
  /// In en, this message translates to:
  /// **'Paired: {date}'**
  String devicePairedOn(Object date);

  /// No description provided for @deviceRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get deviceRevoke;

  /// No description provided for @deviceRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke {name}?'**
  String deviceRevokeTitle(Object name);

  /// No description provided for @deviceRevokeBody.
  ///
  /// In en, this message translates to:
  /// **'The device loses access at once and has to be paired again.'**
  String get deviceRevokeBody;

  /// No description provided for @deviceRevoked.
  ///
  /// In en, this message translates to:
  /// **'{name} revoked.'**
  String deviceRevoked(Object name);

  /// No description provided for @devicePairNew.
  ///
  /// In en, this message translates to:
  /// **'Pair a device'**
  String get devicePairNew;

  /// No description provided for @deviceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Anna\'s phone (optional)'**
  String get deviceNameHint;

  /// No description provided for @deviceRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get deviceRole;

  /// No description provided for @devicePairCreate.
  ///
  /// In en, this message translates to:
  /// **'Create code'**
  String get devicePairCreate;

  /// No description provided for @devicePairTitleOwner.
  ///
  /// In en, this message translates to:
  /// **'Pairing code (owner)'**
  String get devicePairTitleOwner;

  /// No description provided for @devicePairTitleViewer.
  ///
  /// In en, this message translates to:
  /// **'Pairing code (viewer)'**
  String get devicePairTitleViewer;

  /// No description provided for @devicePairCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get devicePairCode;

  /// No description provided for @devicePairExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Valid for {time}'**
  String devicePairExpiresIn(Object time);

  /// No description provided for @devicePairHint.
  ///
  /// In en, this message translates to:
  /// **'On the new device: add a server and scan this QR, or type the code. It works once.'**
  String get devicePairHint;

  /// No description provided for @devicePairExpired.
  ///
  /// In en, this message translates to:
  /// **'The code expired. Create a new one.'**
  String get devicePairExpired;

  /// No description provided for @devicePairCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel the code'**
  String get devicePairCancel;

  /// No description provided for @devicePaired.
  ///
  /// In en, this message translates to:
  /// **'The device is paired.'**
  String get devicePaired;

  /// No description provided for @notifyProfileUnknownRules.
  ///
  /// In en, this message translates to:
  /// **'Has rules this app does not know: edit it in the web UI.'**
  String get notifyProfileUnknownRules;

  /// No description provided for @routeMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Route on the map'**
  String get routeMapTitle;

  /// No description provided for @routeMapShow.
  ///
  /// In en, this message translates to:
  /// **'Show on the map'**
  String get routeMapShow;

  /// No description provided for @routeMapOtherCopies.
  ///
  /// In en, this message translates to:
  /// **'All paths'**
  String get routeMapOtherCopies;

  /// No description provided for @routeMapPaths.
  ///
  /// In en, this message translates to:
  /// **'Message paths ({count})'**
  String routeMapPaths(Object count);

  /// No description provided for @routeMapAllRepeaters.
  ///
  /// In en, this message translates to:
  /// **'All repeaters'**
  String get routeMapAllRepeaters;

  /// No description provided for @routeMapNoRouted.
  ///
  /// In en, this message translates to:
  /// **'No copy came through a repeater: there is no route to draw.'**
  String get routeMapNoRouted;

  /// No description provided for @routeMapNothingPlaced.
  ///
  /// In en, this message translates to:
  /// **'No hop of this copy has a known position.'**
  String get routeMapNothingPlaced;

  /// No description provided for @routeMapOwnNoPosition.
  ///
  /// In en, this message translates to:
  /// **'Your radio has no position: no line is drawn to or from it.'**
  String get routeMapOwnNoPosition;

  /// No description provided for @routeMapHint.
  ///
  /// In en, this message translates to:
  /// **'From the sender to your radio. Dashed: hops in between have no known position.'**
  String get routeMapHint;

  /// No description provided for @routeMapHintOwn.
  ///
  /// In en, this message translates to:
  /// **'From your radio and back to it. Dashed: hops in between have no known position.'**
  String get routeMapHintOwn;

  /// No description provided for @routeMapSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get routeMapSender;

  /// No description provided for @routeMapCandidates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 candidate} other{{count} candidates}}'**
  String routeMapCandidates(int count);

  /// No description provided for @routeMapUnknownPosition.
  ///
  /// In en, this message translates to:
  /// **'position unknown'**
  String get routeMapUnknownPosition;

  /// No description provided for @routeMapUnknownNode.
  ///
  /// In en, this message translates to:
  /// **'no known node'**
  String get routeMapUnknownNode;

  /// No description provided for @routeMapUnplaced.
  ///
  /// In en, this message translates to:
  /// **'{names}: no position'**
  String routeMapUnplaced(Object names);

  /// No description provided for @routeMapCandidateOf.
  ///
  /// In en, this message translates to:
  /// **'Candidate for hop {n} ({token})'**
  String routeMapCandidateOf(Object n, Object token);

  /// No description provided for @routeMapUsePick.
  ///
  /// In en, this message translates to:
  /// **'Use it for hop {n}'**
  String routeMapUsePick(Object n);

  /// No description provided for @routeMapUndoPick.
  ///
  /// In en, this message translates to:
  /// **'Undo this choice'**
  String get routeMapUndoPick;

  /// No description provided for @routeMapResetPicks.
  ///
  /// In en, this message translates to:
  /// **'Reset choices'**
  String get routeMapResetPicks;

  /// No description provided for @routeMapNotDrawn.
  ///
  /// In en, this message translates to:
  /// **'Not drawn: {count} (straight from the sender, or damaged)'**
  String routeMapNotDrawn(Object count);

  /// No description provided for @routeMapCopyRoute.
  ///
  /// In en, this message translates to:
  /// **'Copy the route'**
  String get routeMapCopyRoute;

  /// No description provided for @routeMapLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading contacts…'**
  String get routeMapLoading;

  /// No description provided for @traceMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Trace on the map'**
  String get traceMapTitle;

  /// No description provided for @traceMapHint.
  ///
  /// In en, this message translates to:
  /// **'Out from your radio and back. SNR: how each node heard the packet.'**
  String get traceMapHint;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover nearby nodes'**
  String get discoverTitle;

  /// No description provided for @discoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nodes that hear your radio directly'**
  String get discoverSubtitle;

  /// No description provided for @discoverHint.
  ///
  /// In en, this message translates to:
  /// **'Your radio asks on air; repeaters and sensors in direct range answer within 30 seconds. Companions, rooms and nodes further away do not answer.'**
  String get discoverHint;

  /// No description provided for @discoverStart.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverStart;

  /// No description provided for @discoverTypeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get discoverTypeAll;

  /// No description provided for @discoverNone.
  ///
  /// In en, this message translates to:
  /// **'No node answered.'**
  String get discoverNone;

  /// No description provided for @discoverFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 node answered} other{{count} nodes answered}}'**
  String discoverFound(int count);

  /// No description provided for @discoverSnr.
  ///
  /// In en, this message translates to:
  /// **'heard us: {there} · we heard: {back}'**
  String discoverSnr(Object there, Object back);

  /// No description provided for @discoverRssi.
  ///
  /// In en, this message translates to:
  /// **'RSSI {rssi} dBm'**
  String discoverRssi(Object rssi);

  /// No description provided for @discoverNotContact.
  ///
  /// In en, this message translates to:
  /// **'Not in contacts'**
  String get discoverNotContact;

  /// No description provided for @discoverKeyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Only the start of its key was sent'**
  String get discoverKeyPrefix;

  /// No description provided for @discoverMapNone.
  ///
  /// In en, this message translates to:
  /// **'None of them has a known position.'**
  String get discoverMapNone;

  /// No description provided for @discoverOnMap.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} on the map'**
  String discoverOnMap(Object shown, Object total);

  /// No description provided for @webUiSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get webUiSigningIn;

  /// No description provided for @webUiSignOnFailed.
  ///
  /// In en, this message translates to:
  /// **'Automatic sign-in failed ({reason}); the web UI\'s own login is shown.'**
  String webUiSignOnFailed(Object reason);

  /// No description provided for @webToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Web UI tools'**
  String get webToolsTitle;

  /// No description provided for @webPathAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'Path Analyzer'**
  String get webPathAnalyzer;

  /// No description provided for @webPathAnalyzerHint.
  ///
  /// In en, this message translates to:
  /// **'Routes, repeaters and statistics of the messages heard'**
  String get webPathAnalyzerHint;

  /// No description provided for @webArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get webArchive;

  /// No description provided for @webArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'Messages of one day'**
  String get webArchiveHint;

  /// No description provided for @webChannelArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'This channel\'s messages of one day (web UI)'**
  String get webChannelArchiveHint;

  /// No description provided for @webContactCleanup.
  ///
  /// In en, this message translates to:
  /// **'Contact cleanup'**
  String get webContactCleanup;

  /// No description provided for @webContactCleanupHint.
  ///
  /// In en, this message translates to:
  /// **'Remove old or unused contacts by filters'**
  String get webContactCleanupHint;

  /// No description provided for @webAnalyzerTemplates.
  ///
  /// In en, this message translates to:
  /// **'Analyzer links'**
  String get webAnalyzerTemplates;

  /// No description provided for @webAnalyzerTemplatesHint.
  ///
  /// In en, this message translates to:
  /// **'External packet analyzers opened from messages'**
  String get webAnalyzerTemplatesHint;

  /// No description provided for @webServerSection.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get webServerSection;

  /// No description provided for @webObserver.
  ///
  /// In en, this message translates to:
  /// **'Observer and MQTT'**
  String get webObserver;

  /// No description provided for @webObserverHint.
  ///
  /// In en, this message translates to:
  /// **'Sharing heard packets with mesh maps'**
  String get webObserverHint;

  /// No description provided for @webDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get webDiagnostics;

  /// No description provided for @webDiagnosticsHint.
  ///
  /// In en, this message translates to:
  /// **'Capture a diagnostic report'**
  String get webDiagnosticsHint;

  /// No description provided for @webSystemLog.
  ///
  /// In en, this message translates to:
  /// **'System log'**
  String get webSystemLog;

  /// No description provided for @webSystemLogHint.
  ///
  /// In en, this message translates to:
  /// **'The server\'s own log'**
  String get webSystemLogHint;

  /// No description provided for @webConsole.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get webConsole;

  /// No description provided for @webConsoleHint.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s command line'**
  String get webConsoleHint;

  /// No description provided for @webBackups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get webBackups;

  /// No description provided for @webBackupsHint.
  ///
  /// In en, this message translates to:
  /// **'Database backups: create, download, restore'**
  String get webBackupsHint;

  /// No description provided for @webUpdater.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get webUpdater;

  /// No description provided for @webUpdaterHint.
  ///
  /// In en, this message translates to:
  /// **'Server version and update check'**
  String get webUpdaterHint;

  /// No description provided for @webFullHint.
  ///
  /// In en, this message translates to:
  /// **'Everything, with the web UI\'s own menu'**
  String get webFullHint;

  /// No description provided for @webRoutesFrom.
  ///
  /// In en, this message translates to:
  /// **'Its messages\' routes (Path Analyzer)'**
  String get webRoutesFrom;

  /// No description provided for @searchChatsAndMessages.
  ///
  /// In en, this message translates to:
  /// **'Search chats and messages'**
  String get searchChatsAndMessages;

  /// No description provided for @searchSectionChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get searchSectionChats;

  /// No description provided for @searchSectionMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages in every chat'**
  String get searchSectionMessages;

  /// No description provided for @searchInChatIntro.
  ///
  /// In en, this message translates to:
  /// **'Type words to find messages in this chat. Every word must be in the message; the last one may be the start of a word. Letter case and accents do not matter.'**
  String get searchInChatIntro;

  /// No description provided for @chatFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get chatFilterUnread;

  /// No description provided for @chatFilterKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get chatFilterKind;

  /// No description provided for @chatFilterDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get chatFilterDirect;

  /// No description provided for @chatFilterChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get chatFilterChannels;

  /// No description provided for @chatFilterRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get chatFilterRooms;

  /// No description provided for @channelFavourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get channelFavourite;

  /// No description provided for @channelFavouriteHint.
  ///
  /// In en, this message translates to:
  /// **'Marked with a star in the chats list; the filter can show favourites only.'**
  String get channelFavouriteHint;

  /// No description provided for @chatSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get chatSortNewest;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required.'**
  String get fieldRequired;

  /// No description provided for @fieldInvalid.
  ///
  /// In en, this message translates to:
  /// **'Not a valid value.'**
  String get fieldInvalid;

  /// No description provided for @fieldOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Out of range.'**
  String get fieldOutOfRange;

  /// No description provided for @fieldNameTaken.
  ///
  /// In en, this message translates to:
  /// **'This name is taken.'**
  String get fieldNameTaken;

  /// No description provided for @analyzersTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzers'**
  String get analyzersTitle;

  /// No description provided for @analyzersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Packet analyzer links under channel messages'**
  String get analyzersSubtitle;

  /// No description provided for @analyzersIntro.
  ///
  /// In en, this message translates to:
  /// **'Packet analyzer services offered under a channel message. The URL must contain {placeholder}: it is replaced with the message\'s packet hash.'**
  String analyzersIntro(String placeholder);

  /// No description provided for @analyzersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No analyzers yet.'**
  String get analyzersEmpty;

  /// No description provided for @analyzersTip.
  ///
  /// In en, this message translates to:
  /// **'Star one analyzer to open it without being asked; with no star the app asks every time. Switched-off analyzers stay in the list but are not offered.'**
  String get analyzersTip;

  /// No description provided for @analyzersViewerHint.
  ///
  /// In en, this message translates to:
  /// **'Only the server\'s owner can change the analyzers.'**
  String get analyzersViewerHint;

  /// No description provided for @analyzerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add analyzer'**
  String get analyzerAdd;

  /// No description provided for @analyzerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit analyzer'**
  String get analyzerEdit;

  /// No description provided for @analyzerSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Mark as default'**
  String get analyzerSetDefault;

  /// No description provided for @analyzerClearDefault.
  ///
  /// In en, this message translates to:
  /// **'Clear default'**
  String get analyzerClearDefault;

  /// No description provided for @analyzerOff.
  ///
  /// In en, this message translates to:
  /// **'Switched off'**
  String get analyzerOff;

  /// No description provided for @analyzerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get analyzerName;

  /// No description provided for @analyzerNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. MarWoj Analyzer'**
  String get analyzerNameHint;

  /// No description provided for @analyzerUrl.
  ///
  /// In en, this message translates to:
  /// **'URL template'**
  String get analyzerUrl;

  /// No description provided for @analyzerUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Must contain {placeholder}.'**
  String analyzerUrlHint(String placeholder);

  /// No description provided for @analyzerUrlScheme.
  ///
  /// In en, this message translates to:
  /// **'The URL must start with http:// or https://.'**
  String get analyzerUrlScheme;

  /// No description provided for @analyzerUrlPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'The URL must contain {placeholder}.'**
  String analyzerUrlPlaceholder(String placeholder);

  /// No description provided for @analyzerEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get analyzerEnabled;

  /// No description provided for @analyzerEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Offered under channel messages.'**
  String get analyzerEnabledHint;

  /// No description provided for @analyzerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String analyzerDeleteTitle(String name);

  /// No description provided for @analyzerDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The analyzer is removed for every device of this server.'**
  String get analyzerDeleteBody;

  /// No description provided for @analyzerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\".'**
  String analyzerDeleted(String name);

  /// No description provided for @observerTitle.
  ///
  /// In en, this message translates to:
  /// **'Observer (MQTT)'**
  String get observerTitle;

  /// No description provided for @observerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Publish the packets the radio hears to MQTT brokers'**
  String get observerSubtitle;

  /// No description provided for @observerIntro.
  ///
  /// In en, this message translates to:
  /// **'The server publishes every mesh packet its radio hears to MQTT brokers (meshcore-packet-capture format, topics meshcore/IATA/KEY/packets), for letsmesh-style packet analyzers.'**
  String get observerIntro;

  /// No description provided for @observerEnable.
  ///
  /// In en, this message translates to:
  /// **'Observer'**
  String get observerEnable;

  /// No description provided for @observerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get observerOff;

  /// No description provided for @observerRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get observerRunning;

  /// No description provided for @observerWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get observerWaiting;

  /// No description provided for @observerCounters.
  ///
  /// In en, this message translates to:
  /// **'Packets captured: {seen}, published: {published}'**
  String observerCounters(int seen, int published);

  /// No description provided for @observerIata.
  ///
  /// In en, this message translates to:
  /// **'Location code (IATA)'**
  String get observerIata;

  /// No description provided for @observerIataHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. KRK'**
  String get observerIataHint;

  /// No description provided for @observerIataHelp.
  ///
  /// In en, this message translates to:
  /// **'Three letters, used in the MQTT topics. Empty: the flat meshcore/packets topics.'**
  String get observerIataHelp;

  /// No description provided for @observerIataNone.
  ///
  /// In en, this message translates to:
  /// **'None (flat topics)'**
  String get observerIataNone;

  /// No description provided for @observerIataInvalid.
  ///
  /// In en, this message translates to:
  /// **'Empty or exactly 3 letters.'**
  String get observerIataInvalid;

  /// No description provided for @observerAdvert.
  ///
  /// In en, this message translates to:
  /// **'Flood advert interval'**
  String get observerAdvert;

  /// No description provided for @observerAdvertHelp.
  ///
  /// In en, this message translates to:
  /// **'Hours between scheduled flood adverts, 0 to 8760. 0: none.'**
  String get observerAdvertHelp;

  /// No description provided for @observerAdvertOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get observerAdvertOff;

  /// No description provided for @observerAdvertEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {hours} h'**
  String observerAdvertEvery(int hours);

  /// No description provided for @observerAdvertInvalid.
  ///
  /// In en, this message translates to:
  /// **'A whole number from 0 to 8760.'**
  String get observerAdvertInvalid;

  /// No description provided for @observerBrokers.
  ///
  /// In en, this message translates to:
  /// **'MQTT brokers'**
  String get observerBrokers;

  /// No description provided for @observerBrokersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No brokers yet.'**
  String get observerBrokersEmpty;

  /// No description provided for @observerBrokerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add broker'**
  String get observerBrokerAdd;

  /// No description provided for @observerBrokerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit broker'**
  String get observerBrokerEdit;

  /// No description provided for @observerBrokerConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get observerBrokerConnected;

  /// No description provided for @observerBrokerError.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get observerBrokerError;

  /// No description provided for @observerBrokerOffline.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get observerBrokerOffline;

  /// No description provided for @observerBrokerIdle.
  ///
  /// In en, this message translates to:
  /// **'Observer off'**
  String get observerBrokerIdle;

  /// No description provided for @observerBrokerOff.
  ///
  /// In en, this message translates to:
  /// **'Switched off'**
  String get observerBrokerOff;

  /// No description provided for @observerTokenTag.
  ///
  /// In en, this message translates to:
  /// **'token'**
  String get observerTokenTag;

  /// No description provided for @observerBrokerType.
  ///
  /// In en, this message translates to:
  /// **'Broker type'**
  String get observerBrokerType;

  /// No description provided for @observerBrokerCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom (host, port, login)'**
  String get observerBrokerCustom;

  /// No description provided for @observerPresetToken.
  ///
  /// In en, this message translates to:
  /// **'No login or password: the broker accepts a token the radio signs with its own key. Host, port and TLS are set by the server.'**
  String get observerPresetToken;

  /// No description provided for @observerPresetIataRequired.
  ///
  /// In en, this message translates to:
  /// **'This broker needs a location code (IATA). Set it on the observer page, otherwise the broker stays inactive.'**
  String get observerPresetIataRequired;

  /// No description provided for @observerPresetApproval.
  ///
  /// In en, this message translates to:
  /// **'This broker may need your node approved: send the node\'s public key below to {contact}.'**
  String observerPresetApproval(String contact);

  /// No description provided for @observerPresetKeyUnknown.
  ///
  /// In en, this message translates to:
  /// **'(connect the radio to see its key)'**
  String get observerPresetKeyUnknown;

  /// No description provided for @observerPresetUnknown.
  ///
  /// In en, this message translates to:
  /// **'This server does not know the broker type.'**
  String get observerPresetUnknown;

  /// No description provided for @observerBrokerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get observerBrokerName;

  /// No description provided for @observerBrokerNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My MQTT server'**
  String get observerBrokerNameHint;

  /// No description provided for @observerHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get observerHost;

  /// No description provided for @observerPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get observerPort;

  /// No description provided for @observerPortInvalid.
  ///
  /// In en, this message translates to:
  /// **'1 to 65535.'**
  String get observerPortInvalid;

  /// No description provided for @observerPortsHint.
  ///
  /// In en, this message translates to:
  /// **'Typical ports: 1883 (plain), 8883 (TLS).'**
  String get observerPortsHint;

  /// No description provided for @observerUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get observerUsername;

  /// No description provided for @observerPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get observerPassword;

  /// No description provided for @observerPasswordKeep.
  ///
  /// In en, this message translates to:
  /// **'A password is stored. Leave this empty to keep it.'**
  String get observerPasswordKeep;

  /// No description provided for @observerPasswordClear.
  ///
  /// In en, this message translates to:
  /// **'Remove the stored password'**
  String get observerPasswordClear;

  /// No description provided for @observerUseTls.
  ///
  /// In en, this message translates to:
  /// **'Use TLS'**
  String get observerUseTls;

  /// No description provided for @observerVerifyTls.
  ///
  /// In en, this message translates to:
  /// **'Verify the TLS certificate'**
  String get observerVerifyTls;

  /// No description provided for @observerBrokerEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get observerBrokerEnabled;

  /// No description provided for @observerBrokerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String observerBrokerDeleteTitle(String name);

  /// No description provided for @observerBrokerDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The server stops publishing to this broker.'**
  String get observerBrokerDeleteBody;

  /// No description provided for @observerBrokerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\".'**
  String observerBrokerDeleted(String name);

  /// No description provided for @chatsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get chatsMarkAllRead;

  /// No description provided for @chatsMarkAllReadTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read?'**
  String get chatsMarkAllReadTitle;

  /// No description provided for @chatsMarkAllReadBody.
  ///
  /// In en, this message translates to:
  /// **'Clears the unread count of the chats the list shows now (the filter applies). Chats with unread messages: {count}.'**
  String chatsMarkAllReadBody(int count);

  /// No description provided for @chatMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get chatMarkRead;

  /// No description provided for @chatsNothingUnread.
  ///
  /// In en, this message translates to:
  /// **'Nothing unread in the list.'**
  String get chatsNothingUnread;

  /// No description provided for @chatsMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'Marked as read: {count}'**
  String chatsMarkedRead(int count);

  /// No description provided for @chatsMarkReadFailed.
  ///
  /// In en, this message translates to:
  /// **'{failed} of {total} chats could not be marked read: {error}'**
  String chatsMarkReadFailed(int failed, int total, String error);

  /// No description provided for @channelPublicNoDelete.
  ///
  /// In en, this message translates to:
  /// **'The Public channel cannot be deleted.'**
  String get channelPublicNoDelete;

  /// No description provided for @pushUnblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}?'**
  String pushUnblockTitle(String name);

  /// No description provided for @pushUnblockBody.
  ///
  /// In en, this message translates to:
  /// **'A blocked contact cannot be on the radio. Putting it there unblocks it; its messages come back with the next sync.'**
  String get pushUnblockBody;

  /// No description provided for @pushUnblockOk.
  ///
  /// In en, this message translates to:
  /// **'Unblock and put on the radio'**
  String get pushUnblockOk;

  /// No description provided for @pushedToRadioCleared.
  ///
  /// In en, this message translates to:
  /// **'Put on the radio (no longer ignored or blocked)'**
  String get pushedToRadioCleared;

  /// No description provided for @consoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Command line'**
  String get consoleTitle;

  /// No description provided for @consoleHint.
  ///
  /// In en, this message translates to:
  /// **'Commands to the repeater, with a history'**
  String get consoleHint;

  /// No description provided for @consoleIntro.
  ///
  /// In en, this message translates to:
  /// **'Commands go to {name} exactly as typed, custom ones too. They need an admin login. Tap a command to edit it again.'**
  String consoleIntro(String name);

  /// No description provided for @consoleInputHint.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get consoleInputHint;

  /// No description provided for @consoleWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the reply…'**
  String get consoleWaiting;

  /// No description provided for @consoleEmptyReply.
  ///
  /// In en, this message translates to:
  /// **'(empty reply)'**
  String get consoleEmptyReply;

  /// No description provided for @consoleNotWaited.
  ///
  /// In en, this message translates to:
  /// **'Sent; the reply was not waited for'**
  String get consoleNotWaited;

  /// No description provided for @consoleElapsed.
  ///
  /// In en, this message translates to:
  /// **'{s} s'**
  String consoleElapsed(String s);

  /// No description provided for @consoleHistory.
  ///
  /// In en, this message translates to:
  /// **'Command history'**
  String get consoleHistory;

  /// No description provided for @consoleHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No commands yet.'**
  String get consoleHistoryEmpty;

  /// No description provided for @consoleClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear the command history'**
  String get consoleClearHistory;

  /// No description provided for @consoleClearHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'The commands saved on this phone for this repeater are removed. The console window stays.'**
  String get consoleClearHistoryBody;

  /// No description provided for @consoleClearOutput.
  ///
  /// In en, this message translates to:
  /// **'Clear the console window'**
  String get consoleClearOutput;

  /// No description provided for @consoleTooLong.
  ///
  /// In en, this message translates to:
  /// **'A command can have at most {max} bytes.'**
  String consoleTooLong(int max);

  /// No description provided for @consoleConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm with the name'**
  String get consoleConfirmTitle;

  /// No description provided for @consoleConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The repeater may not come back from this command: it may switch off, become unreachable or get another key. To send it, type the repeater\'s name: {name}'**
  String consoleConfirmBody(String name);

  /// No description provided for @consoleConfirmNoName.
  ///
  /// In en, this message translates to:
  /// **'This repeater has no name to confirm with, so this command cannot be sent.'**
  String get consoleConfirmNoName;

  /// No description provided for @consoleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeater name'**
  String get consoleNameLabel;

  /// No description provided for @consoleFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favourite commands'**
  String get consoleFavorites;

  /// No description provided for @consoleFavoritesHint.
  ///
  /// In en, this message translates to:
  /// **'The chips under the console window of every repeater. Hold a command and drag it to change the order.'**
  String get consoleFavoritesHint;

  /// No description provided for @consoleFavoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get consoleFavoriteAdd;

  /// No description provided for @consoleFavoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get consoleFavoriteRemove;

  /// No description provided for @consoleFavoritesReset.
  ///
  /// In en, this message translates to:
  /// **'Restore the defaults'**
  String get consoleFavoritesReset;

  /// No description provided for @consoleFavoritesNone.
  ///
  /// In en, this message translates to:
  /// **'No favourite commands.'**
  String get consoleFavoritesNone;

  /// No description provided for @consoleFavoriteNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added: it is on the list already, or the list has {max} commands.'**
  String consoleFavoriteNotAdded(int max);

  /// No description provided for @neighboursTitle.
  ///
  /// In en, this message translates to:
  /// **'Neighbours'**
  String get neighboursTitle;

  /// No description provided for @neighboursHint.
  ///
  /// In en, this message translates to:
  /// **'Nodes it hears directly'**
  String get neighboursHint;

  /// No description provided for @neighboursLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'Long lists come in pages and can take a while.'**
  String get neighboursLoadingHint;

  /// No description provided for @neighboursCount.
  ///
  /// In en, this message translates to:
  /// **'Neighbours: {count}'**
  String neighboursCount(int count);

  /// No description provided for @neighboursPartial.
  ///
  /// In en, this message translates to:
  /// **'{count} read, the other answers were lost'**
  String neighboursPartial(int count);

  /// No description provided for @neighboursNone.
  ///
  /// In en, this message translates to:
  /// **'No neighbours reported yet.'**
  String get neighboursNone;

  /// No description provided for @neighboursNoneHint.
  ///
  /// In en, this message translates to:
  /// **'A repeater learns its neighbours from the zero-hop adverts of other repeaters.'**
  String get neighboursNoneHint;

  /// No description provided for @neighbourHeard.
  ///
  /// In en, this message translates to:
  /// **'Heard'**
  String get neighbourHeard;

  /// No description provided for @neighbourHeardAgo.
  ///
  /// In en, this message translates to:
  /// **'heard {d} ago'**
  String neighbourHeardAgo(String d);

  /// No description provided for @neighbourKeyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Key prefix'**
  String get neighbourKeyPrefix;

  /// No description provided for @neighbourPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get neighbourPosition;

  /// No description provided for @neighbourOpenContact.
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get neighbourOpenContact;

  /// No description provided for @neighbourRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from the list'**
  String get neighbourRemove;

  /// No description provided for @neighbourRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String neighbourRemoveTitle(String name);

  /// No description provided for @neighbourRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The list lives on the repeater: a removed neighbour comes back as soon as it is heard again.'**
  String get neighbourRemoveBody;

  /// No description provided for @neighbourRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from the neighbour list.'**
  String neighbourRemoved(String name);

  /// No description provided for @neighboursRemoveAll.
  ///
  /// In en, this message translates to:
  /// **'Remove all neighbours'**
  String get neighboursRemoveAll;

  /// No description provided for @neighboursRemoveAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove all neighbours of {name}?'**
  String neighboursRemoveAllTitle(String name);

  /// No description provided for @neighboursRemoveAllBody.
  ///
  /// In en, this message translates to:
  /// **'The list lives on the repeater and is emptied. Neighbours come back as soon as they are heard again.'**
  String get neighboursRemoveAllBody;

  /// No description provided for @neighboursRemovedAll.
  ///
  /// In en, this message translates to:
  /// **'Neighbour list cleared.'**
  String get neighboursRemovedAll;

  /// No description provided for @neighboursRemoving.
  ///
  /// In en, this message translates to:
  /// **'Removing…'**
  String get neighboursRemoving;

  /// No description provided for @neighboursDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover neighbours'**
  String get neighboursDiscover;

  /// No description provided for @neighboursDiscovering.
  ///
  /// In en, this message translates to:
  /// **'Sending the discovery request…'**
  String get neighboursDiscovering;

  /// No description provided for @neighboursDiscoverSent.
  ///
  /// In en, this message translates to:
  /// **'Discovery request sent. Nearby repeaters can take up to 60 seconds to answer: refresh the list to see new neighbours.'**
  String get neighboursDiscoverSent;

  /// No description provided for @neighboursOnMap.
  ///
  /// In en, this message translates to:
  /// **'On the map: {placed} of {total} (the others have no known position)'**
  String neighboursOnMap(int placed, int total);

  /// No description provided for @neighboursMapNoCenter.
  ///
  /// In en, this message translates to:
  /// **'The repeater has no known position: no lines to it.'**
  String get neighboursMapNoCenter;

  /// No description provided for @repeaterOutcomeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The repeater does not know this command.'**
  String get repeaterOutcomeUnsupported;

  /// No description provided for @repeaterOutcomeRefused.
  ///
  /// In en, this message translates to:
  /// **'The repeater refused: {message}'**
  String repeaterOutcomeRefused(String message);

  /// No description provided for @repeaterOutcomeUnclear.
  ///
  /// In en, this message translates to:
  /// **'The repeater answered: {message}. Refresh to see whether it was done.'**
  String repeaterOutcomeUnclear(String message);

  /// No description provided for @neighbourAgo.
  ///
  /// In en, this message translates to:
  /// **'{d} ago'**
  String neighbourAgo(String d);

  /// No description provided for @neighboursExport.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get neighboursExport;

  /// No description provided for @neighboursExportSubject.
  ///
  /// In en, this message translates to:
  /// **'Neighbours of {name}'**
  String neighboursExportSubject(String name);

  /// No description provided for @rsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get rsTitle;

  /// No description provided for @rsHint.
  ///
  /// In en, this message translates to:
  /// **'Name, radio, adverts, passwords'**
  String get rsHint;

  /// No description provided for @rsIntro.
  ///
  /// In en, this message translates to:
  /// **'Nothing is read until you ask: every field is one trip over the mesh. Values from an earlier read say when they were read. Tap a value to change it, hold it for help. Only what you change is written.'**
  String get rsIntro;

  /// No description provided for @rsGroupIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get rsGroupIdentity;

  /// No description provided for @rsGroupPasswords.
  ///
  /// In en, this message translates to:
  /// **'Passwords'**
  String get rsGroupPasswords;

  /// No description provided for @rsGroupRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get rsGroupRadio;

  /// No description provided for @rsGroupAdverts.
  ///
  /// In en, this message translates to:
  /// **'Adverts and flooding'**
  String get rsGroupAdverts;

  /// No description provided for @rsGroupRepeating.
  ///
  /// In en, this message translates to:
  /// **'Repeating'**
  String get rsGroupRepeating;

  /// No description provided for @rsGroupAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get rsGroupAdvanced;

  /// No description provided for @rsName.
  ///
  /// In en, this message translates to:
  /// **'Repeater name'**
  String get rsName;

  /// No description provided for @rsNameHelp.
  ///
  /// In en, this message translates to:
  /// **'The name this repeater advertises to the mesh and shows up under in contact lists. The firmware rejects unusual characters. Others see the new name after the repeater\'s next advert. At most 31 bytes.'**
  String get rsNameHelp;

  /// No description provided for @rsLat.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get rsLat;

  /// No description provided for @rsLon.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get rsLon;

  /// No description provided for @rsPositionHelp.
  ///
  /// In en, this message translates to:
  /// **'Decimal degrees, sent out with the repeater\'s adverts and used to place it on maps. Pick on map fills both in.'**
  String get rsPositionHelp;

  /// No description provided for @rsPickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get rsPickOnMap;

  /// No description provided for @rsUsePosition.
  ///
  /// In en, this message translates to:
  /// **'Use this position'**
  String get rsUsePosition;

  /// No description provided for @rsOwnerInfo.
  ///
  /// In en, this message translates to:
  /// **'Owner info'**
  String get rsOwnerInfo;

  /// No description provided for @rsOwnerInfoHelp.
  ///
  /// In en, this message translates to:
  /// **'Free-form operator or contact info shown to clients. Several lines allowed; it may be empty.'**
  String get rsOwnerInfoHelp;

  /// No description provided for @rsPassword.
  ///
  /// In en, this message translates to:
  /// **'Admin password'**
  String get rsPassword;

  /// No description provided for @rsPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Write-only: the current password is never shown. Changing it does not log out sessions already open. At most 15 bytes, no blanks at the start or end.'**
  String get rsPasswordHelp;

  /// No description provided for @rsPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get rsPasswordAgain;

  /// No description provided for @rsGuestPassword.
  ///
  /// In en, this message translates to:
  /// **'Guest password'**
  String get rsGuestPassword;

  /// No description provided for @rsGuestPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Password for read-only guest logins. At most 15 bytes. It is not kept on the phone.'**
  String get rsGuestPasswordHelp;

  /// No description provided for @rsRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio parameters'**
  String get rsRadio;

  /// No description provided for @rsRadioHelp.
  ///
  /// In en, this message translates to:
  /// **'Frequency in MHz, bandwidth in kHz, spreading factor and coding rate. They must match the rest of your mesh exactly, or the repeater becomes invisible to it, to you too. Firmware limits: 150–2500 MHz, 7–500 kHz, SF 5–12, CR 5–8. Takes effect after a reboot.'**
  String get rsRadioHelp;

  /// No description provided for @rsRadioNote.
  ///
  /// In en, this message translates to:
  /// **'Frequency, bandwidth, SF and CR take effect after a reboot. TX power applies at once.'**
  String get rsRadioNote;

  /// No description provided for @rsFreq.
  ///
  /// In en, this message translates to:
  /// **'Frequency (MHz)'**
  String get rsFreq;

  /// No description provided for @rsBw.
  ///
  /// In en, this message translates to:
  /// **'Bandwidth (kHz)'**
  String get rsBw;

  /// No description provided for @rsSf.
  ///
  /// In en, this message translates to:
  /// **'Spreading factor (SF)'**
  String get rsSf;

  /// No description provided for @rsCr.
  ///
  /// In en, this message translates to:
  /// **'Coding rate (CR)'**
  String get rsCr;

  /// No description provided for @rsTx.
  ///
  /// In en, this message translates to:
  /// **'TX power (dBm)'**
  String get rsTx;

  /// No description provided for @rsTxHelp.
  ///
  /// In en, this message translates to:
  /// **'Transmit power in dBm, 0–30. The usable range depends on the board and on the power limits where the repeater stands. Takes effect at once.'**
  String get rsTxHelp;

  /// No description provided for @rsRxgain.
  ///
  /// In en, this message translates to:
  /// **'RX boosted gain'**
  String get rsRxgain;

  /// No description provided for @rsRxgainHelp.
  ///
  /// In en, this message translates to:
  /// **'Boosted LNA gain on receive: a little more sensitivity for slightly higher current draw. Not every radio chip has it: nodes without it report the field as not supported.'**
  String get rsRxgainHelp;

  /// No description provided for @rsAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Local advert interval (minutes)'**
  String get rsAdvertInterval;

  /// No description provided for @rsAdvertIntervalHelp.
  ///
  /// In en, this message translates to:
  /// **'The firmware takes 60–240 minutes, or 0 to switch it off.'**
  String get rsAdvertIntervalHelp;

  /// No description provided for @rsFloodAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Flood advert interval (hours)'**
  String get rsFloodAdvertInterval;

  /// No description provided for @rsFloodAdvertIntervalHelp.
  ///
  /// In en, this message translates to:
  /// **'How often the repeater floods its advert across the whole mesh, in hours. The firmware takes 3–168, or 0 to stop. Every one reaches the entire network, so a short interval costs everybody airtime.'**
  String get rsFloodAdvertIntervalHelp;

  /// No description provided for @rsFloodMax.
  ///
  /// In en, this message translates to:
  /// **'Max flood hops'**
  String get rsFloodMax;

  /// No description provided for @rsFloodMaxHelp.
  ///
  /// In en, this message translates to:
  /// **'Hop limit for every flood packet the repeater forwards: one that has passed this many hops is dropped. Default 64. The two narrower limits apply on top of it.'**
  String get rsFloodMaxHelp;

  /// No description provided for @rsFloodMaxUnscoped.
  ///
  /// In en, this message translates to:
  /// **'Max flood hops (unscoped)'**
  String get rsFloodMaxUnscoped;

  /// No description provided for @rsFloodMaxUnscopedHelp.
  ///
  /// In en, this message translates to:
  /// **'Hop limit for flood packets without a region scope. Default 64.'**
  String get rsFloodMaxUnscopedHelp;

  /// No description provided for @rsFloodMaxAdvert.
  ///
  /// In en, this message translates to:
  /// **'Max flood hops (adverts)'**
  String get rsFloodMaxAdvert;

  /// No description provided for @rsFloodMaxAdvertHelp.
  ///
  /// In en, this message translates to:
  /// **'Hop limit for flooded adverts only. Default 8.'**
  String get rsFloodMaxAdvertHelp;

  /// No description provided for @rsRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat packets'**
  String get rsRepeat;

  /// No description provided for @rsRepeatHelp.
  ///
  /// In en, this message translates to:
  /// **'The master switch for forwarding. Off: the node stops repeating other people\'s packets; it still advertises itself and answers admin commands.'**
  String get rsRepeatHelp;

  /// No description provided for @rsAllowReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Allow read-only (guest) access'**
  String get rsAllowReadOnly;

  /// No description provided for @rsAllowReadOnlyHelp.
  ///
  /// In en, this message translates to:
  /// **'Lets anyone log in with the guest password to see status and settings, changing nothing.'**
  String get rsAllowReadOnlyHelp;

  /// No description provided for @rsMultiAcks.
  ///
  /// In en, this message translates to:
  /// **'Send multiple ACKs'**
  String get rsMultiAcks;

  /// No description provided for @rsMultiAcksHelp.
  ///
  /// In en, this message translates to:
  /// **'Off sends one acknowledgement for a packet it delivers, on sends it twice: it gets through more often at the cost of airtime.'**
  String get rsMultiAcksHelp;

  /// No description provided for @rsLoopDetect.
  ///
  /// In en, this message translates to:
  /// **'Loop detection'**
  String get rsLoopDetect;

  /// No description provided for @rsLoopDetectHelp.
  ///
  /// In en, this message translates to:
  /// **'Drops flood packets that keep coming back to this node, which is what a routing loop looks like from here. Stricter levels catch a loop sooner but also drop a genuine packet that went a long way round sooner.'**
  String get rsLoopDetectHelp;

  /// No description provided for @rsDutycycle.
  ///
  /// In en, this message translates to:
  /// **'Duty cycle (%)'**
  String get rsDutycycle;

  /// No description provided for @rsDutycycleHelp.
  ///
  /// In en, this message translates to:
  /// **'The largest share of time the repeater may spend transmitting, 1–100 %. 100 means no throttling.'**
  String get rsDutycycleHelp;

  /// No description provided for @rsPathHashMode.
  ///
  /// In en, this message translates to:
  /// **'Path hash mode (0–2)'**
  String get rsPathHashMode;

  /// No description provided for @rsPathHashModeHelp.
  ///
  /// In en, this message translates to:
  /// **'Bytes per hop in the paths this repeater builds: 0 = 1 byte (most prefix collisions), 1 = 2 bytes, 2 = 3 bytes (fewest).'**
  String get rsPathHashModeHelp;

  /// No description provided for @rsRxdelay.
  ///
  /// In en, this message translates to:
  /// **'RX delay base (0–20)'**
  String get rsRxdelay;

  /// No description provided for @rsRxdelayHelp.
  ///
  /// In en, this message translates to:
  /// **'Staggers the repeating of flood packets by reception quality: a node that heard a packet well repeats it sooner. 0 switches it off (the firmware default).'**
  String get rsRxdelayHelp;

  /// No description provided for @rsTxdelay.
  ///
  /// In en, this message translates to:
  /// **'TX delay factor (0–2)'**
  String get rsTxdelay;

  /// No description provided for @rsTxdelayHelp.
  ///
  /// In en, this message translates to:
  /// **'Random wait before repeating a flood packet, as a multiple of its airtime, so neighbouring repeaters do not collide. 0 repeats at once.'**
  String get rsTxdelayHelp;

  /// No description provided for @rsDirectTxdelay.
  ///
  /// In en, this message translates to:
  /// **'Direct TX delay factor (0–2)'**
  String get rsDirectTxdelay;

  /// No description provided for @rsDirectTxdelayHelp.
  ///
  /// In en, this message translates to:
  /// **'The same wait for packets repeated along a known direct route. Usually lower than the flood one.'**
  String get rsDirectTxdelayHelp;

  /// No description provided for @rsIntThresh.
  ///
  /// In en, this message translates to:
  /// **'Interference threshold (dB)'**
  String get rsIntThresh;

  /// No description provided for @rsIntThreshHelp.
  ///
  /// In en, this message translates to:
  /// **'dB above the noise floor: while the repeater hears something stronger it treats the channel as busy and waits. 0 switches the check off.'**
  String get rsIntThreshHelp;

  /// No description provided for @rsAgcReset.
  ///
  /// In en, this message translates to:
  /// **'AGC reset interval'**
  String get rsAgcReset;

  /// No description provided for @rsAgcResetHelp.
  ///
  /// In en, this message translates to:
  /// **'A multiple of 4; 0 switches periodic AGC resets off.'**
  String get rsAgcResetHelp;

  /// No description provided for @rsCad.
  ///
  /// In en, this message translates to:
  /// **'Channel activity detection (CAD)'**
  String get rsCad;

  /// No description provided for @rsCadHelp.
  ///
  /// In en, this message translates to:
  /// **'The radio checks whether the channel is busy before transmitting and waits if it is. Firmware 1.17 or newer.'**
  String get rsCadHelp;

  /// No description provided for @rsCliName.
  ///
  /// In en, this message translates to:
  /// **'In the command line: {key}'**
  String rsCliName(String key);

  /// No description provided for @rsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get rsOn;

  /// No description provided for @rsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get rsOff;

  /// No description provided for @rsNotRead.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get rsNotRead;

  /// No description provided for @rsWriteOnly.
  ///
  /// In en, this message translates to:
  /// **'Write-only, never shown'**
  String get rsWriteOnly;

  /// No description provided for @rsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported by this repeater'**
  String get rsUnsupported;

  /// No description provided for @rsReadEarlier.
  ///
  /// In en, this message translates to:
  /// **'From an earlier read ({when}), may be out of date'**
  String rsReadEarlier(String when);

  /// No description provided for @rsChangedTo.
  ///
  /// In en, this message translates to:
  /// **'New: {value}'**
  String rsChangedTo(String value);

  /// No description provided for @rsReadNoReply.
  ///
  /// In en, this message translates to:
  /// **'Not read: no reply'**
  String get rsReadNoReply;

  /// No description provided for @rsReadNotTried.
  ///
  /// In en, this message translates to:
  /// **'Not read: an earlier field got no reply'**
  String get rsReadNotTried;

  /// No description provided for @rsReadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Not read: cancelled'**
  String get rsReadCancelled;

  /// No description provided for @rsReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Not read ({code})'**
  String rsReadFailed(String code);

  /// No description provided for @rsReadFailedSome.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field was not read.} other{{count} fields were not read.}}'**
  String rsReadFailedSome(int count);

  /// No description provided for @rsReadAgain.
  ///
  /// In en, this message translates to:
  /// **'Read them'**
  String get rsReadAgain;

  /// No description provided for @rsReadGroup.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get rsReadGroup;

  /// No description provided for @rsReadAll.
  ///
  /// In en, this message translates to:
  /// **'Read all'**
  String get rsReadAll;

  /// No description provided for @rsReadField.
  ///
  /// In en, this message translates to:
  /// **'Read this field'**
  String get rsReadField;

  /// No description provided for @rsReading.
  ///
  /// In en, this message translates to:
  /// **'Reading {count, plural, =1{1 field} other{{count} fields}}…'**
  String rsReading(int count);

  /// No description provided for @rsReadingStep.
  ///
  /// In en, this message translates to:
  /// **'Read {done} of {total}: {field}'**
  String rsReadingStep(int done, int total, String field);

  /// No description provided for @rsReadingHint.
  ///
  /// In en, this message translates to:
  /// **'One trip over the mesh per field, up to 30 s each.'**
  String get rsReadingHint;

  /// No description provided for @rsWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing {count, plural, =1{1 field} other{{count} fields}}…'**
  String rsWriting(int count);

  /// No description provided for @rsWritingStep.
  ///
  /// In en, this message translates to:
  /// **'Written {done} of {total}: {field}'**
  String rsWritingStep(int done, int total, String field);

  /// No description provided for @rsActing.
  ///
  /// In en, this message translates to:
  /// **'Sending the command…'**
  String get rsActing;

  /// No description provided for @rsWritten.
  ///
  /// In en, this message translates to:
  /// **'Written'**
  String get rsWritten;

  /// No description provided for @rsWrittenReboot.
  ///
  /// In en, this message translates to:
  /// **'Written: takes effect after a reboot'**
  String get rsWrittenReboot;

  /// No description provided for @rsWriteUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported by this repeater (it may be stored all the same)'**
  String get rsWriteUnsupported;

  /// No description provided for @rsWriteNoReply.
  ///
  /// In en, this message translates to:
  /// **'No reply: it may have been written. Read it again to see.'**
  String get rsWriteNoReply;

  /// No description provided for @rsWriteNoReplyPassword.
  ///
  /// In en, this message translates to:
  /// **'No reply: the admin password may have changed. At the next login try the new one first.'**
  String get rsWriteNoReplyPassword;

  /// No description provided for @rsWriteRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused: {message}'**
  String rsWriteRefused(String message);

  /// No description provided for @rsWriteNotTried.
  ///
  /// In en, this message translates to:
  /// **'Not written: an earlier field got no reply or it was cancelled'**
  String get rsWriteNotTried;

  /// No description provided for @rsWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Not written ({code})'**
  String rsWriteFailed(String code);

  /// No description provided for @rsWriteAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written.'**
  String get rsWriteAllFailed;

  /// No description provided for @rsWroteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 setting written} other{{count} settings written}}'**
  String rsWroteCount(int count);

  /// No description provided for @rsUnsupportedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} not supported'**
  String rsUnsupportedCount(int count);

  /// No description provided for @rsFailedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} not written'**
  String rsFailedCount(int count);

  /// No description provided for @rsApply.
  ///
  /// In en, this message translates to:
  /// **'Write ({count})'**
  String rsApply(int count);

  /// No description provided for @rsApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Write 1 setting?} other{Write {count} settings?}}'**
  String rsApplyTitle(int count);

  /// No description provided for @rsApplyRadioWarning.
  ///
  /// In en, this message translates to:
  /// **'Wrong radio parameters make the repeater unreachable over the mesh, for you too: only someone at the repeater can fix it. They take effect after a reboot.'**
  String get rsApplyRadioWarning;

  /// No description provided for @rsApplyPasswordWarning.
  ///
  /// In en, this message translates to:
  /// **'From now on you log in to this repeater with the new admin password. A password saved on the server follows it.'**
  String get rsApplyPasswordWarning;

  /// No description provided for @rsApplyNameNote.
  ///
  /// In en, this message translates to:
  /// **'Others see the new name after the repeater\'s next advert; until then the server\'s lists keep the old one.'**
  String get rsApplyNameNote;

  /// No description provided for @rsApplyRepeatOffWarning.
  ///
  /// In en, this message translates to:
  /// **'With repeating off the node stops forwarding packets: it is no longer a repeater.'**
  String get rsApplyRepeatOffWarning;

  /// No description provided for @rsApplyPositionNote.
  ///
  /// In en, this message translates to:
  /// **'The position is sent out with every advert of the repeater.'**
  String get rsApplyPositionNote;

  /// No description provided for @rsTypeName.
  ///
  /// In en, this message translates to:
  /// **'Type the repeater name ({name}) to confirm:'**
  String rsTypeName(String name);

  /// No description provided for @rsUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get rsUnderstood;

  /// No description provided for @rsWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get rsWrite;

  /// No description provided for @rsSetValue.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get rsSetValue;

  /// No description provided for @rsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the change'**
  String get rsUndo;

  /// No description provided for @rsShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get rsShow;

  /// No description provided for @rsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get rsHide;

  /// No description provided for @rsLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard the changes?'**
  String get rsLeaveTitle;

  /// No description provided for @rsLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'The changes made here have not been written to the repeater.'**
  String get rsLeaveBody;

  /// No description provided for @rsAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Settings need an admin login to the repeater.'**
  String get rsAdminOnly;

  /// No description provided for @rsRebootNeeded.
  ///
  /// In en, this message translates to:
  /// **'Some changes take effect after a reboot.'**
  String get rsRebootNeeded;

  /// No description provided for @rsSavedPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'The password saved on the server is now the new one.'**
  String get rsSavedPasswordUpdated;

  /// No description provided for @rsSavedPasswordNotStored.
  ///
  /// In en, this message translates to:
  /// **'The password saved on the server could not be changed: the next automatic login will fail. Log in with the new password and save it.'**
  String get rsSavedPasswordNotStored;

  /// No description provided for @rsRoomPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'The room\'s saved password is now the new one.'**
  String get rsRoomPasswordUpdated;

  /// No description provided for @rsAutoLoginOff.
  ///
  /// In en, this message translates to:
  /// **'The room\'s password could not be saved: its automatic login was switched off.'**
  String get rsAutoLoginOff;

  /// No description provided for @rsAutoLoginLeftOn.
  ///
  /// In en, this message translates to:
  /// **'The room\'s password could not be saved and its automatic login is still on: it will fail.'**
  String get rsAutoLoginLeftOn;

  /// No description provided for @rsErrEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cannot be empty'**
  String get rsErrEmpty;

  /// No description provided for @rsErrControl.
  ///
  /// In en, this message translates to:
  /// **'No control characters'**
  String get rsErrControl;

  /// No description provided for @rsErrLong.
  ///
  /// In en, this message translates to:
  /// **'At most {max} bytes'**
  String rsErrLong(int max);

  /// No description provided for @rsErrBlank.
  ///
  /// In en, this message translates to:
  /// **'No blanks at the start or end'**
  String get rsErrBlank;

  /// No description provided for @rsErrNumber.
  ///
  /// In en, this message translates to:
  /// **'Not a number'**
  String get rsErrNumber;

  /// No description provided for @rsErrInteger.
  ///
  /// In en, this message translates to:
  /// **'A whole number'**
  String get rsErrInteger;

  /// No description provided for @rsErrRange.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String rsErrRange(String min, String max);

  /// No description provided for @rsErrMin.
  ///
  /// In en, this message translates to:
  /// **'At least {min}'**
  String rsErrMin(String min);

  /// No description provided for @rsErrStep.
  ///
  /// In en, this message translates to:
  /// **'A multiple of {step}'**
  String rsErrStep(int step);

  /// No description provided for @rsErrRadio.
  ///
  /// In en, this message translates to:
  /// **'Frequency 150–2500 MHz, bandwidth 7–500 kHz, SF 5–12, CR 5–8'**
  String get rsErrRadio;

  /// No description provided for @rsErrCommand.
  ///
  /// In en, this message translates to:
  /// **'Too long for one command (160 bytes)'**
  String get rsErrCommand;

  /// No description provided for @rsErrMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords differ'**
  String get rsErrMismatch;

  /// No description provided for @rsActZerohop.
  ///
  /// In en, this message translates to:
  /// **'Send zero-hop advert'**
  String get rsActZerohop;

  /// No description provided for @rsActFlood.
  ///
  /// In en, this message translates to:
  /// **'Send flood advert'**
  String get rsActFlood;

  /// No description provided for @rsActFloodBody.
  ///
  /// In en, this message translates to:
  /// **'The advert is flooded across the whole mesh, which loads the network. Usually a zero-hop advert is enough.'**
  String get rsActFloodBody;

  /// No description provided for @rsActSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get rsActSend;

  /// No description provided for @rsActClockSync.
  ///
  /// In en, this message translates to:
  /// **'Sync the clock with the server\'s'**
  String get rsActClockSync;

  /// No description provided for @rsActReboot.
  ///
  /// In en, this message translates to:
  /// **'Reboot the repeater'**
  String get rsActReboot;

  /// No description provided for @rsActRebootButton.
  ///
  /// In en, this message translates to:
  /// **'Reboot'**
  String get rsActRebootButton;

  /// No description provided for @rsRebootTitle.
  ///
  /// In en, this message translates to:
  /// **'Reboot {name}?'**
  String rsRebootTitle(String name);

  /// No description provided for @rsRebootBody.
  ///
  /// In en, this message translates to:
  /// **'It drops off the mesh for a few seconds. The firmware does not answer this command.'**
  String get rsRebootBody;

  /// No description provided for @rsRebootSent.
  ///
  /// In en, this message translates to:
  /// **'Reboot sent: the repeater should be restarting (it does not answer this).'**
  String get rsRebootSent;

  /// No description provided for @rsActPoweroff.
  ///
  /// In en, this message translates to:
  /// **'Power off the repeater'**
  String get rsActPoweroff;

  /// No description provided for @rsActPoweroffButton.
  ///
  /// In en, this message translates to:
  /// **'Power off'**
  String get rsActPoweroffButton;

  /// No description provided for @rsPoweroffBody.
  ///
  /// In en, this message translates to:
  /// **'It cannot be switched on again over the mesh: it stays off until someone powers it on at the site. Firmware 1.17 or newer.'**
  String get rsPoweroffBody;

  /// No description provided for @rsPoweroffNoName.
  ///
  /// In en, this message translates to:
  /// **'This repeater has no name, so the power-off cannot be confirmed.'**
  String get rsPoweroffNoName;

  /// No description provided for @rsPoweroffSent.
  ///
  /// In en, this message translates to:
  /// **'Power-off sent: the repeater should be shutting down.'**
  String get rsPoweroffSent;

  /// No description provided for @rsActDone.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get rsActDone;

  /// No description provided for @rsWarnUnusual.
  ///
  /// In en, this message translates to:
  /// **'Unusual: {rule}. The repeater may refuse it.'**
  String rsWarnUnusual(String rule);

  /// No description provided for @moreInfo.
  ///
  /// In en, this message translates to:
  /// **'More information'**
  String get moreInfo;

  /// No description provided for @rgTitle.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get rgTitle;

  /// No description provided for @rgHint.
  ///
  /// In en, this message translates to:
  /// **'Which regions it repeats'**
  String get rgHint;

  /// No description provided for @rgListTitle.
  ///
  /// In en, this message translates to:
  /// **'Regions on the repeater'**
  String get rgListTitle;

  /// No description provided for @rgInfo.
  ///
  /// In en, this message translates to:
  /// **'Which flood-scoped packets this repeater passes on. A region with flood allowed is repeated, one with flood denied is dropped. The * row is for packets without a region scope. Changes work at once, but live only in the repeater\'s memory until you save them. Tap a region for its actions.'**
  String get rgInfo;

  /// No description provided for @rgWildcard.
  ///
  /// In en, this message translates to:
  /// **'Packets without a region'**
  String get rgWildcard;

  /// No description provided for @rpAdvert.
  ///
  /// In en, this message translates to:
  /// **'Advert'**
  String get rpAdvert;

  /// No description provided for @rpAdvertHint.
  ///
  /// In en, this message translates to:
  /// **'Zero-hop: to the nodes that hear it directly'**
  String get rpAdvertHint;

  /// No description provided for @rpAdvertSent.
  ///
  /// In en, this message translates to:
  /// **'Advert sent.'**
  String get rpAdvertSent;

  /// No description provided for @rpFloodAdvert.
  ///
  /// In en, this message translates to:
  /// **'Flood advert'**
  String get rpFloodAdvert;

  /// No description provided for @rpFloodAdvertHint.
  ///
  /// In en, this message translates to:
  /// **'Across the whole mesh'**
  String get rpFloodAdvertHint;

  /// No description provided for @rpFloodAdvertSent.
  ///
  /// In en, this message translates to:
  /// **'Flood advert sent.'**
  String get rpFloodAdvertSent;

  /// No description provided for @rgAnonHint.
  ///
  /// In en, this message translates to:
  /// **'Read only: the regions it floods for'**
  String get rgAnonHint;

  /// No description provided for @rgAnonRead.
  ///
  /// In en, this message translates to:
  /// **'Read the regions'**
  String get rgAnonRead;

  /// No description provided for @rgAnonInfo.
  ///
  /// In en, this message translates to:
  /// **'Without an admin login the repeater gives only a flat list: the names of the regions it passes flood packets on for. No tree, no denied regions, no home region and no default scope. \"Packets without a region\" means it also floods packets with no region scope. The request goes without a login: the repeater answers it only over a direct route (not when the route to it is flood), and only 4 such requests per 3 minutes from everyone together.'**
  String get rgAnonInfo;

  /// No description provided for @rgAnonNone.
  ///
  /// In en, this message translates to:
  /// **'The repeater floods for no region.'**
  String get rgAnonNone;

  /// No description provided for @rgFloodAllowed.
  ///
  /// In en, this message translates to:
  /// **'Flood allowed'**
  String get rgFloodAllowed;

  /// No description provided for @rgFloodDenied.
  ///
  /// In en, this message translates to:
  /// **'Flood denied'**
  String get rgFloodDenied;

  /// No description provided for @rgHome.
  ///
  /// In en, this message translates to:
  /// **'home'**
  String get rgHome;

  /// No description provided for @rgNone.
  ///
  /// In en, this message translates to:
  /// **'No regions yet: only the * row.'**
  String get rgNone;

  /// No description provided for @rgTruncated.
  ///
  /// In en, this message translates to:
  /// **'The list may be incomplete.'**
  String get rgTruncated;

  /// No description provided for @rgTruncatedInfo.
  ///
  /// In en, this message translates to:
  /// **'The repeater has more regions than fit in one reply (160 bytes): the end is missing and the last name may be cut. See the rest in the command line: region list allowed.'**
  String get rgTruncatedInfo;

  /// No description provided for @rgLastCut.
  ///
  /// In en, this message translates to:
  /// **'The name may be cut (the list is incomplete): change this region in the command line.'**
  String get rgLastCut;

  /// No description provided for @rgUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved: lost when the repeater restarts.'**
  String get rgUnsaved;

  /// No description provided for @rgSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get rgSave;

  /// No description provided for @rgSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get rgSaving;

  /// No description provided for @rgSaved.
  ///
  /// In en, this message translates to:
  /// **'Regions saved on the repeater.'**
  String get rgSaved;

  /// No description provided for @rgWorking.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get rgWorking;

  /// No description provided for @rgDone.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get rgDone;

  /// No description provided for @rgReadAgain.
  ///
  /// In en, this message translates to:
  /// **'Read the list again to check.'**
  String get rgReadAgain;

  /// No description provided for @rgAdd.
  ///
  /// In en, this message translates to:
  /// **'Add region'**
  String get rgAdd;

  /// No description provided for @rgAddOk.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get rgAddOk;

  /// No description provided for @rgName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get rgName;

  /// No description provided for @rgNameInfo.
  ///
  /// In en, this message translates to:
  /// **'Letters, digits and - \$ #, no spaces; up to 30 bytes.'**
  String get rgNameInfo;

  /// No description provided for @rgNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get rgNameEmpty;

  /// No description provided for @rgNameLong.
  ///
  /// In en, this message translates to:
  /// **'Too long: up to 30 bytes.'**
  String get rgNameLong;

  /// No description provided for @rgNameChar.
  ///
  /// In en, this message translates to:
  /// **'Only letters, digits and - \$ #.'**
  String get rgNameChar;

  /// No description provided for @rgNameTaken.
  ///
  /// In en, this message translates to:
  /// **'The repeater has this region already.'**
  String get rgNameTaken;

  /// No description provided for @rgParent.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get rgParent;

  /// No description provided for @rgTopLevel.
  ///
  /// In en, this message translates to:
  /// **'Top level'**
  String get rgTopLevel;

  /// No description provided for @rgAdded.
  ///
  /// In en, this message translates to:
  /// **'Region {name} added.'**
  String rgAdded(String name);

  /// No description provided for @rgAddedUnder.
  ///
  /// In en, this message translates to:
  /// **'Region {name} added inside {parent}.'**
  String rgAddedUnder(String name, String parent);

  /// No description provided for @rgAllowFlood.
  ///
  /// In en, this message translates to:
  /// **'Allow flood'**
  String get rgAllowFlood;

  /// No description provided for @rgDenyFlood.
  ///
  /// In en, this message translates to:
  /// **'Deny flood'**
  String get rgDenyFlood;

  /// No description provided for @rgSetHome.
  ///
  /// In en, this message translates to:
  /// **'Set as home region'**
  String get rgSetHome;

  /// No description provided for @rgHomeSet.
  ///
  /// In en, this message translates to:
  /// **'{name} is the home region now.'**
  String rgHomeSet(String name);

  /// No description provided for @rgMove.
  ///
  /// In en, this message translates to:
  /// **'Move to another region'**
  String get rgMove;

  /// No description provided for @rgMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move {name} into'**
  String rgMoveTitle(String name);

  /// No description provided for @rgMoveInfo.
  ///
  /// In en, this message translates to:
  /// **'Choose the region to nest it in, or the top level. The regions nested in it move along.'**
  String get rgMoveInfo;

  /// No description provided for @rgMoveOk.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get rgMoveOk;

  /// No description provided for @rgMoved.
  ///
  /// In en, this message translates to:
  /// **'{name} moved into {parent}.'**
  String rgMoved(String name, String parent);

  /// No description provided for @rgMovedTop.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to the top level.'**
  String rgMovedTop(String name);

  /// No description provided for @rgMovedFloodLost.
  ///
  /// In en, this message translates to:
  /// **'{name} was moved, but its flood could not be denied again: it allows flood now. Deny it again.'**
  String rgMovedFloodLost(String name);

  /// No description provided for @rgRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete region'**
  String get rgRemove;

  /// No description provided for @rgRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete region {name}?'**
  String rgRemoveTitle(String name);

  /// No description provided for @rgRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'A region with regions nested in it cannot be deleted.'**
  String get rgRemoveBody;

  /// No description provided for @rgRemoved.
  ///
  /// In en, this message translates to:
  /// **'Region {name} deleted.'**
  String rgRemoved(String name);

  /// No description provided for @rgDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Default scope'**
  String get rgDefaultTitle;

  /// No description provided for @rgDefaultInfo.
  ///
  /// In en, this message translates to:
  /// **'The region this repeater puts on the flood packets it sends itself: only repeaters that allow that region pass them on. Saved on the repeater at once, without Save. If its flood was denied, the repeater allows it.'**
  String get rgDefaultInfo;

  /// No description provided for @rgDefaultNone.
  ///
  /// In en, this message translates to:
  /// **'None (unscoped)'**
  String get rgDefaultNone;

  /// No description provided for @rgDefaultUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not be read: refresh'**
  String get rgDefaultUnknown;

  /// No description provided for @rgDefaultSet.
  ///
  /// In en, this message translates to:
  /// **'Default scope: {name}.'**
  String rgDefaultSet(String name);

  /// No description provided for @rgDefaultCleared.
  ///
  /// In en, this message translates to:
  /// **'No default scope: its own floods go out unscoped.'**
  String get rgDefaultCleared;

  /// No description provided for @rgApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get rgApply;

  /// No description provided for @rgLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get rgLeaveTitle;

  /// No description provided for @rgLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'The region changes work now, but the repeater forgets them when it restarts. You can save them later from this screen.'**
  String get rgLeaveBody;

  /// No description provided for @rgLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get rgLeave;

  /// No description provided for @roleAdminShort.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdminShort;

  /// No description provided for @roleGuestShort.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get roleGuestShort;

  /// No description provided for @repeaterAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'Path analyzer'**
  String get repeaterAnalyzer;

  /// No description provided for @repeaterAnalyzerHint.
  ///
  /// In en, this message translates to:
  /// **'Recent messages this repeater passed on'**
  String get repeaterAnalyzerHint;

  /// No description provided for @repeaterSessionUnknownShort.
  ///
  /// In en, this message translates to:
  /// **'Session not known'**
  String get repeaterSessionUnknownShort;

  /// No description provided for @routeBubbleAdvert.
  ///
  /// In en, this message translates to:
  /// **'advert {ago}'**
  String routeBubbleAdvert(String ago);

  /// No description provided for @rgAddTruncated.
  ///
  /// In en, this message translates to:
  /// **'The list is incomplete: the repeater may have this name already, and adding it again would move that region.'**
  String get rgAddTruncated;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @roleReadOnlyShort.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get roleReadOnlyShort;

  /// No description provided for @roleReadWriteShort.
  ///
  /// In en, this message translates to:
  /// **'Read and write'**
  String get roleReadWriteShort;

  /// No description provided for @repeaterRoleGuest.
  ///
  /// In en, this message translates to:
  /// **'guest'**
  String get repeaterRoleGuest;

  /// No description provided for @repeaterRoleGuestHelp.
  ///
  /// In en, this message translates to:
  /// **'A guest login gets the status, the neighbours, the owner and version, and the base telemetry (battery, and the temperature on some boards). The console, the settings and the regions need an admin login.'**
  String get repeaterRoleGuestHelp;

  /// No description provided for @repeaterRoleReadHelp.
  ///
  /// In en, this message translates to:
  /// **'This login gets the status, the telemetry, the neighbours and the owner and version. The console, the settings and the regions need an admin login.'**
  String get repeaterRoleReadHelp;

  /// No description provided for @repeaterNotLoggedInHelp.
  ///
  /// In en, this message translates to:
  /// **'Log in for the status, the telemetry and the neighbours. An empty password gets the role the repeater keeps for this radio, else a guest login when its guest password is the default blank one.'**
  String get repeaterNotLoggedInHelp;

  /// No description provided for @repeaterAdminToolHint.
  ///
  /// In en, this message translates to:
  /// **'The repeater answers this for an admin login only; any other login gets no reply. Log in with the admin password.'**
  String get repeaterAdminToolHint;

  /// No description provided for @repeaterNoReplyRelogin.
  ///
  /// In en, this message translates to:
  /// **'No reply again. The repeater may have forgotten the login: a reboot ends it, and a guest login is the first to go when the repeater has many. Log in again.'**
  String get repeaterNoReplyRelogin;

  /// No description provided for @neighboursNoReplyRelogin.
  ///
  /// In en, this message translates to:
  /// **'No reply again. The repeater may have forgotten the login (a reboot, or many logins): log in again on the repeater\'s page.'**
  String get neighboursNoReplyRelogin;

  /// No description provided for @rpOwnerRequest.
  ///
  /// In en, this message translates to:
  /// **'Owner and version'**
  String get rpOwnerRequest;

  /// No description provided for @rpOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get rpOwnerName;

  /// No description provided for @rpOwnerText.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get rpOwnerText;

  /// No description provided for @rpOwnerFirmware.
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get rpOwnerFirmware;

  /// No description provided for @rpOwnerNone.
  ///
  /// In en, this message translates to:
  /// **'(none)'**
  String get rpOwnerNone;

  /// No description provided for @rpOwnerVersionNeedsServer.
  ///
  /// In en, this message translates to:
  /// **'needs a server update'**
  String get rpOwnerVersionNeedsServer;

  /// No description provided for @rpOwnerAnonNoReply.
  ///
  /// In en, this message translates to:
  /// **'Asked without a login: the repeater answers only over a direct route, and only a few such requests (4 per 3 minutes from everyone). Try again later.'**
  String get rpOwnerAnonNoReply;

  /// No description provided for @rpOwnerVersionTooOld.
  ///
  /// In en, this message translates to:
  /// **'firmware older than 1.12 does not tell it'**
  String get rpOwnerVersionTooOld;

  /// No description provided for @rpOwnerVersionLogin.
  ///
  /// In en, this message translates to:
  /// **'log in to see it'**
  String get rpOwnerVersionLogin;

  /// No description provided for @repeaterClockAheadBy.
  ///
  /// In en, this message translates to:
  /// **'repeater ahead by {d}'**
  String repeaterClockAheadBy(String d);

  /// No description provided for @repeaterClockBehindBy.
  ///
  /// In en, this message translates to:
  /// **'repeater behind by {d}'**
  String repeaterClockBehindBy(String d);

  /// No description provided for @contactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactInfo;

  /// No description provided for @contactMenu.
  ///
  /// In en, this message translates to:
  /// **'Contact actions'**
  String get contactMenu;

  /// No description provided for @setDirect.
  ///
  /// In en, this message translates to:
  /// **'Set direct'**
  String get setDirect;

  /// No description provided for @setDirectTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the path to direct?'**
  String get setDirectTitle;

  /// No description provided for @setDirectBody.
  ///
  /// In en, this message translates to:
  /// **'Messages will go straight to the node, with no repeater in between. This changes the path on the radio only; the saved paths are kept.'**
  String get setDirectBody;

  /// No description provided for @directSet.
  ///
  /// In en, this message translates to:
  /// **'Path set to direct'**
  String get directSet;

  /// No description provided for @routeMapHintDm.
  ///
  /// In en, this message translates to:
  /// **'From your radio to the contact, the way the message went. Dashed: hops in between have no known position.'**
  String get routeMapHintDm;

  /// No description provided for @routeMapPeerNoPosition.
  ///
  /// In en, this message translates to:
  /// **'The contact has no known position: the route ends at its last placed hop.'**
  String get routeMapPeerNoPosition;

  /// No description provided for @routeMapOpen.
  ///
  /// In en, this message translates to:
  /// **'Show the route on the map'**
  String get routeMapOpen;

  /// No description provided for @messageSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Message sending'**
  String get messageSettingsTitle;

  /// No description provided for @messageSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Retries of direct messages, channel resend'**
  String get messageSettingsSubtitle;

  /// No description provided for @messageSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on the server'**
  String get messageSettingsSaved;

  /// No description provided for @dmRetryTitle.
  ///
  /// In en, this message translates to:
  /// **'Direct messages: retries'**
  String get dmRetryTitle;

  /// No description provided for @dmRetryIntro.
  ///
  /// In en, this message translates to:
  /// **'When no acknowledgement comes, the server sends a direct message again. Retries are counted after the first send: 3 retries = 4 attempts.'**
  String get dmRetryIntro;

  /// No description provided for @dmRetryDirectHeader.
  ///
  /// In en, this message translates to:
  /// **'When the path is known (direct)'**
  String get dmRetryDirectHeader;

  /// No description provided for @dmRetryFloodHeader.
  ///
  /// In en, this message translates to:
  /// **'When no path is known (flood)'**
  String get dmRetryFloodHeader;

  /// No description provided for @dmRetryOtherHeader.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dmRetryOtherHeader;

  /// No description provided for @dmRetryDirectRetries.
  ///
  /// In en, this message translates to:
  /// **'Direct retries'**
  String get dmRetryDirectRetries;

  /// No description provided for @dmRetryDirectRetriesHint.
  ///
  /// In en, this message translates to:
  /// **'Attempts via the known path before switching to flood'**
  String get dmRetryDirectRetriesHint;

  /// No description provided for @dmRetryFloodAfterDirect.
  ///
  /// In en, this message translates to:
  /// **'Flood retries'**
  String get dmRetryFloodAfterDirect;

  /// No description provided for @dmRetryFloodAfterDirectHint.
  ///
  /// In en, this message translates to:
  /// **'Flood attempts after the direct retries are used up (when the contact has no saved paths)'**
  String get dmRetryFloodAfterDirectHint;

  /// No description provided for @dmRetryInterval.
  ///
  /// In en, this message translates to:
  /// **'Interval (s)'**
  String get dmRetryInterval;

  /// No description provided for @dmRetryDirectIntervalHint.
  ///
  /// In en, this message translates to:
  /// **'Seconds to wait between direct retries'**
  String get dmRetryDirectIntervalHint;

  /// No description provided for @dmRetryFloodRetries.
  ///
  /// In en, this message translates to:
  /// **'Max retries'**
  String get dmRetryFloodRetries;

  /// No description provided for @dmRetryFloodRetriesHint.
  ///
  /// In en, this message translates to:
  /// **'Flood retry attempts (also used after the saved paths were tried in turn)'**
  String get dmRetryFloodRetriesHint;

  /// No description provided for @dmRetryFloodIntervalHint.
  ///
  /// In en, this message translates to:
  /// **'Seconds to wait between flood retries'**
  String get dmRetryFloodIntervalHint;

  /// No description provided for @dmRetryGrace.
  ///
  /// In en, this message translates to:
  /// **'Grace period (s)'**
  String get dmRetryGrace;

  /// No description provided for @dmRetryGraceHint.
  ///
  /// In en, this message translates to:
  /// **'Wait for a late acknowledgement after the last retry'**
  String get dmRetryGraceHint;

  /// No description provided for @valueRange.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String valueRange(int min, int max);

  /// No description provided for @echoNotHeard.
  ///
  /// In en, this message translates to:
  /// **'No repeater was heard repeating it'**
  String get echoNotHeard;

  /// No description provided for @echoNotHeardResent.
  ///
  /// In en, this message translates to:
  /// **'No repeater was heard repeating it, also after the automatic resend'**
  String get echoNotHeardResent;

  /// No description provided for @detailsRssi.
  ///
  /// In en, this message translates to:
  /// **'RSSI'**
  String get detailsRssi;

  /// No description provided for @channelResendTitle.
  ///
  /// In en, this message translates to:
  /// **'Channels: automatic resend'**
  String get channelResendTitle;

  /// No description provided for @channelResendOn.
  ///
  /// In en, this message translates to:
  /// **'Resend when no repeater repeats it'**
  String get channelResendOn;

  /// No description provided for @channelResendHint.
  ///
  /// In en, this message translates to:
  /// **'After a channel send the server listens for a repeater repeating the message. When none is heard, it sends the same packet once more (as \"Repeat on air\" does), listens again, and marks the message as not heard if still nothing. Only once, never in a loop.'**
  String get channelResendHint;

  /// No description provided for @channelResendDelay.
  ///
  /// In en, this message translates to:
  /// **'Delay (s)'**
  String get channelResendDelay;

  /// No description provided for @channelResendDelayHint.
  ///
  /// In en, this message translates to:
  /// **'Seconds to wait after the first check before sending again'**
  String get channelResendDelayHint;

  /// No description provided for @cleanupWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get cleanupWhere;

  /// No description provided for @cleanupWhereInfo.
  ///
  /// In en, this message translates to:
  /// **'Radio: contacts on the radio are taken off it, but the server still knows them. Memory: contacts only the server knows are forgotten. Both: off the radio and forgotten.'**
  String get cleanupWhereInfo;

  /// No description provided for @cleanupScopeRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get cleanupScopeRadio;

  /// No description provided for @cleanupScopeCache.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get cleanupScopeCache;

  /// No description provided for @cleanupScopeBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get cleanupScopeBoth;

  /// No description provided for @cleanupFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get cleanupFilters;

  /// No description provided for @cleanupFiltersInfo.
  ///
  /// In en, this message translates to:
  /// **'A contact must match every filter that is set. Protected contacts, favourites, contacts with messages or with their own saved paths, My Repeaters, repeaters of saved paths and rooms in use are always kept.'**
  String get cleanupFiltersInfo;

  /// No description provided for @cleanupNotHeard.
  ///
  /// In en, this message translates to:
  /// **'Not heard for (days)'**
  String get cleanupNotHeard;

  /// No description provided for @cleanupNotHeardInfo.
  ///
  /// In en, this message translates to:
  /// **'By when the server last heard it. A contact without that date never matches.'**
  String get cleanupNotHeardInfo;

  /// No description provided for @cleanupFarther.
  ///
  /// In en, this message translates to:
  /// **'Farther than (km)'**
  String get cleanupFarther;

  /// No description provided for @cleanupFartherInfo.
  ///
  /// In en, this message translates to:
  /// **'From the position of your radio. A contact without a position never matches.'**
  String get cleanupFartherInfo;

  /// No description provided for @cleanupNoPosition.
  ///
  /// In en, this message translates to:
  /// **'Without a position'**
  String get cleanupNoPosition;

  /// No description provided for @cleanupOneDay.
  ///
  /// In en, this message translates to:
  /// **'Heard on one day only'**
  String get cleanupOneDay;

  /// No description provided for @cleanupOneDayInfo.
  ///
  /// In en, this message translates to:
  /// **'First and last heard on the same day, which is over.'**
  String get cleanupOneDayInfo;

  /// No description provided for @cleanupSameName.
  ///
  /// In en, this message translates to:
  /// **'Same name as a newer one'**
  String get cleanupSameName;

  /// No description provided for @cleanupSameNameInfo.
  ///
  /// In en, this message translates to:
  /// **'Another contact of exactly this name was heard later (a node with a new key, for example). Only the most recently heard one stays.'**
  String get cleanupSameNameInfo;

  /// No description provided for @cleanupNameContains.
  ///
  /// In en, this message translates to:
  /// **'Name contains'**
  String get cleanupNameContains;

  /// No description provided for @cleanupNameExcludes.
  ///
  /// In en, this message translates to:
  /// **'Name does not contain'**
  String get cleanupNameExcludes;

  /// No description provided for @cleanupNightly.
  ///
  /// In en, this message translates to:
  /// **'Nightly cleanup'**
  String get cleanupNightly;

  /// No description provided for @cleanupShow.
  ///
  /// In en, this message translates to:
  /// **'Show contacts'**
  String get cleanupShow;

  /// No description provided for @cleanupPickFilter.
  ///
  /// In en, this message translates to:
  /// **'Set a filter first'**
  String get cleanupPickFilter;

  /// No description provided for @cleanupNoOwnPosition.
  ///
  /// In en, this message translates to:
  /// **'Your radio has no position, so the distance is not known'**
  String get cleanupNoOwnPosition;

  /// No description provided for @cleanupKept.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 matching contact is kept} few{{n} matching contacts are kept} other{{n} matching contacts are kept}}'**
  String cleanupKept(int n);

  /// No description provided for @cleanupKeptProtected.
  ///
  /// In en, this message translates to:
  /// **'protected'**
  String get cleanupKeptProtected;

  /// No description provided for @cleanupKeptMessages.
  ///
  /// In en, this message translates to:
  /// **'has messages'**
  String get cleanupKeptMessages;

  /// No description provided for @cleanupKeptMyRepeater.
  ///
  /// In en, this message translates to:
  /// **'My Repeaters'**
  String get cleanupKeptMyRepeater;

  /// No description provided for @cleanupKeptSavedPath.
  ///
  /// In en, this message translates to:
  /// **'in a saved path'**
  String get cleanupKeptSavedPath;

  /// No description provided for @cleanupKeptRoom.
  ///
  /// In en, this message translates to:
  /// **'room in use'**
  String get cleanupKeptRoom;

  /// No description provided for @cleanupKeptBlocked.
  ///
  /// In en, this message translates to:
  /// **'blocked'**
  String get cleanupKeptBlocked;

  /// No description provided for @cleanupKeptFavourite.
  ///
  /// In en, this message translates to:
  /// **'favourites'**
  String get cleanupKeptFavourite;

  /// No description provided for @cleanupKeptOwnPaths.
  ///
  /// In en, this message translates to:
  /// **'has saved paths'**
  String get cleanupKeptOwnPaths;

  /// No description provided for @cleanupKeptOther.
  ///
  /// In en, this message translates to:
  /// **'other reason'**
  String get cleanupKeptOther;

  /// No description provided for @cleanupNone.
  ///
  /// In en, this message translates to:
  /// **'No matching contacts.'**
  String get cleanupNone;

  /// No description provided for @cleanupSelected.
  ///
  /// In en, this message translates to:
  /// **'Ticked: {n} of {total}'**
  String cleanupSelected(int n, int total);

  /// No description provided for @cleanupSelectAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cleanupSelectAll;

  /// No description provided for @cleanupSelectNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get cleanupSelectNone;

  /// No description provided for @cleanupDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete ticked ({n})'**
  String cleanupDelete(int n);

  /// No description provided for @cleanupTooMany.
  ///
  /// In en, this message translates to:
  /// **'At most {n} at once'**
  String cleanupTooMany(int n);

  /// No description provided for @cleanupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Delete 1 contact?} few{Delete {n} contacts?} other{Delete {n} contacts?}}'**
  String cleanupConfirmTitle(int n);

  /// No description provided for @cleanupConfirmDevice.
  ///
  /// In en, this message translates to:
  /// **'Off the radio, but the server still knows them: they can be put back.'**
  String get cleanupConfirmDevice;

  /// No description provided for @cleanupConfirmCache.
  ///
  /// In en, this message translates to:
  /// **'The server forgets them until it hears them again.'**
  String get cleanupConfirmCache;

  /// No description provided for @cleanupConfirmAll.
  ///
  /// In en, this message translates to:
  /// **'Off the radio, and the server forgets them until it hears them again.'**
  String get cleanupConfirmAll;

  /// No description provided for @cleanupConfirmRepeaters.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 of them is a repeater. In message routes a forgotten repeater shows only as a hash until it is heard again.} few{{n} of them are repeaters. In message routes a forgotten repeater shows only as a hash until it is heard again.} other{{n} of them are repeaters. In message routes a forgotten repeater shows only as a hash until it is heard again.}}'**
  String cleanupConfirmRepeaters(int n);

  /// No description provided for @cleanupConfirmBackup.
  ///
  /// In en, this message translates to:
  /// **'The server backs up its database first.'**
  String get cleanupConfirmBackup;

  /// No description provided for @cleanupReasonSilent.
  ///
  /// In en, this message translates to:
  /// **'long silent'**
  String get cleanupReasonSilent;

  /// No description provided for @cleanupReasonFar.
  ///
  /// In en, this message translates to:
  /// **'far away'**
  String get cleanupReasonFar;

  /// No description provided for @cleanupReasonNoPosition.
  ///
  /// In en, this message translates to:
  /// **'no position'**
  String get cleanupReasonNoPosition;

  /// No description provided for @cleanupReasonOneDay.
  ///
  /// In en, this message translates to:
  /// **'heard on one day'**
  String get cleanupReasonOneDay;

  /// No description provided for @cleanupReasonOneDayOn.
  ///
  /// In en, this message translates to:
  /// **'heard only on {date}'**
  String cleanupReasonOneDayOn(String date);

  /// No description provided for @cleanupReasonSameName.
  ///
  /// In en, this message translates to:
  /// **'a newer one has this name'**
  String get cleanupReasonSameName;

  /// No description provided for @cleanupReasonNewer.
  ///
  /// In en, this message translates to:
  /// **'newer one: {key} ({ago})'**
  String cleanupReasonNewer(String key, String ago);

  /// No description provided for @cleanupReasonName.
  ///
  /// In en, this message translates to:
  /// **'name'**
  String get cleanupReasonName;

  /// No description provided for @cleanupReasonType.
  ///
  /// In en, this message translates to:
  /// **'type'**
  String get cleanupReasonType;

  /// No description provided for @cleanupBackup.
  ///
  /// In en, this message translates to:
  /// **'Backing up the database…'**
  String get cleanupBackup;

  /// No description provided for @cleanupProgress.
  ///
  /// In en, this message translates to:
  /// **'Deleted {n} of {total}'**
  String cleanupProgress(int n, int total);

  /// No description provided for @cleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'Not deleted: {n}'**
  String cleanupFailed(int n);

  /// No description provided for @cleanupMayLeave.
  ///
  /// In en, this message translates to:
  /// **'You may leave this screen, the server goes on.'**
  String get cleanupMayLeave;

  /// No description provided for @cleanupDone.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {n}'**
  String cleanupDone(int n);

  /// No description provided for @cleanupCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Deleted before that: {n}'**
  String cleanupCancelled(int n);

  /// No description provided for @cleanupBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Backup: {file}'**
  String cleanupBackupFile(String file);

  /// No description provided for @cleanupOutGone.
  ///
  /// In en, this message translates to:
  /// **'no longer there'**
  String get cleanupOutGone;

  /// No description provided for @cleanupOutOnRadio.
  ///
  /// In en, this message translates to:
  /// **'is on the radio now'**
  String get cleanupOutOnRadio;

  /// No description provided for @cleanupOutNotOnRadio.
  ///
  /// In en, this message translates to:
  /// **'was not on the radio'**
  String get cleanupOutNotOnRadio;

  /// No description provided for @cleanupNightlyOn.
  ///
  /// In en, this message translates to:
  /// **'Every night'**
  String get cleanupNightlyOn;

  /// No description provided for @cleanupNightlyInfo.
  ///
  /// In en, this message translates to:
  /// **'The server deletes the matching contacts by itself, without asking. These filters are separate from the ones for a cleanup by hand, and \"Not heard for\" must be set.'**
  String get cleanupNightlyInfo;

  /// No description provided for @cleanupNightlyHour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get cleanupNightlyHour;

  /// No description provided for @cleanupNightlyPaused.
  ///
  /// In en, this message translates to:
  /// **'Switched off by the server\'s update: its old settings could not be carried over safely. Check the filters and switch it on again.'**
  String get cleanupNightlyPaused;

  /// No description provided for @cleanupNightlyNeedsDays.
  ///
  /// In en, this message translates to:
  /// **'Set \"Not heard for (days)\"'**
  String get cleanupNightlyNeedsDays;

  /// No description provided for @cleanupNightlyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean up every night?'**
  String get cleanupNightlyConfirmTitle;

  /// No description provided for @cleanupNightlyConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'At {hour} the server deletes all matching contacts, without asking.'**
  String cleanupNightlyConfirmBody(String hour);

  /// No description provided for @serviceRadioConnected.
  ///
  /// In en, this message translates to:
  /// **'{name} connected'**
  String serviceRadioConnected(String name);

  /// No description provided for @serviceRadioConnecting.
  ///
  /// In en, this message translates to:
  /// **'connecting to {name}'**
  String serviceRadioConnecting(String name);

  /// No description provided for @addDevice.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get addDevice;

  /// No description provided for @devicesSection.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesSection;

  /// No description provided for @startEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.\n\nServer: pair this phone with your mc-webui server. In its web UI open Devices and show a pairing code.\nDevice: connect straight to a MeshCore radio near you, over Bluetooth, USB or Wi-Fi.'**
  String get startEmpty;

  /// No description provided for @deviceAddIntro.
  ///
  /// In en, this message translates to:
  /// **'A radio talks to one app at a time. Disconnect it in other apps first, also on other phones and computers.'**
  String get deviceAddIntro;

  /// No description provided for @deviceBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get deviceBluetooth;

  /// No description provided for @deviceSearch.
  ///
  /// In en, this message translates to:
  /// **'Search for radios'**
  String get deviceSearch;

  /// No description provided for @deviceSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching… tap to stop'**
  String get deviceSearching;

  /// No description provided for @deviceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Keep the radio switched on and close by'**
  String get deviceSearchHint;

  /// No description provided for @deviceSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'The search did not start. Wait a moment and try again.'**
  String get deviceSearchFailed;

  /// No description provided for @deviceNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No radio found. A radio that is connected to another app or phone does not show up here. On Android 11 and older, Location must also be switched on.'**
  String get deviceNoneFound;

  /// No description provided for @deviceSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal {rssi} dBm'**
  String deviceSignal(int rssi);

  /// No description provided for @deviceUsb.
  ///
  /// In en, this message translates to:
  /// **'USB'**
  String get deviceUsb;

  /// No description provided for @deviceUsbConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect by cable'**
  String get deviceUsbConnect;

  /// No description provided for @deviceUsbHint.
  ///
  /// In en, this message translates to:
  /// **'Plug the radio into the phone first. Its firmware must be the USB version.'**
  String get deviceUsbHint;

  /// No description provided for @deviceNetwork.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi or network'**
  String get deviceNetwork;

  /// No description provided for @deviceNetworkHint.
  ///
  /// In en, this message translates to:
  /// **'For a radio with Wi-Fi firmware in the same network as the phone.'**
  String get deviceNetworkHint;

  /// No description provided for @deviceHost.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get deviceHost;

  /// No description provided for @devicePort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get devicePort;

  /// No description provided for @deviceBadAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter an address like 192.168.1.20 and a port from 1 to 65535.'**
  String get deviceBadAddress;

  /// No description provided for @deviceConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get deviceConnect;

  /// No description provided for @deviceDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get deviceDisconnect;

  /// No description provided for @deviceRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get deviceRetry;

  /// No description provided for @deviceConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the radio…'**
  String get deviceConnecting;

  /// No description provided for @devicePinHint.
  ///
  /// In en, this message translates to:
  /// **'If Android asks for a PIN, enter the one shown on the radio\'s screen. A radio without a screen usually has 123456.'**
  String get devicePinHint;

  /// No description provided for @deviceOtherRadio.
  ///
  /// In en, this message translates to:
  /// **'{found} answered here, not {wanted}. Nothing was changed.'**
  String deviceOtherRadio(String found, String wanted);

  /// No description provided for @deviceSharedTitle.
  ///
  /// In en, this message translates to:
  /// **'A server uses this radio'**
  String get deviceSharedTitle;

  /// No description provided for @deviceSharedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is the radio of your server {server}. A radio serves one connection: while the phone is connected, the server may miss messages, and the phone may miss those the server takes. Connect only when the server is not using it.'**
  String deviceSharedBody(String name, String server);

  /// No description provided for @deviceConnectAnyway.
  ///
  /// In en, this message translates to:
  /// **'Connect anyway'**
  String get deviceConnectAnyway;

  /// No description provided for @deviceDisconnectFirst.
  ///
  /// In en, this message translates to:
  /// **'Disconnect {name}?'**
  String deviceDisconnectFirst(String name);

  /// No description provided for @deviceDisconnectFirstBody.
  ///
  /// In en, this message translates to:
  /// **'The phone holds one radio at a time, so the current one is disconnected first. If you add nothing, it is connected again.'**
  String get deviceDisconnectFirstBody;

  /// No description provided for @deviceNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected. Saved messages are here.'**
  String get deviceNotConnected;

  /// No description provided for @deviceReading.
  ///
  /// In en, this message translates to:
  /// **'Connected, reading…'**
  String get deviceReading;

  /// No description provided for @deviceSettings.
  ///
  /// In en, this message translates to:
  /// **'Name and connection'**
  String get deviceSettings;

  /// No description provided for @deviceRename.
  ///
  /// In en, this message translates to:
  /// **'Rename device'**
  String get deviceRename;

  /// No description provided for @deviceNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone. The radio keeps its own name.'**
  String get deviceNameHelper;

  /// No description provided for @deviceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove device'**
  String get deviceRemove;

  /// No description provided for @deviceRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this phone? Its messages saved here are deleted for good. Nothing changes on the radio.'**
  String deviceRemoveConfirm(String name);

  /// No description provided for @deviceAddresses.
  ///
  /// In en, this message translates to:
  /// **'Ways to connect'**
  String get deviceAddresses;

  /// No description provided for @deviceAddressesHint.
  ///
  /// In en, this message translates to:
  /// **'The first one is used. Tap another to switch to it; the history is the same.'**
  String get deviceAddressesHint;

  /// No description provided for @deviceAddressUsed.
  ///
  /// In en, this message translates to:
  /// **'in use'**
  String get deviceAddressUsed;

  /// No description provided for @deviceAddAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a way to connect'**
  String get deviceAddAddress;

  /// No description provided for @deviceEditAddress.
  ///
  /// In en, this message translates to:
  /// **'Change the address'**
  String get deviceEditAddress;

  /// No description provided for @bluetoothAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Access to Bluetooth'**
  String get bluetoothAskTitle;

  /// No description provided for @bluetoothAskBody.
  ///
  /// In en, this message translates to:
  /// **'Android will now ask whether mc-app may find and connect to nearby devices. The app uses this only for your radio.\n\nAndroid 11 and older ask about location instead, because they do not allow a Bluetooth search without it. The app does not read your location for this.'**
  String get bluetoothAskBody;

  /// No description provided for @bluetoothTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get bluetoothTurnOn;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @linkBluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off on the phone.'**
  String get linkBluetoothOff;

  /// No description provided for @linkNoPermission.
  ///
  /// In en, this message translates to:
  /// **'mc-app may not use Bluetooth. Allow \"Nearby devices\" for it in Android\'s settings (Android 11 and older: \"Location\").'**
  String get linkNoPermission;

  /// No description provided for @linkNotFound.
  ///
  /// In en, this message translates to:
  /// **'The radio does not answer. It may be off, too far away, or connected to another app or phone.'**
  String get linkNotFound;

  /// No description provided for @linkInUse.
  ///
  /// In en, this message translates to:
  /// **'Another app or a server is using the radio. Disconnect it there, then try again.'**
  String get linkInUse;

  /// No description provided for @linkPairing.
  ///
  /// In en, this message translates to:
  /// **'Pairing failed: the PIN was wrong or the radio no longer knows this phone. Try again. A radio with a screen shows the PIN there, a new one after each reboot unless it has one of its own; a radio without a screen usually has 123456. If that does not help, remove the radio in Android\'s Bluetooth settings first.'**
  String get linkPairing;

  /// No description provided for @linkUsbMissing.
  ///
  /// In en, this message translates to:
  /// **'No radio on the USB port. Plug it in; the phone must support USB devices (OTG).'**
  String get linkUsbMissing;

  /// No description provided for @linkUsbRefused.
  ///
  /// In en, this message translates to:
  /// **'Android was not allowed to use the USB radio. Unplug it, plug it in and allow it.'**
  String get linkUsbRefused;

  /// No description provided for @linkUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Nothing answers at this address. Check that the phone and the radio are in the same network.'**
  String get linkUnreachable;

  /// No description provided for @linkWrongRadio.
  ///
  /// In en, this message translates to:
  /// **'Another radio answers here. Nothing was read from it.'**
  String get linkWrongRadio;

  /// No description provided for @errRadioOffline.
  ///
  /// In en, this message translates to:
  /// **'The radio is not connected now.'**
  String get errRadioOffline;

  /// No description provided for @errNotSupported.
  ///
  /// In en, this message translates to:
  /// **'This does not work over a direct connection to a radio yet.'**
  String get errNotSupported;

  /// No description provided for @outRadioOffline.
  ///
  /// In en, this message translates to:
  /// **'the radio is not connected'**
  String get outRadioOffline;

  /// No description provided for @outChannelNotOnRadio.
  ///
  /// In en, this message translates to:
  /// **'this channel is no longer on the radio'**
  String get outChannelNotOnRadio;

  /// No description provided for @storedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'only on this phone'**
  String get storedOnPhone;

  /// No description provided for @batteryExplainRadio.
  ///
  /// In en, this message translates to:
  /// **'To keep the connection to the radio while the phone sleeps, Android must not put mc-app to sleep. On the next screen show all apps, find mc-app and choose \"Don\'t optimise\" (Samsung: Apps, mc-app, Battery, Unrestricted).'**
  String get batteryExplainRadio;

  /// No description provided for @batteryWarningRadio.
  ///
  /// In en, this message translates to:
  /// **'The connection to the radio may break while the phone sleeps: battery optimisation is on for mc-app.'**
  String get batteryWarningRadio;

  /// No description provided for @deviceStillBusy.
  ///
  /// In en, this message translates to:
  /// **'The connection to the radio is still being closed. Try again in a moment.'**
  String get deviceStillBusy;

  /// No description provided for @deviceOff.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get deviceOff;

  /// No description provided for @deviceLinkDown.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get deviceLinkDown;

  /// No description provided for @sourceMute.
  ///
  /// In en, this message translates to:
  /// **'Mute notifications'**
  String get sourceMute;

  /// No description provided for @sourceUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute notifications'**
  String get sourceUnmute;

  /// No description provided for @sourceMuted.
  ///
  /// In en, this message translates to:
  /// **'Notifications muted'**
  String get sourceMuted;

  /// No description provided for @movedToPhone.
  ///
  /// In en, this message translates to:
  /// **'Taken off the radio (kept on the phone)'**
  String get movedToPhone;

  /// No description provided for @deleteFromRadioPhone.
  ///
  /// In en, this message translates to:
  /// **'Off the radio (keep on the phone)'**
  String get deleteFromRadioPhone;

  /// No description provided for @filterPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone only'**
  String get filterPhone;

  /// No description provided for @hopSearchHintRadio.
  ///
  /// In en, this message translates to:
  /// **'A piece of the name or of the key (hex). Repeaters on the radio and on the phone.'**
  String get hopSearchHintRadio;

  /// No description provided for @signedAdvertHintRadio.
  ///
  /// In en, this message translates to:
  /// **'The radio checks its signature'**
  String get signedAdvertHintRadio;

  /// No description provided for @msgBlockBodyRadio.
  ///
  /// In en, this message translates to:
  /// **'Messages from {name} will be hidden in this app. Contacts > menu > Blocked lists them, with an unblock.'**
  String msgBlockBodyRadio(String name);

  /// No description provided for @blockedHintRadio.
  ///
  /// In en, this message translates to:
  /// **'Messages of blocked senders are hidden in this app.'**
  String get blockedHintRadio;

  /// No description provided for @channelKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'The channel\'s key is not on this phone. Connect the radio and try again.'**
  String get channelKeyMissing;

  /// No description provided for @dmStopRetryHintRadio.
  ///
  /// In en, this message translates to:
  /// **'It is not sent again; it shows as not delivered.'**
  String get dmStopRetryHintRadio;

  /// No description provided for @channelDeleteBodyRadio.
  ///
  /// In en, this message translates to:
  /// **'The channel is removed from the radio, its messages from this phone. This cannot be undone; you can join it again later if you have its key.'**
  String get channelDeleteBodyRadio;

  /// No description provided for @dmRetryIntroRadio.
  ///
  /// In en, this message translates to:
  /// **'When no acknowledgement comes, the app sends a direct message again. Retries are counted after the first send: 3 retries = 4 attempts.'**
  String get dmRetryIntroRadio;

  /// No description provided for @messageSettingsSubtitleRadio.
  ///
  /// In en, this message translates to:
  /// **'Retries of direct messages'**
  String get messageSettingsSubtitleRadio;

  /// No description provided for @messageSettingsSavedRadio.
  ///
  /// In en, this message translates to:
  /// **'Saved on the phone'**
  String get messageSettingsSavedRadio;

  /// No description provided for @permissionRemoteCliConfirmRadio.
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to run commands on your radio over the mesh, also ones that change its settings. Allow?'**
  String permissionRemoteCliConfirmRadio(String name);

  /// No description provided for @pushUnblockBodyRadio.
  ///
  /// In en, this message translates to:
  /// **'This contact is blocked. Putting it on the radio unblocks it; its messages come back.'**
  String get pushUnblockBodyRadio;

  /// No description provided for @channelRegionUnknownRadio.
  ///
  /// In en, this message translates to:
  /// **'Region {region} is not on the app\'s list yet. Without it your messages in this channel go out in the radio\'s default region, if it has one.'**
  String channelRegionUnknownRadio(String region);

  /// No description provided for @regionListEmptyRadio.
  ///
  /// In en, this message translates to:
  /// **'There are no regions yet.'**
  String get regionListEmptyRadio;

  /// No description provided for @errRegionExists.
  ///
  /// In en, this message translates to:
  /// **'This region is on the list already.'**
  String get errRegionExists;

  /// No description provided for @radioDefaultScopeHintRadio.
  ///
  /// In en, this message translates to:
  /// **'Used for what is sent without a region of its own (channels without one). The radio remembers it. A region is added to the list in the details of a channel.'**
  String get radioDefaultScopeHintRadio;

  /// No description provided for @channelResendHintRadio.
  ///
  /// In en, this message translates to:
  /// **'After a channel send the app listens for a repeater repeating the message. When none is heard, it sends the same packet once more (as \"Repeat on air\" does), listens again, and marks the message as not heard if still nothing. Only once, and only while the radio stays connected.'**
  String get channelResendHintRadio;

  /// No description provided for @pickTarget.
  ///
  /// In en, this message translates to:
  /// **'Where to add it?'**
  String get pickTarget;

  /// No description provided for @errInvalidAdvert.
  ///
  /// In en, this message translates to:
  /// **'The link is damaged or its signature is wrong.'**
  String get errInvalidAdvert;

  /// No description provided for @errNoAdvert.
  ///
  /// In en, this message translates to:
  /// **'The radio has not heard an advert of this contact yet.'**
  String get errNoAdvert;

  /// No description provided for @errInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'This value is not valid.'**
  String get errInvalidInput;

  /// No description provided for @errRadioRefused.
  ///
  /// In en, this message translates to:
  /// **'The radio refused it.'**
  String get errRadioRefused;

  /// No description provided for @errNotKnown.
  ///
  /// In en, this message translates to:
  /// **'It is not in the app any more.'**
  String get errNotKnown;

  /// No description provided for @errDuplicatePath.
  ///
  /// In en, this message translates to:
  /// **'This path is saved for the contact already.'**
  String get errDuplicatePath;

  /// No description provided for @errTooManyPaths.
  ///
  /// In en, this message translates to:
  /// **'The contact has as many saved paths as it may.'**
  String get errTooManyPaths;

  /// No description provided for @errAppInternal.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong in the app. Try again.'**
  String get errAppInternal;

  /// No description provided for @telemetryPermissionsHintRadio.
  ///
  /// In en, this message translates to:
  /// **'Counts only where the radio\'s own telemetry setting is \"Contacts with permission\" (Radio, My radio).'**
  String get telemetryPermissionsHintRadio;

  /// No description provided for @dmRetryNotRunningRadio.
  ///
  /// In en, this message translates to:
  /// **'Nothing to stop: the retries are over.'**
  String get dmRetryNotRunningRadio;

  /// No description provided for @radioNotConnectedRadio.
  ///
  /// In en, this message translates to:
  /// **'The radio is not connected now. Shown is what it said last; changes are not possible.'**
  String get radioNotConnectedRadio;

  /// No description provided for @radioUnknownRadio.
  ///
  /// In en, this message translates to:
  /// **'Nothing is known of this radio yet. Connect it once.'**
  String get radioUnknownRadio;

  /// No description provided for @clockPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s clock'**
  String get clockPhone;

  /// No description provided for @clockSyncConfirmRadio.
  ///
  /// In en, this message translates to:
  /// **'Set the radio\'s clock from the phone\'s? It only goes forward: a radio that is ahead stays ahead.'**
  String get clockSyncConfirmRadio;

  /// No description provided for @clockOutcomeSetRadio.
  ///
  /// In en, this message translates to:
  /// **'Clock set from the phone'**
  String get clockOutcomeSetRadio;

  /// No description provided for @clockOutcomeAheadRadio.
  ///
  /// In en, this message translates to:
  /// **'The radio is ahead of the phone: nothing was changed, as the firmware cannot go back. A reboot usually does not help either.'**
  String get clockOutcomeAheadRadio;

  /// No description provided for @clockAutoHint.
  ///
  /// In en, this message translates to:
  /// **'The app keeps the radio\'s clock right by itself: at every connection and once an hour.'**
  String get clockAutoHint;

  /// No description provided for @errPhoneClock.
  ///
  /// In en, this message translates to:
  /// **'The phone\'s own clock looks wrong. Set it first.'**
  String get errPhoneClock;

  /// No description provided for @rebootConfirmRadio.
  ///
  /// In en, this message translates to:
  /// **'Reboot the radio?\n\nIt drops off the mesh for a few seconds while it restarts. Messages sent to you meanwhile may be lost. The app reconnects on its own.'**
  String get rebootConfirmRadio;

  /// No description provided for @paramsRepeatHintRadio.
  ///
  /// In en, this message translates to:
  /// **'With client repeat on, the firmware takes only its repeat frequencies. This app cannot switch repeat off yet.'**
  String get paramsRepeatHintRadio;

  /// No description provided for @pinTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth PIN'**
  String get pinTitle;

  /// No description provided for @pinOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get pinOwn;

  /// No description provided for @pinRadios.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s'**
  String get pinRadios;

  /// No description provided for @pinHint.
  ///
  /// In en, this message translates to:
  /// **'Six digits. The new PIN counts after a reboot of the radio, for phones paired from then on. A radio without Bluetooth has no use for it.'**
  String get pinHint;

  /// No description provided for @pinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Six digits, not starting with 0'**
  String get pinInvalid;

  /// No description provided for @pinUseRadios.
  ///
  /// In en, this message translates to:
  /// **'Use the radio\'s'**
  String get pinUseRadios;

  /// No description provided for @pinSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. It counts after a reboot of the radio.'**
  String get pinSaved;

  /// No description provided for @contactMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get contactMute;

  /// No description provided for @contactUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get contactUnmute;

  /// No description provided for @contactMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted: no alerts, unread messages are still counted.'**
  String get contactMuted;

  /// No description provided for @contactUnmuted.
  ///
  /// In en, this message translates to:
  /// **'Alerts are on again.'**
  String get contactUnmuted;

  /// No description provided for @notifyProfilesIntroRadio.
  ///
  /// In en, this message translates to:
  /// **'A profile lets a busy channel alert only for some messages: ones that mention this radio, contain a word, or come from a sender. Profiles are kept on this phone and shared by all its radios; pick one for a channel on its page. The colour of the unread count follows it too.'**
  String get notifyProfilesIntroRadio;

  /// No description provided for @notifyProfilesTooManyRadio.
  ///
  /// In en, this message translates to:
  /// **'The app keeps at most {max} profiles.'**
  String notifyProfilesTooManyRadio(int max);

  /// No description provided for @notifyProfileDeleteBodyRadio.
  ///
  /// In en, this message translates to:
  /// **'The profile is deleted for all radios of this phone. Channels that use it alert for every message again.'**
  String get notifyProfileDeleteBodyRadio;

  /// No description provided for @analyzerDeleteBodyRadio.
  ///
  /// In en, this message translates to:
  /// **'The analyzer is removed for all radios of this phone.'**
  String get analyzerDeleteBodyRadio;

  /// No description provided for @searchInvalidRadio.
  ///
  /// In en, this message translates to:
  /// **'Type at least one letter or digit.'**
  String get searchInvalidRadio;

  /// No description provided for @notifyProfileUnknownRulesRadio.
  ///
  /// In en, this message translates to:
  /// **'Has rules this version of the app does not know. Update the app to edit it.'**
  String get notifyProfileUnknownRulesRadio;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings from a server'**
  String get libraryTitle;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzers, notification profiles, regions and MQTT brokers of a paired server; copying channels and contacts'**
  String get librarySubtitle;

  /// No description provided for @libraryIntro.
  ///
  /// In en, this message translates to:
  /// **'Analyzers, notification profiles and MQTT brokers are shared by all radios of this phone. They can be your own, or a copy of a paired server\'s, refreshed when that server can be reached. Nothing is sent to the server.'**
  String get libraryIntro;

  /// No description provided for @libraryRegions.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get libraryRegions;

  /// No description provided for @libraryOwn.
  ///
  /// In en, this message translates to:
  /// **'Own'**
  String get libraryOwn;

  /// No description provided for @libraryOwnHint.
  ///
  /// In en, this message translates to:
  /// **'Changed on this phone'**
  String get libraryOwnHint;

  /// No description provided for @libraryFrom.
  ///
  /// In en, this message translates to:
  /// **'From {server}'**
  String libraryFrom(String server);

  /// No description provided for @libraryFromHint.
  ///
  /// In en, this message translates to:
  /// **'Changed on the server, only read here'**
  String get libraryFromHint;

  /// No description provided for @libraryAsOf.
  ///
  /// In en, this message translates to:
  /// **'As of {when}'**
  String libraryAsOf(String when);

  /// No description provided for @libraryReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Comes from a server: change it there, or switch to your own.'**
  String get libraryReadOnly;

  /// No description provided for @libraryRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh now'**
  String get libraryRefresh;

  /// No description provided for @libraryReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your own list?'**
  String get libraryReplaceTitle;

  /// No description provided for @libraryReplaceAnalyzers.
  ///
  /// In en, this message translates to:
  /// **'The analyzers on this phone are replaced with those of {server}.'**
  String libraryReplaceAnalyzers(String server);

  /// No description provided for @libraryReplaceProfiles.
  ///
  /// In en, this message translates to:
  /// **'The profiles on this phone are replaced with those of {server}. Channels that use one of yours alert for every message again, until you pick another.'**
  String libraryReplaceProfiles(String server);

  /// No description provided for @libraryReplaceOk.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get libraryReplaceOk;

  /// No description provided for @libraryNoServer.
  ///
  /// In en, this message translates to:
  /// **'There is no paired server to read from now.'**
  String get libraryNoServer;

  /// No description provided for @copyTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy to this radio'**
  String get copyTitle;

  /// No description provided for @copySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Channels and contacts from a server, once'**
  String get copySubtitle;

  /// No description provided for @copyServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get copyServer;

  /// No description provided for @copyIntro.
  ///
  /// In en, this message translates to:
  /// **'Copies from {server} what you choose. It is done once: later changes on the server do not come along. Nothing is changed on the server or removed from the radio.'**
  String copyIntro(String server);

  /// No description provided for @copyChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get copyChannels;

  /// No description provided for @copyOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only an owner of the server can copy its channels.'**
  String get copyOwnerOnly;

  /// No description provided for @copyNoChannels.
  ///
  /// In en, this message translates to:
  /// **'The radio has every channel of this server.'**
  String get copyNoChannels;

  /// No description provided for @copyContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get copyContacts;

  /// No description provided for @copyContactsHint.
  ///
  /// In en, this message translates to:
  /// **'With their saved paths.'**
  String get copyContactsHint;

  /// No description provided for @copyPathsOnly.
  ///
  /// In en, this message translates to:
  /// **'On the radio already: only the saved paths are copied'**
  String get copyPathsOnly;

  /// No description provided for @copyStart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Copy} other{Copy ({count})}}'**
  String copyStart(int count);

  /// No description provided for @copyProgress.
  ///
  /// In en, this message translates to:
  /// **'Copying: {done} of {total}'**
  String copyProgress(int done, int total);

  /// No description provided for @copyStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get copyStop;

  /// No description provided for @copyDone.
  ///
  /// In en, this message translates to:
  /// **'Copied {done} of {total}'**
  String copyDone(int done, int total);

  /// No description provided for @copyNotTried.
  ///
  /// In en, this message translates to:
  /// **'Not copied'**
  String get copyNotTried;

  /// No description provided for @copyAgain.
  ///
  /// In en, this message translates to:
  /// **'Copy more'**
  String get copyAgain;

  /// No description provided for @libraryRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Refreshed'**
  String get libraryRefreshed;

  /// No description provided for @libraryStale.
  ///
  /// In en, this message translates to:
  /// **'Not everything could be refreshed: the server did not answer or refused. The last copy stays.'**
  String get libraryStale;

  /// No description provided for @libraryNotAsked.
  ///
  /// In en, this message translates to:
  /// **'This server needs pairing again; the copy is not refreshed.'**
  String get libraryNotAsked;

  /// No description provided for @copyPartly.
  ///
  /// In en, this message translates to:
  /// **'The contact is on the radio, but not every path was copied: {reason}'**
  String copyPartly(String reason);

  /// No description provided for @notifyProfilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Which messages of a channel alert'**
  String get notifyProfilesSubtitle;

  /// No description provided for @regionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where a channel\'s messages are passed on'**
  String get regionsSubtitle;

  /// No description provided for @regionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Regions a channel\'s messages can be sent into: only repeaters that allow the region pass them on. Pick one for a channel on its page, the radio\'s default on \"My radio\".'**
  String get regionsIntro;

  /// No description provided for @regionUsedBy.
  ///
  /// In en, this message translates to:
  /// **'Used by {channels}'**
  String regionUsedBy(String channels);

  /// No description provided for @regionFromServer.
  ///
  /// In en, this message translates to:
  /// **'From the server'**
  String get regionFromServer;

  /// No description provided for @regionDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete region {name}?'**
  String regionDeleteTitle(String name);

  /// No description provided for @regionDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It goes off this radio\'s list. Stored messages keep its name.'**
  String get regionDeleteBody;

  /// No description provided for @regionDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted.'**
  String regionDeleted(String name);

  /// No description provided for @errRegionInUse.
  ///
  /// In en, this message translates to:
  /// **'A channel uses this region. Choose another one for the channel first.'**
  String get errRegionInUse;

  /// No description provided for @errRegionDefault.
  ///
  /// In en, this message translates to:
  /// **'This is the radio\'s default region. Choose another default on \"My radio\" first.'**
  String get errRegionDefault;

  /// No description provided for @errRegionFromServer.
  ///
  /// In en, this message translates to:
  /// **'This region comes from the server and would be added again. Switch to your own list first.'**
  String get errRegionFromServer;

  /// No description provided for @libraryRegionsNote.
  ///
  /// In en, this message translates to:
  /// **'New regions of the server are added by themselves. You can add your own too.'**
  String get libraryRegionsNote;

  /// No description provided for @librarySourceChange.
  ///
  /// In en, this message translates to:
  /// **'Change source'**
  String get librarySourceChange;

  /// No description provided for @libraryMakeOwn.
  ///
  /// In en, this message translates to:
  /// **'Switch to own'**
  String get libraryMakeOwn;

  /// No description provided for @libraryNowOwn.
  ///
  /// In en, this message translates to:
  /// **'The list is your own now.'**
  String get libraryNowOwn;

  /// No description provided for @observerIntroRadio.
  ///
  /// In en, this message translates to:
  /// **'Publishes every packet the radio hears to public packet analyzers, or to an MQTT broker of your own, as long as the phone is connected to the radio. Off by default.'**
  String get observerIntroRadio;

  /// No description provided for @observerInfoRadio.
  ///
  /// In en, this message translates to:
  /// **'What becomes public: every packet your radio hears, its name and key, model, firmware and radio settings, the version of this app and the location code. The repeaters on the way of the packets tell roughly where the radio was, and when.\n\nPackets over 173 bytes are missing, because the radio does not report them to the phone.\n\nWith mobile data expect about 10 MB a day for each broker; on a busy mesh more.'**
  String get observerInfoRadio;

  /// No description provided for @observerPresetTokenRadio.
  ///
  /// In en, this message translates to:
  /// **'No login or password: the broker accepts a token the radio signs with its own key.'**
  String get observerPresetTokenRadio;

  /// No description provided for @observerBrokerDeleteRadio.
  ///
  /// In en, this message translates to:
  /// **'All radios of this phone stop publishing to it.'**
  String get observerBrokerDeleteRadio;

  /// No description provided for @observerRadioAway.
  ///
  /// In en, this message translates to:
  /// **'the radio is not connected'**
  String get observerRadioAway;

  /// No description provided for @observerNoBrokers.
  ///
  /// In en, this message translates to:
  /// **'no broker is switched on'**
  String get observerNoBrokers;

  /// No description provided for @observerNeedsIata.
  ///
  /// In en, this message translates to:
  /// **'A location code (IATA) is needed.'**
  String get observerNeedsIata;

  /// No description provided for @observerCannotSign.
  ///
  /// In en, this message translates to:
  /// **'The firmware of the radio cannot sign the login.'**
  String get observerCannotSign;

  /// No description provided for @observerSignFailed.
  ///
  /// In en, this message translates to:
  /// **'The radio did not sign the login. Tried again in a few minutes.'**
  String get observerSignFailed;

  /// No description provided for @observerRefused.
  ///
  /// In en, this message translates to:
  /// **'The broker refused the login. Tried again every 10 minutes.'**
  String get observerRefused;

  /// No description provided for @observerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The broker cannot be reached.'**
  String get observerUnreachable;

  /// No description provided for @observerLost.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost.'**
  String get observerLost;

  /// No description provided for @observerNeedsPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is missing: it is never copied. Open the broker and type it.'**
  String get observerNeedsPassword;

  /// No description provided for @observerUnknownPreset.
  ///
  /// In en, this message translates to:
  /// **'This version of the app does not know this kind of broker.'**
  String get observerUnknownPreset;

  /// No description provided for @libraryReplaceBrokers.
  ///
  /// In en, this message translates to:
  /// **'The MQTT brokers on this phone, and their passwords, are replaced with the list of {server}. It comes without passwords.'**
  String libraryReplaceBrokers(String server);

  /// No description provided for @libraryBrokersNote.
  ///
  /// In en, this message translates to:
  /// **'The list is only read here. The switch counts for this radio alone, and passwords are typed on the phone.'**
  String get libraryBrokersNote;

  /// No description provided for @observerWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Only over Wi-Fi'**
  String get observerWifiOnly;

  /// No description provided for @observerWifiOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing is published over mobile data.'**
  String get observerWifiOnlyHint;

  /// No description provided for @observerNoWifi.
  ///
  /// In en, this message translates to:
  /// **'the phone is not on Wi-Fi'**
  String get observerNoWifi;

  /// No description provided for @observerDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This broker is on the list already.'**
  String get observerDuplicate;

  /// No description provided for @observerBrokerChanged.
  ///
  /// In en, this message translates to:
  /// **'This broker has changed meanwhile. Go back, open it again and check its address.'**
  String get observerBrokerChanged;

  /// No description provided for @errLoginRefused.
  ///
  /// In en, this message translates to:
  /// **'The node refused the login.'**
  String get errLoginRefused;

  /// No description provided for @loginNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Logged in. The password was not saved, as it may not be the right one.'**
  String get loginNotSaved;

  /// No description provided for @logoutBodyRadio.
  ///
  /// In en, this message translates to:
  /// **'The phone stops logging in again; the room may still send posts.'**
  String get logoutBodyRadio;

  /// No description provided for @roomAutoLoginHintRadio.
  ///
  /// In en, this message translates to:
  /// **'The phone logs in again when the radio was restarted, a post got no answer, or the room was silent for 12 hours.'**
  String get roomAutoLoginHintRadio;

  /// No description provided for @roomMuteHintRadio.
  ///
  /// In en, this message translates to:
  /// **'Posts do not alert.'**
  String get roomMuteHintRadio;

  /// No description provided for @roomPasswordForgetBodyRadio.
  ///
  /// In en, this message translates to:
  /// **'The phone will no longer keep it.'**
  String get roomPasswordForgetBodyRadio;

  /// No description provided for @roomPasswordHintRadio.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty if the room already knows your radio.'**
  String get roomPasswordHintRadio;

  /// No description provided for @roomPasswordSavedRadio.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get roomPasswordSavedRadio;

  /// No description provided for @roomPasswordSaveHintRadio.
  ///
  /// In en, this message translates to:
  /// **'Kept on this phone for logins; it is not checked now.'**
  String get roomPasswordSaveHintRadio;

  /// No description provided for @roomStaleRadio.
  ///
  /// In en, this message translates to:
  /// **'the room may have forgotten the login: log in again'**
  String get roomStaleRadio;

  /// No description provided for @savePasswordOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Save the password on this phone'**
  String get savePasswordOnPhone;

  /// No description provided for @useSavedPasswordRadio.
  ///
  /// In en, this message translates to:
  /// **'Use the saved password'**
  String get useSavedPasswordRadio;

  /// No description provided for @searchRooms.
  ///
  /// In en, this message translates to:
  /// **'Search rooms'**
  String get searchRooms;

  /// No description provided for @cleanupFiltersInfoRadio.
  ///
  /// In en, this message translates to:
  /// **'Without filters every contact is shown, none ticked. With them a contact must match all. These are always left where they are: protected contacts, favourites, contacts with messages or with their own saved paths, repeaters of saved paths and those you have logged in to, and rooms you are logged in to. Blocked contacts are never deleted.'**
  String get cleanupFiltersInfoRadio;

  /// No description provided for @cleanupNotHeardInfoRadio.
  ///
  /// In en, this message translates to:
  /// **'By when the radio last heard it. A contact without that date never matches.'**
  String get cleanupNotHeardInfoRadio;

  /// No description provided for @cleanupWhereManual.
  ///
  /// In en, this message translates to:
  /// **'Radio: contacts on the radio. They can be moved to the server\'s memory or deleted for good. Memory: contacts only the server knows. They can be put on the radio or forgotten. Both: only to delete.'**
  String get cleanupWhereManual;

  /// No description provided for @cleanupWhereRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio: contacts on the radio. They can be moved to the phone or deleted for good. Phone: contacts only this phone knows. They can be put on the radio or forgotten. Both: only to delete.'**
  String get cleanupWhereRadio;

  /// No description provided for @cleanupScopePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get cleanupScopePhone;

  /// No description provided for @cleanupMoveTickedCache.
  ///
  /// In en, this message translates to:
  /// **'Move ticked to the memory ({n})'**
  String cleanupMoveTickedCache(int n);

  /// No description provided for @cleanupPushTicked.
  ///
  /// In en, this message translates to:
  /// **'Put ticked on the radio ({n})'**
  String cleanupPushTicked(int n);

  /// No description provided for @cleanupConfirmTitleCache.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Move 1 contact to the memory?} other{Move {n} contacts to the memory?}}'**
  String cleanupConfirmTitleCache(int n);

  /// No description provided for @cleanupConfirmTitlePush.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Put 1 contact on the radio?} other{Put {n} contacts on the radio?}}'**
  String cleanupConfirmTitlePush(int n);

  /// No description provided for @cleanupConfirmPush.
  ///
  /// In en, this message translates to:
  /// **'Ignored ones among them will no longer be ignored.'**
  String get cleanupConfirmPush;

  /// No description provided for @cleanupFreePlaces.
  ///
  /// In en, this message translates to:
  /// **'Free places on the radio: {n}.'**
  String cleanupFreePlaces(int n);

  /// No description provided for @cleanupNoRoom.
  ///
  /// In en, this message translates to:
  /// **'Not enough room on the radio: {free} free, {n} ticked.'**
  String cleanupNoRoom(int n, int free);

  /// No description provided for @cleanupPush.
  ///
  /// In en, this message translates to:
  /// **'Put on radio'**
  String get cleanupPush;

  /// No description provided for @cleanupConfirmForgetRadio.
  ///
  /// In en, this message translates to:
  /// **'Off the radio, and this phone forgets them until the radio hears them again.'**
  String get cleanupConfirmForgetRadio;

  /// No description provided for @cleanupConfirmForgetPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone forgets them until the radio hears them again.'**
  String get cleanupConfirmForgetPhone;

  /// No description provided for @cleanupDoneCache.
  ///
  /// In en, this message translates to:
  /// **'Moved to the memory: {n}'**
  String cleanupDoneCache(int n);

  /// No description provided for @cleanupDonePush.
  ///
  /// In en, this message translates to:
  /// **'Put on the radio: {n}'**
  String cleanupDonePush(int n);

  /// No description provided for @cleanupFailedPush.
  ///
  /// In en, this message translates to:
  /// **'Not put on the radio: {n}'**
  String cleanupFailedPush(int n);

  /// No description provided for @cleanupProgressPush.
  ///
  /// In en, this message translates to:
  /// **'Put on the radio: {n} of {total}'**
  String cleanupProgressPush(int n, int total);

  /// No description provided for @cleanupMayLeavePush.
  ///
  /// In en, this message translates to:
  /// **'You may leave this screen, but keep the app open until it is done.'**
  String get cleanupMayLeavePush;

  /// No description provided for @cleanupMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get cleanupMove;

  /// No description provided for @cleanupMoveTicked.
  ///
  /// In en, this message translates to:
  /// **'Move ticked to the phone ({n})'**
  String cleanupMoveTicked(int n);

  /// No description provided for @cleanupConfirmTitleRadio.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Move 1 contact to the phone?} other{Move {n} contacts to the phone?}}'**
  String cleanupConfirmTitleRadio(int n);

  /// No description provided for @cleanupConfirmRadio.
  ///
  /// In en, this message translates to:
  /// **'They leave the radio and stay on this phone. While they are there, the radio cannot write to them or read their messages.'**
  String get cleanupConfirmRadio;

  /// No description provided for @cleanupProgressRadio.
  ///
  /// In en, this message translates to:
  /// **'Moved {n} of {total}'**
  String cleanupProgressRadio(int n, int total);

  /// No description provided for @cleanupFailedRadio.
  ///
  /// In en, this message translates to:
  /// **'Not moved: {n}'**
  String cleanupFailedRadio(int n);

  /// No description provided for @cleanupMayLeaveRadio.
  ///
  /// In en, this message translates to:
  /// **'You may leave this screen, the phone goes on.'**
  String get cleanupMayLeaveRadio;

  /// No description provided for @cleanupDoneRadio.
  ///
  /// In en, this message translates to:
  /// **'Moved to the phone: {n}'**
  String cleanupDoneRadio(int n);

  /// No description provided for @cleanupCancelledRadio.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Moved before that: {n}'**
  String cleanupCancelledRadio(int n);

  /// No description provided for @errNoPath.
  ///
  /// In en, this message translates to:
  /// **'The path to it is not known, and it answers this only along one. Log in first, or set its path.'**
  String get errNoPath;

  /// No description provided for @errAnswerOpen.
  ///
  /// In en, this message translates to:
  /// **'Not sent: the answer to the last command may still come, and would be taken for that of this one. Try again in half a minute.'**
  String get errAnswerOpen;

  /// No description provided for @errRegionLoad.
  ///
  /// In en, this message translates to:
  /// **'Not sent: after region load the repeater reads every later command as a line of the list.'**
  String get errRegionLoad;

  /// No description provided for @errBadAnswer.
  ///
  /// In en, this message translates to:
  /// **'It answered something this app does not understand.'**
  String get errBadAnswer;

  /// No description provided for @repeatersNoneRadio.
  ///
  /// In en, this message translates to:
  /// **'No repeater on the radio.'**
  String get repeatersNoneRadio;

  /// No description provided for @repeatersListedRadio.
  ///
  /// In en, this message translates to:
  /// **'My repeaters'**
  String get repeatersListedRadio;

  /// No description provided for @repeaterPasswordHintRadio.
  ///
  /// In en, this message translates to:
  /// **'Admin or guest password, at most 15 characters. Empty: the role the repeater keeps for this radio, else a guest login when the guest password is the default blank one.'**
  String get repeaterPasswordHintRadio;

  /// No description provided for @repeaterClockBehindRadio.
  ///
  /// In en, this message translates to:
  /// **'Its clock is {d} behind.'**
  String repeaterClockBehindRadio(Object d);

  /// No description provided for @rsApplyPasswordWarningRadio.
  ///
  /// In en, this message translates to:
  /// **'From now on you log in to this repeater with the new admin password. A password saved on this phone follows it.'**
  String get rsApplyPasswordWarningRadio;

  /// No description provided for @rsApplyNameNoteRadio.
  ///
  /// In en, this message translates to:
  /// **'Others, and this phone too, see the new name after the repeater\'s next advert.'**
  String get rsApplyNameNoteRadio;

  /// No description provided for @rsSavedPasswordUpdatedRadio.
  ///
  /// In en, this message translates to:
  /// **'The password saved on this phone is now the new one.'**
  String get rsSavedPasswordUpdatedRadio;

  /// No description provided for @rsSavedPasswordNotStoredRadio.
  ///
  /// In en, this message translates to:
  /// **'The password saved on this phone could not be changed. Log in with the new password and save it.'**
  String get rsSavedPasswordNotStoredRadio;

  /// No description provided for @rsActClockSyncRadio.
  ///
  /// In en, this message translates to:
  /// **'Set its clock by this phone'**
  String get rsActClockSyncRadio;

  /// No description provided for @errFloodUnsure.
  ///
  /// In en, this message translates to:
  /// **'No reply. The region may have been moved, and may let flood through now, which was denied before.'**
  String get errFloodUnsure;

  /// No description provided for @radioAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get radioAdvanced;

  /// No description provided for @ownConsoleHint.
  ///
  /// In en, this message translates to:
  /// **'Commands for this radio itself'**
  String get ownConsoleHint;

  /// No description provided for @ownConsoleIntro.
  ///
  /// In en, this message translates to:
  /// **'Commands go to your radio {name} exactly as typed. Nothing goes on air. Tap a command to edit it again.'**
  String ownConsoleIntro(String name);

  /// No description provided for @ownConsoleSilent.
  ///
  /// In en, this message translates to:
  /// **'Done. The radio does not answer this command.'**
  String get ownConsoleSilent;

  /// No description provided for @ownConsoleConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The phone may lose the radio after this command: it switches off, or leaves the Wi-Fi. To send it, type the radio\'s name: {name}'**
  String ownConsoleConfirmBody(String name);

  /// No description provided for @ownConsoleClearHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'The commands saved on this phone for this radio are removed. The console window stays.'**
  String get ownConsoleClearHistoryBody;

  /// No description provided for @wifiTitle.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi of the radio'**
  String get wifiTitle;

  /// No description provided for @wifiHint.
  ///
  /// In en, this message translates to:
  /// **'The network the radio joins'**
  String get wifiHint;

  /// No description provided for @wifiNone.
  ///
  /// In en, this message translates to:
  /// **'This radio, or its firmware, has no Wi-Fi.'**
  String get wifiNone;

  /// No description provided for @wifiEnabled.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi on'**
  String get wifiEnabled;

  /// No description provided for @wifiNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network name (SSID)'**
  String get wifiNetwork;

  /// No description provided for @wifiNetworkBad.
  ///
  /// In en, this message translates to:
  /// **'1 to 32 bytes'**
  String get wifiNetworkBad;

  /// No description provided for @wifiPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get wifiPassword;

  /// No description provided for @wifiPasswordKept.
  ///
  /// In en, this message translates to:
  /// **'Empty: the password stays as it is. The app does not read it from the radio.'**
  String get wifiPasswordKept;

  /// No description provided for @wifiPasswordNew.
  ///
  /// In en, this message translates to:
  /// **'Another network needs its password.'**
  String get wifiPasswordNew;

  /// No description provided for @wifiPasswordBad.
  ///
  /// In en, this message translates to:
  /// **'8 to 63 characters'**
  String get wifiPasswordBad;

  /// No description provided for @wifiOpen.
  ///
  /// In en, this message translates to:
  /// **'Network without a password'**
  String get wifiOpen;

  /// No description provided for @wifiConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected, address {ip}'**
  String wifiConnectedAs(String ip);

  /// No description provided for @wifiNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get wifiNotConnected;

  /// No description provided for @wifiSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. It counts after a reboot of the radio.'**
  String get wifiSaved;

  /// No description provided for @wifiLoseTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the Wi-Fi?'**
  String get wifiLoseTitle;

  /// No description provided for @wifiLoseBody.
  ///
  /// In en, this message translates to:
  /// **'The phone reaches this radio over Wi-Fi. If the new settings are wrong, it is out of reach after a reboot, until you connect over Bluetooth or USB.'**
  String get wifiLoseBody;

  /// No description provided for @identityTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity key'**
  String get identityTitle;

  /// No description provided for @identityHint.
  ///
  /// In en, this message translates to:
  /// **'Copy it, or give the radio another one'**
  String get identityHint;

  /// No description provided for @identityExport.
  ///
  /// In en, this message translates to:
  /// **'Show the private key'**
  String get identityExport;

  /// No description provided for @identityExportHint.
  ///
  /// In en, this message translates to:
  /// **'A copy lets you bring this radio\'s identity back, also on other hardware.'**
  String get identityExportHint;

  /// No description provided for @identityExportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Whoever has this key can pose as you and read your direct messages. It cannot be revoked. Show it only where nobody else can see the screen.'**
  String get identityExportConfirm;

  /// No description provided for @identityShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get identityShow;

  /// No description provided for @identityCopyHint.
  ///
  /// In en, this message translates to:
  /// **'Keep it in a password manager. What you copy may be read by other apps.'**
  String get identityCopyHint;

  /// No description provided for @identityImport.
  ///
  /// In en, this message translates to:
  /// **'Give the radio another key'**
  String get identityImport;

  /// No description provided for @identityImportHint.
  ///
  /// In en, this message translates to:
  /// **'The radio becomes another node: with another key, and a new, empty entry in the app. The history so far stays under the old entry.'**
  String get identityImportHint;

  /// No description provided for @identityField.
  ///
  /// In en, this message translates to:
  /// **'Private key (128 hex digits)'**
  String get identityField;

  /// No description provided for @identityImportConfirm.
  ///
  /// In en, this message translates to:
  /// **'The key the radio has now is overwritten. Without a copy it is gone for good, and your contacts will know the radio only by the new one.'**
  String get identityImportConfirm;

  /// No description provided for @identityImportButton.
  ///
  /// In en, this message translates to:
  /// **'Overwrite the key'**
  String get identityImportButton;

  /// No description provided for @identitySame.
  ///
  /// In en, this message translates to:
  /// **'The radio already has this key.'**
  String get identitySame;

  /// No description provided for @identityChanged.
  ///
  /// In en, this message translates to:
  /// **'The radio has a new key: {key}'**
  String identityChanged(String key);

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Factory reset'**
  String get resetTitle;

  /// No description provided for @resetHint.
  ///
  /// In en, this message translates to:
  /// **'Wipes the radio: settings, contacts, channels and the key'**
  String get resetHint;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'Everything on the radio is wiped: settings, contacts, channels, waiting messages and the identity key. Without a copy of the key this identity is gone for good. The history on the phone stays.\n\nTo go on, type the radio\'s name: {name}'**
  String resetBody(String name);

  /// No description provided for @resetButton.
  ///
  /// In en, this message translates to:
  /// **'Wipe'**
  String get resetButton;

  /// No description provided for @resetDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'The radio is wiped'**
  String get resetDoneTitle;

  /// No description provided for @resetDoneBody.
  ///
  /// In en, this message translates to:
  /// **'It starts with a new key, so add it to the app again. A Bluetooth PIN of its own is gone too: enter the one on the radio\'s screen, or usually 123456 for a radio without one. If it does not connect over Bluetooth, first remove it from the paired devices in the phone\'s Bluetooth settings.'**
  String get resetDoneBody;

  /// No description provided for @radioNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Radio name'**
  String get radioNameLabel;

  /// No description provided for @errKeyDisabled.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware does not give its key out or take another.'**
  String get errKeyDisabled;

  /// No description provided for @errInvalidKey.
  ///
  /// In en, this message translates to:
  /// **'This is not a private key the radio can use.'**
  String get errInvalidKey;

  /// No description provided for @packetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Live packet log'**
  String get packetsTitle;

  /// No description provided for @packetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything the radio hears, as it comes'**
  String get packetsSubtitle;

  /// No description provided for @packetsHint.
  ///
  /// In en, this message translates to:
  /// **'The last {max} packets, kept only while this screen is open. Packets over {bytes} bytes are missing: the radio does not report them.'**
  String packetsHint(int max, int bytes);

  /// No description provided for @packetsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Listening. Packets show up here as the radio hears them.'**
  String get packetsWaiting;

  /// No description provided for @packetsPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get packetsPause;

  /// No description provided for @packetsResume.
  ///
  /// In en, this message translates to:
  /// **'Go on'**
  String get packetsResume;

  /// No description provided for @packetsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the list'**
  String get packetsClear;

  /// No description provided for @packetsBytes.
  ///
  /// In en, this message translates to:
  /// **'{n} B'**
  String packetsBytes(int n);

  /// No description provided for @packetsRegion.
  ///
  /// In en, this message translates to:
  /// **'region {name}'**
  String packetsRegion(String name);

  /// No description provided for @packetsRegionUnknown.
  ///
  /// In en, this message translates to:
  /// **'unknown region'**
  String get packetsRegionUnknown;

  /// No description provided for @packetsFlood.
  ///
  /// In en, this message translates to:
  /// **'flood'**
  String get packetsFlood;

  /// No description provided for @packetsDirect.
  ///
  /// In en, this message translates to:
  /// **'direct'**
  String get packetsDirect;

  /// No description provided for @packetsHops.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{no hops} one{1 hop} other{{n} hops}}'**
  String packetsHops(int n);

  /// No description provided for @packetsCut.
  ///
  /// In en, this message translates to:
  /// **'incomplete'**
  String get packetsCut;

  /// No description provided for @packetReq.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get packetReq;

  /// No description provided for @packetResponse.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get packetResponse;

  /// No description provided for @packetText.
  ///
  /// In en, this message translates to:
  /// **'Direct message'**
  String get packetText;

  /// No description provided for @packetAck.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgement'**
  String get packetAck;

  /// No description provided for @packetAdvert.
  ///
  /// In en, this message translates to:
  /// **'Advert'**
  String get packetAdvert;

  /// No description provided for @packetChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel message'**
  String get packetChannel;

  /// No description provided for @packetChannelData.
  ///
  /// In en, this message translates to:
  /// **'Channel data'**
  String get packetChannelData;

  /// No description provided for @packetAnonReq.
  ///
  /// In en, this message translates to:
  /// **'Request without a login'**
  String get packetAnonReq;

  /// No description provided for @packetPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get packetPath;

  /// No description provided for @packetTrace.
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get packetTrace;

  /// No description provided for @packetMultipart.
  ///
  /// In en, this message translates to:
  /// **'Part of a series'**
  String get packetMultipart;

  /// No description provided for @packetControl.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get packetControl;

  /// No description provided for @packetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get packetCustom;

  /// No description provided for @packetUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unreadable'**
  String get packetUnknown;

  /// No description provided for @resetUnsureTitle.
  ///
  /// In en, this message translates to:
  /// **'The radio is probably wiped'**
  String get resetUnsureTitle;

  /// No description provided for @resetUnsureBody.
  ///
  /// In en, this message translates to:
  /// **'The radio took the command but has not come back, so this is not certain. If it connects again under this entry, it was not wiped. Otherwise add it to the app again: it has a new key. For Bluetooth, first remove it from the paired devices in the phone\'s Bluetooth settings, then enter the PIN on the radio\'s screen (without a screen usually 123456).'**
  String get resetUnsureBody;

  /// No description provided for @errNotWiped.
  ///
  /// In en, this message translates to:
  /// **'The radio came back with its old key: it was not wiped.'**
  String get errNotWiped;

  /// No description provided for @errKeyUnsure.
  ///
  /// In en, this message translates to:
  /// **'It is not certain whether the radio took the key. If this entry says that another radio answers, add the radio to the app again.'**
  String get errKeyUnsure;

  /// No description provided for @alertsOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts for new messages?'**
  String get alertsOfferTitle;

  /// No description provided for @alertsOfferBody.
  ///
  /// In en, this message translates to:
  /// **'The app can alert you while it is in the background. You can change this in Settings, and per channel.'**
  String get alertsOfferBody;

  /// No description provided for @alertsOfferBodyServers.
  ///
  /// In en, this message translates to:
  /// **'The app can alert you while it is in the background: for this radio and for your servers. You can change this in Settings, and per channel.'**
  String get alertsOfferBodyServers;

  /// No description provided for @alertsOfferNo.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get alertsOfferNo;

  /// No description provided for @alertsOfferYes.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get alertsOfferYes;

  /// No description provided for @toPhoneN.
  ///
  /// In en, this message translates to:
  /// **'To the phone ({n})'**
  String toPhoneN(int n);

  /// No description provided for @toRadioN.
  ///
  /// In en, this message translates to:
  /// **'To the radio ({n})'**
  String toRadioN(int n);

  /// No description provided for @keptOnPhoneCount.
  ///
  /// In en, this message translates to:
  /// **'{n} kept on this phone only.'**
  String keptOnPhoneCount(int n);

  /// No description provided for @takeTitle.
  ///
  /// In en, this message translates to:
  /// **'Contacts of a server to the phone'**
  String get takeTitle;

  /// No description provided for @takeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All of them at once, for names and routes. Not onto the radio.'**
  String get takeSubtitle;

  /// No description provided for @takeIntro.
  ///
  /// In en, this message translates to:
  /// **'Keeps the contacts that {server} knows, also the ignored ones, on this phone for this radio: names in chats, positions on the maps and routes. They do not go onto the radio. It is done once; do it again to get the new ones.'**
  String takeIntro(String server);

  /// No description provided for @takeStart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Keep on the phone} other{Keep on the phone ({count})}}'**
  String takeStart(int count);

  /// No description provided for @takeDone.
  ///
  /// In en, this message translates to:
  /// **'New: {added}. Updated: {updated}. There already: {same}.'**
  String takeDone(int added, int updated, int same);

  /// No description provided for @newNodesTitle.
  ///
  /// In en, this message translates to:
  /// **'New nodes'**
  String get newNodesTitle;

  /// No description provided for @newNodesPhone.
  ///
  /// In en, this message translates to:
  /// **'Keep them on the phone only'**
  String get newNodesPhone;

  /// No description provided for @newNodesPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'New nodes go to the contacts of the phone: you see them in the list, on the map and in routes. They take no room on the radio.'**
  String get newNodesPhoneHint;

  /// No description provided for @newNodesAsk.
  ///
  /// In en, this message translates to:
  /// **'Let them wait for my approval'**
  String get newNodesAsk;

  /// No description provided for @newNodesAskHint.
  ///
  /// In en, this message translates to:
  /// **'You decide on each of them: to the phone, to the radio, or reject.'**
  String get newNodesAskHint;

  /// No description provided for @newNodesRadio.
  ///
  /// In en, this message translates to:
  /// **'Add them to the radio'**
  String get newNodesRadio;

  /// No description provided for @newNodesRadioHint.
  ///
  /// In en, this message translates to:
  /// **'The radio adds each node it hears, until its list is full.'**
  String get newNodesRadioHint;

  /// No description provided for @newNodesFirstMessage.
  ///
  /// In en, this message translates to:
  /// **'The radio can only read direct messages of its own contacts. Someone who is not on it cannot write to you first: the message is lost, and neither the radio nor the app says so. Put the people you want to hear from on the radio.'**
  String get newNodesFirstMessage;

  /// No description provided for @newNodesWhere.
  ///
  /// In en, this message translates to:
  /// **'Whether the radio adds nodes by itself is stored in the radio and counts in other apps too. You can change this later: Contacts, Waiting for approval.'**
  String get newNodesWhere;

  /// No description provided for @newNodesLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave as it is'**
  String get newNodesLeave;

  /// No description provided for @manualApprovalHintRadio.
  ///
  /// In en, this message translates to:
  /// **'The radio does not add new nodes by itself'**
  String get manualApprovalHintRadio;

  /// No description provided for @autoIgnoreRadio.
  ///
  /// In en, this message translates to:
  /// **'New nodes on the phone only'**
  String get autoIgnoreRadio;

  /// No description provided for @consoleOtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Start the firmware update?'**
  String get consoleOtaTitle;

  /// No description provided for @consoleOtaBody.
  ///
  /// In en, this message translates to:
  /// **'{name} goes on working and waits for new firmware, over a Wi-Fi network of its own (MeshCore-OTA) or over Bluetooth, depending on the board. You have to be near it to upload the file. A restart of the repeater ends the waiting.'**
  String consoleOtaBody(String name);

  /// No description provided for @consoleOtaStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get consoleOtaStart;

  /// No description provided for @confirmNameLenient.
  ///
  /// In en, this message translates to:
  /// **'Letters and digits are enough. Case, symbols and emoji do not count.'**
  String get confirmNameLenient;

  /// No description provided for @consoleTempRadioTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the radio settings for a while?'**
  String get consoleTempRadioTitle;

  /// No description provided for @consoleTempRadioBody.
  ///
  /// In en, this message translates to:
  /// **'{name} switches to these radio settings and cannot be reached with yours until the time you gave in minutes is over. Then it goes back by itself.'**
  String consoleTempRadioBody(String name);

  /// No description provided for @consoleClockRebootTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset the clock and restart?'**
  String get consoleClockRebootTitle;

  /// No description provided for @consoleClockRebootBody.
  ///
  /// In en, this message translates to:
  /// **'{name} sets its clock back to 15 May 2024 and restarts. It does not answer this command. Set its clock afterwards, or other nodes may ignore its adverts.'**
  String consoleClockRebootBody(String name);

  /// No description provided for @consoleRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this command?'**
  String get consoleRiskTitle;

  /// No description provided for @consoleRiskBody.
  ///
  /// In en, this message translates to:
  /// **'{name} may not come back from this command: it may switch off, become unreachable or get another key.'**
  String consoleRiskBody(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
