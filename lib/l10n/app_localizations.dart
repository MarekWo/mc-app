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
  /// **'The server at {address} runs mc-webui {version}, which has no API for this app. Update the server to 3.0 (the one-click updater in its web UI), or keep using its web UI in a browser.'**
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

  /// No description provided for @readOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Read-only in this version: sending comes later.'**
  String get readOnlyNote;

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
