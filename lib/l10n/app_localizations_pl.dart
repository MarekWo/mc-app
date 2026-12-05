// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'mc-app';

  @override
  String get serversTitle => 'Serwery';

  @override
  String get addServer => 'Dodaj serwer';

  @override
  String get noServersYet =>
      'Nie ma jeszcze serwera. Sparuj ten telefon ze swoim mc-server: w jego interfejsie WWW otwórz Urządzenia i pokaż kod parowania.';

  @override
  String get serverAddress => 'Adres serwera';

  @override
  String get proxySection => 'Logowanie do proxy (HTTP Basic)';

  @override
  String get proxySectionHint =>
      'Tylko gdy proxy przed serwerem pyta o użytkownika i hasło.';

  @override
  String get proxyUser => 'Użytkownik proxy';

  @override
  String get proxyPassword => 'Hasło proxy';

  @override
  String get pairingCode => 'Kod parowania';

  @override
  String get deviceName => 'Nazwa urządzenia';

  @override
  String get scanQr => 'Skanuj kod QR';

  @override
  String get pairButton => 'Sparuj';

  @override
  String get errInvalidAddress =>
      'Wpisz adres http lub https, bez nazwy użytkownika.';

  @override
  String get errEnterCode => 'Wpisz kod parowania.';

  @override
  String get errProxyAuth =>
      'Proxy przed serwerem wymaga logowania. Wpisz użytkownika i hasło proxy.';

  @override
  String get errProxyAuthWrong => 'Proxy odrzuciło tego użytkownika lub hasło.';

  @override
  String get errSetupRequired =>
      'Serwer nie ma jeszcze hasła właściciela. Najpierw dokończ konfigurację w interfejsie WWW.';

  @override
  String get errAppTooOld =>
      'Ten serwer wymaga nowszej wersji mc-app. Zaktualizuj aplikację.';

  @override
  String get errApiUnsupported =>
      'Ten serwer używa wersji API, której ta aplikacja nie zna.';

  @override
  String get errPairingNotOffered => 'Ten serwer nie oferuje kodów parowania.';

  @override
  String errPairFailed(String reason) {
    return 'Parowanie nie powiodło się ($reason).';
  }

  @override
  String errUnreachable(String reason) {
    return 'Nie można połączyć się z serwerem ($reason).';
  }

  @override
  String get errQrNotPairing =>
      'Ten kod QR nie jest kodem parowania mc-server.';

  @override
  String get plainHttpWarning =>
      'Zwykłe HTTP: token idzie bez szyfrowania. Używaj tylko we własnej sieci.';

  @override
  String get legacyTitle => 'Potrzebna aktualizacja serwera';

  @override
  String legacyBody(String address, String version) {
    return 'Serwer pod adresem $address działa na mc-webui $version, które nie ma API dla tej aplikacji. Zaktualizuj serwer do 3.0 (aktualizacja jednym kliknięciem w jego interfejsie WWW) albo korzystaj dalej z interfejsu WWW w przeglądarce.';
  }

  @override
  String get noConversations => 'Nie ma jeszcze rozmów.';

  @override
  String get statusOffline => 'Offline: pokazuję zapisane dane';

  @override
  String get statusConnecting => 'Łączenie…';

  @override
  String get statusLive => 'Połączono';

  @override
  String get statusRevoked =>
      'To urządzenie zostało usunięte na serwerze. Sparuj je ponownie.';

  @override
  String syncFailed(String reason) {
    return 'Ostatnia synchronizacja nie powiodła się ($reason).';
  }

  @override
  String get messagesEmpty => 'Nie ma jeszcze zapisanych wiadomości.';

  @override
  String get you => 'Ty';

  @override
  String get deliveryPending => 'wysyłanie';

  @override
  String get deliveryDelivered => 'dostarczono';

  @override
  String get deliveryFailed => 'nie dostarczono';

  @override
  String hops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przeskoków',
      few: '$count przeskoki',
      one: '1 przeskok',
      zero: 'bezpośrednio',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get notificationsSwitch => 'Powiadomienia';

  @override
  String get notificationsSwitchSubtitle =>
      'Utrzymuje połączenie z serwerami w tle. Android pokazuje wtedy stałe powiadomienie.';

  @override
  String get notificationPermissionDenied =>
      'Android nie pozwala mc-app pokazywać powiadomień. Zezwól na nie w ustawieniach systemu.';

  @override
  String get batteryTitle => 'Optymalizacja baterii';

  @override
  String get batteryExempt =>
      'mc-app nie jest optymalizowana: powiadomienia przychodzą od razu.';

  @override
  String get batteryNotExempt =>
      'mc-app jest optymalizowana: na części telefonów (Samsung) powiadomienia przychodzą wtedy z opóźnieniem, czasem godzinnym.';

  @override
  String get batteryExplain =>
      'Żeby powiadomienia przychodziły od razu, Android musi pozwolić mc-app utrzymać połączenie, gdy telefon śpi. Na następnym ekranie pokaż wszystkie aplikacje, znajdź mc-app i wybierz „Nie optymalizuj” (Samsung: Aplikacje, mc-app, Bateria, Bez ograniczeń).';

  @override
  String get batteryOpenSettings => 'Otwórz ustawienia baterii';

  @override
  String get batteryWarningBanner =>
      'Powiadomienia mogą się spóźniać: optymalizacja baterii jest włączona dla mc-app.';

  @override
  String get fix => 'Napraw';

  @override
  String get removeServer => 'Usuń serwer';

  @override
  String removeServerConfirm(String name) {
    return 'Usunąć $name z tego telefonu? Zapisane wiadomości zostaną tu usunięte. Urządzenie zostaje na liście serwera, dopóki go tam nie odwołasz.';
  }

  @override
  String get cancel => 'Anuluj';

  @override
  String get remove => 'Usuń';

  @override
  String get roleViewer => 'widz';

  @override
  String get roleOwner => 'właściciel';

  @override
  String get serviceStarting => 'Uruchamianie…';

  @override
  String serviceConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Połączono z $count serwerami',
      few: 'Połączono z $count serwerami',
      one: 'Połączono z serwerem',
    );
    return '$_temp0';
  }

  @override
  String serviceConnecting(int live, int total) {
    return 'Połączono z $live z $total, ponawiam…';
  }

  @override
  String get serviceNoNetwork => 'Czekam na sieć';

  @override
  String get serviceNoServers => 'Brak sparowanego serwera';

  @override
  String get channelMessages => 'Wiadomości';

  @override
  String get channelMessagesSilent => 'Wiadomości (bez dźwięku)';

  @override
  String get channelConnection => 'Połączenie';

  @override
  String get channelConnectionDescription =>
      'Stałe powiadomienie, gdy mc-app utrzymuje połączenie z serwerami';

  @override
  String get scanTitle => 'Skanuj kod parowania';

  @override
  String get scanHint =>
      'Skieruj aparat na kod QR z ekranu Urządzenia na serwerze.';

  @override
  String get refresh => 'Odśwież';

  @override
  String get unknownSender => 'nieznany';

  @override
  String get composerHint => 'Wiadomość';

  @override
  String get send => 'Wyślij';

  @override
  String byteCounter(int used, int max) {
    return '$used/$max bajtów';
  }

  @override
  String byteCounterNoLimit(int used) {
    return '$used bajtów';
  }

  @override
  String textTooLongChannel(int max) {
    return 'Za długa: radio obcina wiadomość na kanale po $max bajtach (najpierw idzie jego nazwa).';
  }

  @override
  String textTooLong(int max) {
    return 'Za długa: najwyżej $max bajtów.';
  }

  @override
  String get outgoingSending => 'wysyłanie…';

  @override
  String get outgoingStalled => 'jeszcze niepotwierdzona, dotknij, aby ponowić';

  @override
  String outgoingUnknown(String reason) {
    return 'mogła nie wyjść ($reason), dotknij';
  }

  @override
  String outgoingFailed(String reason) {
    return 'nie wysłano ($reason), dotknij';
  }

  @override
  String get retry => 'Ponów';

  @override
  String get sendAgain => 'Wyślij ponownie';

  @override
  String get discard => 'Odrzuć';

  @override
  String get sendAgainTitle => 'Wysłać ponownie?';

  @override
  String get sendAgainBody =>
      'Radio nie potwierdziło tej wiadomości. Mogła już wyjść; ponowne wysłanie może dostarczyć ją dwa razy.';

  @override
  String get resend => 'Powtórz w eterze';

  @override
  String get resendHint =>
      'Ten sam pakiet jeszcze raz, dla przemienników, które go nie usłyszały.';

  @override
  String get resendDone => 'Powtórzono.';

  @override
  String resendFailed(String reason) {
    return 'Nie powtórzono ($reason).';
  }

  @override
  String get copyText => 'Kopiuj tekst';

  @override
  String get copied => 'Skopiowano.';

  @override
  String olderFailed(String reason) {
    return 'Nie udało się wczytać starszych wiadomości ($reason).';
  }

  @override
  String get noOlder => 'Początek rozmowy.';

  @override
  String unknownContact(String prefix) {
    return 'Nieznany kontakt $prefix';
  }

  @override
  String echoes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'słyszana $count×',
      few: 'słyszana $count×',
      one: 'słyszana 1×',
    );
    return '$_temp0';
  }

  @override
  String get openWebUi => 'Pełny interfejs WWW';

  @override
  String get webUiOpenInBrowser => 'Otwórz w przeglądarce';

  @override
  String webUiLoadFailed(String reason) {
    return 'Strona się nie wczytała ($reason).';
  }

  @override
  String get legacyOpenWebUi => 'Otwórz interfejs WWW';

  @override
  String get legacySave =>
      'Zachowaj ten serwer na liście (tylko interfejs WWW)';

  @override
  String legacyServerSubtitle(String version) {
    return 'tylko interfejs WWW (serwer $version)';
  }

  @override
  String get wrapperImportTitle => 'Serwery z poprzedniej aplikacji';

  @override
  String get wrapperImportBody =>
      'mc-webui (wcześniejsza wersja tej aplikacji) miała zapisane te adresy. Dotknij adresu, aby sparować z nim ten telefon; kod parowania pokaże interfejs WWW serwera (Urządzenia).';

  @override
  String get wrapperImportDismiss => 'Nie teraz';

  @override
  String get wrapperImportProxy => 'zapisane logowanie do proxy';

  @override
  String get diagnosticLog => 'Dziennik diagnostyczny';

  @override
  String diagnosticLogSubtitle(String path) {
    return 'Zapisuje zdarzenia połączenia (bez treści wiadomości i haseł) w $path';
  }

  @override
  String version(String version) {
    return 'Wersja $version';
  }
}
