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

  /// No description provided for @noServersYet.
  ///
  /// In en, this message translates to:
  /// **'No server yet. Pair this phone with your mc-server: in its web UI open Devices and show a pairing code.'**
  String get noServersYet;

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
  /// **'Keeps a connection to your servers in the background. Android shows a permanent notification while it runs.'**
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
  /// **'No paired server'**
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
  /// **'Permanent notice while mc-app keeps a connection to your servers'**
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
  /// **'Messages from {name} will be hidden on every device of this server. You can unblock in the web UI.'**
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
  /// **'Region of this channel\'s sends (set it in the web UI)'**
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
