// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get imagePreviewsSwitch => 'Podgląd obrazków w czatach';

  @override
  String get imagePreviewsSubtitle =>
      'Pokazuje obrazek pod linkiem do obrazka (.jpg, .png, .gif, .webp). Obrazek jest pobierany prosto ze strony z linku, więc ta strona widzi adres IP telefonu, także przy wiadomościach od innych osób. Wyłączone: widać tylko link.';

  @override
  String get imagePreviewLabel => 'Podgląd obrazka';

  @override
  String get imageOpenBrowser => 'Otwórz w przeglądarce';

  @override
  String get imageLoadFailed => 'Nie udało się wczytać obrazka.';

  @override
  String get appTitle => 'mc-app';

  @override
  String get serversTitle => 'Serwery';

  @override
  String get addServer => 'Dodaj serwer';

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
  String get demoTitle => 'Nie masz własnego serwera?';

  @override
  String get demoHint =>
      'Wypróbuj publiczny serwer demo jako gość: czytaj kanały i pisz na nich. Nic nie trzeba konfigurować; dostęp wygasa po 14 dniach nieużywania.';

  @override
  String get demoButton => 'Wypróbuj demo';

  @override
  String get demoRejoinHint =>
      'Twój dostęp do demo wygasł (długo nieużywany albo demo zostało wyczyszczone). Dołącz ponownie jednym dotknięciem.';

  @override
  String get demoRejoinButton => 'Dołącz do demo ponownie';

  @override
  String get demoBadge => 'demo';

  @override
  String errDemoFailed(String reason) {
    return 'Nie udało się dołączyć do demo ($reason).';
  }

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
    return 'Serwer pod adresem $address działa na mc-webui $version, które nie ma API dla tej aplikacji. Zaktualizuj serwer do 3.0 (instrukcja: meshcore.marwoj.net/mc-app) albo korzystaj dalej z interfejsu WWW w przeglądarce.';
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
      'Powiadomienia o nowych wiadomościach z serwerów i z połączonego radia. Aby odbierać je z serwerów, aplikacja utrzymuje połączenie w tle, a Android pokazuje wtedy stałe powiadomienie. Połączenie z radiem i jego stałe powiadomienie działają także po wyłączeniu tego przełącznika.';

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
  String get serviceNoServers => 'Brak połączenia do utrzymania';

  @override
  String get channelMessages => 'Wiadomości';

  @override
  String get channelMessagesSilent => 'Wiadomości (bez dźwięku)';

  @override
  String get channelConnection => 'Połączenie';

  @override
  String get channelConnectionDescription =>
      'Stałe powiadomienie, gdy mc-app utrzymuje połączenie z serwerami lub z radiem';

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
  String unreadAlerts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nieprzeczytanych powiadomień',
      few: '$n nieprzeczytane powiadomienia',
      one: '1 nieprzeczytane powiadomienie',
    );
    return '$_temp0';
  }

  @override
  String composerHintAs(String name) {
    return 'Piszesz jako $name';
  }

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
  String get pushAndSendAgain => 'Wgraj do radia i wyślij ponownie';

  @override
  String get outNotOnRadio => 'kontaktu nie ma w radiu';

  @override
  String get dmNotOnRadioHint =>
      'Tego kontaktu nie ma w radiu, więc wiadomości nie wyjdą.';

  @override
  String get outContactUnknown => 'serwer nie zna tego kontaktu';

  @override
  String get outChannelUnknown => 'serwer nie ma już tego kanału';

  @override
  String get outNotConnected => 'serwer nie ma połączenia z radiem';

  @override
  String get outRadioTimeout => 'radio nie odpowiedziało';

  @override
  String get outRadioRejected => 'radio odmówiło';

  @override
  String get outScopeTimeout => 'radio nie przyjęło regionu';

  @override
  String get outRadioChanged => 'serwer obsługuje teraz inne radio';

  @override
  String get outLoginRequired => 'najpierw zaloguj się do tego pokoju';

  @override
  String get outReadOnly => 'w tym pokoju możesz tylko czytać';

  @override
  String get outForbidden => 'to urządzenie nie może tu wysyłać';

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

  @override
  String actionFailed(String reason) {
    return 'Nie udało się: $reason';
  }

  @override
  String get add => 'Dodaj';

  @override
  String get addByKey => 'Dodaj po kluczu';

  @override
  String get addByLink => 'Dodaj z linku';

  @override
  String get addByQr => 'Zeskanuj kod QR';

  @override
  String get addContactTitle => 'Dodać ten kontakt?';

  @override
  String get addSavedPath => 'Zapisz ścieżkę';

  @override
  String get addToCacheOnly => 'Tylko w pamięci serwera';

  @override
  String get addToCacheOnlyHint => 'Serwer go zna, ale nie trafia do radia';

  @override
  String advertAgo(String when) {
    return 'ogłoszenie $when';
  }

  @override
  String get advertSent => 'Ogłoszenie wysłane do sąsiadów';

  @override
  String agoDays(int n) {
    return '$n d temu';
  }

  @override
  String agoHours(int n) {
    return '$n godz. temu';
  }

  @override
  String agoMinutes(int n) {
    return '$n min temu';
  }

  @override
  String get agoNow => 'przed chwilą';

  @override
  String get applyPath => 'Ustaw w radiu';

  @override
  String approveN(int n) {
    return 'Zatwierdź ($n)';
  }

  @override
  String approveProblems(String reasons) {
    return 'Nie dodano: $reasons';
  }

  @override
  String approvedCount(int n) {
    return 'Dodano do radia: $n.';
  }

  @override
  String get autoAddAuto => 'Nowe kontakty dodawane automatycznie';

  @override
  String get autoAddManual => 'Nowe kontakty czekają na zatwierdzenie';

  @override
  String get autoAddTap => 'Dotknij, aby odczytać z radia';

  @override
  String get autoAddTitle => 'Dodawanie nowych kontaktów';

  @override
  String get autoAddTypes => 'Typy dodawane automatycznie';

  @override
  String get autoAddUnsupported => 'Firmware radia nie ma reguł dla typów.';

  @override
  String get autoIgnore => 'Ignoruj ogłoszenia nieznanych węzłów';

  @override
  String get autoIgnoreHint =>
      'Nic nie czeka na zatwierdzenie; nowe węzły są oznaczane jako ignorowane';

  @override
  String get blockContact => 'Zablokuj';

  @override
  String get blockContactHint => 'Jego wiadomości są ukrywane';

  @override
  String get contactAdded => 'Kontakt dodany';

  @override
  String get contactDeleted => 'Kontakt usunięty';

  @override
  String get contactGone => 'Ten kontakt nie jest (już) znany.';

  @override
  String get contactName => 'Nazwa';

  @override
  String get contactType => 'Typ';

  @override
  String contactsCount(int shown, int onRadio) {
    return 'Widocznych: $shown · w radiu: $onRadio';
  }

  @override
  String get copyLink => 'Kopiuj link';

  @override
  String get currentPath => 'Ścieżka w radiu';

  @override
  String get delete => 'Usuń';

  @override
  String get deleteContact => 'Usuń…';

  @override
  String deleteContactTitle(String name) {
    return 'Usunąć $name?';
  }

  @override
  String get deleteEverywhere => 'Zapomnij wszędzie';

  @override
  String get deleteFromRadio => 'Z radia (zostaw w pamięci serwera)';

  @override
  String get distance => 'Odległość od radia';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get errBadKey => '64 znaki szesnastkowe';

  @override
  String get errBadPath => 'To nie jest ścieżka o takim rozmiarze hasha';

  @override
  String get errContactExists => 'Już jest znany';

  @override
  String get errContactHidden => 'Jest ignorowany lub zablokowany';

  @override
  String get errContactsFull => 'W radiu nie ma miejsca na kolejne kontakty';

  @override
  String get errForbidden => 'Tylko właściciel może to zrobić';

  @override
  String get errNameTooLong => 'Najwyżej 31 bajtów';

  @override
  String get errNotAContact => 'To nie jest kontakt MeshCore.';

  @override
  String get errNotConnected => 'Serwer nie ma połączenia z radiem';

  @override
  String get errNotOnDevice => 'Nie ma go w radiu';

  @override
  String get errOffline => 'Brak połączenia z serwerem';

  @override
  String get errOwnKey => 'To jest samo radio';

  @override
  String get errOwnUnknown => 'Klucz radia nie jest jeszcze znany';

  @override
  String get errProtected => 'Jest chroniony';

  @override
  String get errRadioBusy => 'Radio jest zajęte, spróbuj ponownie';

  @override
  String get errRadioChanged => 'Serwer obsługuje teraz inne radio';

  @override
  String get errRadioTimeout => 'Radio nie odpowiedziało';

  @override
  String get favourite => 'Ulubiony';

  @override
  String get filterCache => 'Tylko w pamięci';

  @override
  String get filterFavourites => 'Ulubione';

  @override
  String get filterOnRadio => 'W radiu';

  @override
  String get firstSeen => 'Pierwszy raz';

  @override
  String get hashSize => 'Rozmiar hasha ścieżki';

  @override
  String hashSizeBytes(int n) {
    return '$n B';
  }

  @override
  String get hopLimit => 'Limit przeskoków';

  @override
  String get hopLimitDirect => 'Tylko bezpośrednie';

  @override
  String hopLimitN(int n) {
    return 'Do $n';
  }

  @override
  String get hopLimitNone => 'Bez limitu';

  @override
  String get ignoreContact => 'Ignoruj';

  @override
  String get ignoreContactHint => 'Już nigdy nie czeka na zatwierdzenie';

  @override
  String get keepPath => 'Zachowaj ścieżkę';

  @override
  String get keepPathInfo =>
      'Gdy wiadomość prywatna nie dostaje potwierdzenia, ponowienia idą ścieżką z radia i zapisanymi ścieżkami, ale nie kasują ścieżki i nie przechodzą na flood. Gdy radio nie ma ścieżki do tego kontaktu, pierwsze wysłania i tak idą floodem, nawet przy zapisanych ścieżkach.';

  @override
  String get keepPathHint => 'Ponowienia DM trzymają tę ścieżkę (bez floodu)';

  @override
  String get lastAdvert => 'Ostatnie ogłoszenie';

  @override
  String get lastHeard => 'Ostatnio słyszany';

  @override
  String get linkHint => 'meshcore://contact/add?… albo klucz publiczny';

  @override
  String get loading => 'Wczytywanie…';

  @override
  String get locationDenied => 'Brak zgody na lokalizację';

  @override
  String get locationUnavailable =>
      'Pozycja niedostępna (czy lokalizacja jest włączona?)';

  @override
  String get loggedIn => 'Zalogowano';

  @override
  String get loggedOut => 'Wylogowano';

  @override
  String get loggingIn => 'Logowanie… (pokój odpowiada przez radio)';

  @override
  String get login => 'Zaloguj';

  @override
  String get loginTimeout =>
      'Brak odpowiedzi: złe hasło albo pokój poza zasięgiem';

  @override
  String loginTitle(String name) {
    return 'Logowanie do $name';
  }

  @override
  String get logout => 'Wyloguj';

  @override
  String get logoutBody =>
      'Radio przestaje logować się ponownie; pokój może nadal przysyłać posty.';

  @override
  String logoutTitle(String name) {
    return 'Wylogować z $name?';
  }

  @override
  String get makePrimary => 'Ustaw jako główną';

  @override
  String get manualApproval => 'Zatwierdzaj nowe kontakty ręcznie';

  @override
  String get manualApprovalHint => 'Nowe węzły czekają na tej liście';

  @override
  String get mapEmpty => 'Brak kontaktów z pozycją (dla tych filtrów).';

  @override
  String get maybeDone => 'Mogło się jednak udać.';

  @override
  String get moveToCache => 'Zdejmij z radia';

  @override
  String get movedToCache => 'Zdjęto z radia (zostaje w pamięci serwera)';

  @override
  String get myContact => 'Mój kontakt (QR)';

  @override
  String get myLocation => 'Moja pozycja';

  @override
  String get neverHeard => 'nigdy';

  @override
  String get next => 'Dalej';

  @override
  String get noContacts => 'Brak kontaktów.';

  @override
  String get noPending => 'Nikt nie czeka.';

  @override
  String get noPosition => 'nieznana';

  @override
  String get noRooms => 'Brak pokoi (room serverów) w radiu.';

  @override
  String get noSavedPaths => 'Brak zapisanych ścieżek.';

  @override
  String get openChat => 'Wiadomość';

  @override
  String get overwriteOldest => 'Zastępuj najstarszy, gdy pełne';

  @override
  String get overwriteOldestHint => 'Ulubione zostają';

  @override
  String get ownRadio => 'Własne radio';

  @override
  String get path => 'Ścieżka';

  @override
  String get pathDirect => 'bezpośrednio';

  @override
  String get pathFlood => 'flood';

  @override
  String pathHops(int n, String path) {
    return 'przeskoki: $n ($path)';
  }

  @override
  String get pathHops2 => 'Przeskoki (hex, np. a1,b2)';

  @override
  String get pathInputHint => 'Puste: bezpośrednio';

  @override
  String pathMaxHops(int n) {
    return 'Limit przeskoków przy tym rozmiarze hasha: $n';
  }

  @override
  String get pathLabel => 'Etykieta';

  @override
  String get pathNotOnRadio => 'nie ma w radiu';

  @override
  String get pathReset => 'Przywrócono flood';

  @override
  String get pathSaved => 'Ścieżka zapisana';

  @override
  String get pathSet => 'Ścieżka ustawiona w radiu';

  @override
  String get paths => 'Ścieżki';

  @override
  String pathsOf(String name) {
    return 'Ścieżki: $name';
  }

  @override
  String get pendingTitle => 'Czekające na zatwierdzenie';

  @override
  String get pickServer => 'Na którym serwerze dodać?';

  @override
  String get position => 'Pozycja';

  @override
  String get primaryPath => 'Główna (przywracana po ponowieniach)';

  @override
  String get protectContact => 'Chroń';

  @override
  String get protectContactHint =>
      'Nigdy nie usuwany, ignorowany ani blokowany';

  @override
  String get publicKey => 'Klucz publiczny';

  @override
  String get publicKeyHint => '64 znaki szesnastkowe';

  @override
  String get pushToRadio => 'Wgraj do radia';

  @override
  String get pushedToRadio => 'Wgrano do radia';

  @override
  String get qrCode => 'Kod QR';

  @override
  String rejectN(int n) {
    return 'Odrzuć ($n)';
  }

  @override
  String rejectedCount(int n) {
    return 'Odrzucono: $n';
  }

  @override
  String get resetPath => 'Przywróć flood';

  @override
  String get roleAdmin => 'administrator';

  @override
  String get roleGuest => 'gość (bez pisania)';

  @override
  String get roleReadOnly => 'tylko odczyt';

  @override
  String get roleReadWrite => 'odczyt i zapis';

  @override
  String roomHeard(String when) {
    return 'słyszany $when';
  }

  @override
  String roomLoggedIn(String role) {
    return 'Zalogowano: $role';
  }

  @override
  String get roomLoginToPost => 'Zaloguj się do pokoju, aby pisać.';

  @override
  String get roomNotLoggedIn => 'Niezalogowany';

  @override
  String get roomPassword => 'Hasło pokoju';

  @override
  String get roomPasswordHint =>
      'Trafia tylko do Twojego serwera, nigdy nie jest zapisywane w telefonie';

  @override
  String get roomStale =>
      'radio połączyło się ponownie: zaloguj się jeszcze raz';

  @override
  String get save => 'Zapisz';

  @override
  String get saveCurrentPath => 'Zapisz tę ścieżkę';

  @override
  String get savePasswordOnServer =>
      'Zapisz hasło na serwerze (automatyczne ponowne logowanie)';

  @override
  String get savedFromCurrent => 'zapisana z radia';

  @override
  String get savedPaths => 'Zapisane ścieżki';

  @override
  String get savedPathsHint => 'Ponowienia DM przechodzą przez nie po kolei';

  @override
  String get scanContactHint => 'Skieruj na kod QR kontaktu MeshCore';

  @override
  String get searchContacts => 'Szukaj kontaktów';

  @override
  String get searchMap => 'Szukaj na mapie';

  @override
  String get selectAll => 'Wszystkie';

  @override
  String get selectNone => 'Żadne';

  @override
  String get setPath => 'Ustaw ścieżkę';

  @override
  String get share => 'Udostępnij';

  @override
  String get shareAdvert => 'Wyślij jego ogłoszenie sąsiadom';

  @override
  String get showOnMap => 'Mapa';

  @override
  String get signedAdvert => 'Podpisane ogłoszenie';

  @override
  String get signedAdvertHint => 'Serwer sprawdzi podpis';

  @override
  String get storedInCache => 'tylko w pamięci serwera';

  @override
  String get storedOnRadio => 'w radiu';

  @override
  String get storedWhere => 'Zapisany';

  @override
  String get tabChats => 'Czaty';

  @override
  String get tabContacts => 'Kontakty';

  @override
  String get tabMap => 'Mapa';

  @override
  String get tabRooms => 'Pokoje';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get batteryScaleTitle => 'Procent baterii radia';

  @override
  String get batteryScaleLinear => 'Liniowo';

  @override
  String get batteryScaleCurve => 'Krzywa rozładowania';

  @override
  String get batteryScaleHint =>
      'Jak z napięcia liczony jest procent baterii nad czatami. Liniowo: 3,0 V to 0%, a 4,2 V to 100%, podobnie jak w aplikacji MeshCore. Krzywa rozładowania: bliżej tego, ile energii zostało w baterii litowej, więc w środku skali pokazuje mniej. Kolory ostrzeżeń są w obu takie same.';

  @override
  String get batteryUnitHint =>
      'Bateria radia: dotknij, żeby przełączyć procenty i wolty';

  @override
  String get mapFromPhone => 'Pozycja telefonu na mapach';

  @override
  String get mapFromPhoneHint =>
      'Mapy pokazują Cię tam, gdzie jest telefon, a nie w pozycji zapisanej w radiu. Pozycja telefonu jest odczytywana tylko wtedy, gdy mapa jest na ekranie; nie jest zapisywana, wysyłana ani wpisywana do radia. Wyłącz to dla radia, które stoi w jednym miejscu. Bez zgody na lokalizację albo bez pozycji mapy używają pozycji radia.';

  @override
  String get routeMapOwnPhone =>
      'Niebieska kropka to miejsce, w którym telefon jest teraz, a nie to, w którym wiadomość została odebrana.';

  @override
  String get routeMapOwnNow =>
      'Niebieska kropka to Twoje obecne miejsce. Ta wiadomość jest starsza i mogła być odebrana lub wysłana gdzie indziej, więc linia do Ciebie jest przerywana.';

  @override
  String get themeTitle => 'Motyw';

  @override
  String get typeChat => 'Czat';

  @override
  String get typeRepeater => 'Repeater';

  @override
  String get typeRoom => 'Pokój';

  @override
  String get typeSensor => 'Czujnik';

  @override
  String get typeUnknown => 'Nieznany';

  @override
  String get unfavourite => 'Usuń z ulubionych';

  @override
  String get useSavedPassword => 'Użyj hasła zapisanego na serwerze';

  @override
  String get filterTitle => 'Filtr';

  @override
  String get filterClear => 'Wyczyść';

  @override
  String get filterAllTypes => 'Wszystkie';

  @override
  String get filterAllPlaces => 'Wszędzie';

  @override
  String get clockAhead => 'zegar węzła w przyszłości';

  @override
  String get yesterday => 'Wczoraj';

  @override
  String get unreadDivider => 'Nowe wiadomości';

  @override
  String get msgReply => 'Odpowiedz';

  @override
  String get msgQuote => 'Cytuj';

  @override
  String get msgEdit => 'Edytuj i wyślij ponownie';

  @override
  String get msgEditHint =>
      'Wstawia tekst do pola wiadomości; wysłanie tworzy nową wiadomość.';

  @override
  String get msgDetails => 'Szczegóły i ścieżki';

  @override
  String get msgAnalyzer => 'Otwórz w analizatorze';

  @override
  String msgAnalyzerIn(Object name) {
    return 'Otwórz w $name';
  }

  @override
  String get msgAnalyzerNone => 'Na serwerze nie ma ustawionego analizatora.';

  @override
  String get msgShowOnMap => 'Pokaż nadawcę na mapie';

  @override
  String msgBlock(Object name) {
    return 'Zablokuj $name';
  }

  @override
  String msgBlockBody(Object name) {
    return 'Wiadomości od $name będą ukryte na wszystkich urządzeniach tego serwera. Lista z odblokowaniem: Kontakty > menu > Zablokowani.';
  }

  @override
  String msgBlocked(Object name) {
    return 'Zablokowano $name.';
  }

  @override
  String msgIgnore(Object name) {
    return 'Ignoruj $name';
  }

  @override
  String msgIgnored(Object name) {
    return '$name jest ignorowany.';
  }

  @override
  String get resendStaleTitle => 'Powtórzyć starą wiadomość?';

  @override
  String resendStaleBody(Object age) {
    return 'Wysłano ją $age. Repeatery już jej nie pamiętają, więc dotrze do wszystkich na kanale jako nowa wiadomość.';
  }

  @override
  String get quoteTitle => 'Cytat';

  @override
  String quoteBody(int bytes) {
    return 'Wiadomość jest dłuższa niż $bytes bajtów.';
  }

  @override
  String get quoteFull => 'Cała wiadomość';

  @override
  String get quoteShort => 'Skrócona';

  @override
  String get quoteBytes => 'Bajty';

  @override
  String get routeDirect => 'Bezpośrednio';

  @override
  String get routeDamaged => 'Uszkodzona ścieżka';

  @override
  String get routeDelivered => 'odebrana';

  @override
  String get routeCopied => 'Skopiowano trasę.';

  @override
  String get detailsTitle => 'Szczegóły wiadomości';

  @override
  String get detailsSender => 'Nadawca';

  @override
  String get detailsTime => 'Odebrano';

  @override
  String get detailsSentAt => 'Wysłano';

  @override
  String get detailsSenderClock => 'Zegar nadawcy';

  @override
  String get detailsSnr => 'SNR';

  @override
  String get detailsHops => 'Skoki';

  @override
  String get detailsHashSize => 'Rozmiar hasha';

  @override
  String get detailsRegion => 'Region';

  @override
  String get detailsPacketHash => 'Hash pakietu';

  @override
  String get detailsPaths => 'Ścieżki, którymi dotarła';

  @override
  String get detailsEchoesNone => 'Nie usłyszano żadnej kopii.';

  @override
  String get copiesMissed =>
      'Trasa nie jest znana: telefon nie ma zapisu tego pakietu, na przykład dlatego, że nie był wtedy połączony z radiem.';

  @override
  String get copiesTooLong =>
      'Trasy nie są znane: radio nie zgłasza tak długich pakietów.';

  @override
  String get detailsRepeatedBy => 'Powtórzyły';

  @override
  String get detailsMore => 'Serwer podaje tylko pierwsze 200 kopii.';

  @override
  String get detailsDelivery => 'Doręczenie';

  @override
  String detailsAttempt(int n, int max) {
    return 'próba $n z $max';
  }

  @override
  String get detailsRoute => 'Trasa';

  @override
  String detailsFailed(Object reason) {
    return 'Nie udało się wczytać szczegółów ($reason).';
  }

  @override
  String hashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bajtów',
      few: '$count bajty',
      one: '1 bajt',
    );
    return '$_temp0';
  }

  @override
  String hashBytesShort(int count) {
    return '${count}B';
  }

  @override
  String echoRepeaters(int count, Object list) {
    return 'Powtórzone przez $count: $list';
  }

  @override
  String get linkLive => 'Połączono';

  @override
  String get linkConnecting => 'Łączenie…';

  @override
  String get linkOffline => 'Offline';

  @override
  String get linkRevoked => 'Parowanie cofnięte';

  @override
  String get regionNone => 'Bez regionu';

  @override
  String get regionTitle =>
      'Region wysyłek tego kanału (dotknij, aby zobaczyć lub zmienić)';

  @override
  String get mentionsNone => 'Brak pasujących nazw';

  @override
  String get shareYouShared => 'Udostępniono przez Ciebie';

  @override
  String get shareAddContact => 'Dodaj kontakt';

  @override
  String shareUpdateName(Object name) {
    return 'Zmień nazwę na $name';
  }

  @override
  String get shareInContacts => 'W kontaktach';

  @override
  String get shareInCache => 'W pamięci serwera';

  @override
  String get shareChannelHashtag => 'Kanał hashtag';

  @override
  String get shareChannelPrivate => 'Kanał prywatny';

  @override
  String shareChannelRegion(Object name) {
    return 'Region $name';
  }

  @override
  String get shareCopyLink => 'Kopiuj link';

  @override
  String get shareOpenMaps => 'Otwórz w mapach';

  @override
  String get shareCopyCoords => 'Kopiuj współrzędne';

  @override
  String shareFromRadio(Object distance, Object bearing) {
    return '$distance na $bearing od Twojego radia';
  }

  @override
  String get cliCommand => 'Polecenie zdalne (nie wykonano)';

  @override
  String channelNotHere(Object name) {
    return 'Kanału #$name nie ma w tym radiu.';
  }

  @override
  String get linkFailed => 'Nie udało się otworzyć linku.';

  @override
  String get tabRadio => 'Radio';

  @override
  String get radioTitle => 'Moje radio';

  @override
  String get radioViewerHint =>
      'Radio i repeatery są dla właściciela serwera. Jako widz możesz czytać czaty i kontakty.';

  @override
  String get radioConnected => 'połączone';

  @override
  String get radioNotConnectedShort => 'nie połączone';

  @override
  String get radioLoadFailed => 'Nie udało się odczytać radia';

  @override
  String get radioWebUiHint =>
      'Konsola, logi, Path Analyzer, kopie zapasowe i wszystko, czego jeszcze nie ma w aplikacji';

  @override
  String get radioNotConnected =>
      'Serwer nie jest teraz połączony ze swoim radiem. Widać ostatnio zapisane dane; zmiany nie są możliwe.';

  @override
  String get radioUnknown => 'Serwer nie zna jeszcze swojego radia.';

  @override
  String get radioIdentity => 'Tożsamość';

  @override
  String get radioName => 'Nazwa';

  @override
  String get radioNameHint =>
      'Inni zobaczą nową nazwę po następnym ogłoszeniu tego radia. Do 31 bajtów.';

  @override
  String get radioNameTooLong => 'Za długa';

  @override
  String get radioModel => 'Sprzęt';

  @override
  String get radioPositionSection => 'Pozycja';

  @override
  String get radioPosition => 'Pozycja';

  @override
  String get radioPositionShared =>
      'Ogłoszenia tego radia zawierają jego pozycję: każdy, kto je usłyszy, zobaczy nową.';

  @override
  String get radioAdvertLocation => 'Pozycja w ogłoszeniach';

  @override
  String get radioAdvertLocationHint =>
      'Czy ogłoszenia tego radia mówią innym, gdzie ono jest.';

  @override
  String get advertLocNone => 'Nie udostępniana';

  @override
  String get advertLocShare => 'Udostępniana';

  @override
  String get advertLocPrefs => 'Udostępniana (zapisana pozycja)';

  @override
  String get radioAdverts => 'Ogłoszenie';

  @override
  String get advertZeroHop => 'Zero hop';

  @override
  String get advertFlood => 'Flood';

  @override
  String get advertFloodConfirm =>
      'Ogłoszenie flood powtarza każdy repeater i dociera do całej sieci. Wysłać?';

  @override
  String get advertSentOwn => 'Ogłoszenie wysłane';

  @override
  String get radioParams => 'Parametry radia';

  @override
  String get radioTxPower => 'Moc nadawania';

  @override
  String get radioParamsChange => 'Zmień parametry radia';

  @override
  String get radioNetwork => 'Sieć';

  @override
  String get radioHashSize => 'Domyślny rozmiar hasha ścieżki';

  @override
  String get radioHashSizeHint =>
      'Bajty na hop w ścieżkach tego, co wysyła radio. 1 bajt: najkrótsze ścieżki, najwięcej kolizji prefiksów; 3 bajty: najdłuższe, najmniej.';

  @override
  String get radioDefaultScope => 'Domyślny zasięg regionu';

  @override
  String get radioDefaultScopeHint =>
      'Używany dla tego, co jest wysyłane bez własnego regionu (kanały bez regionu). Regionami zarządza się w interfejsie WWW.';

  @override
  String get radioNoScope => 'Brak (bez zasięgu)';

  @override
  String radioScopeWarning(String warning) {
    return 'Zapisane na serwerze, ale radio tego nie przyjęło: $warning';
  }

  @override
  String get radioWriting => 'Zapis do radia…';

  @override
  String get radioApplied => 'Gotowe: radio przyjęło zmianę';

  @override
  String radioNotApplied(String fields) {
    return 'Radio nie przyjęło:\n$fields';
  }

  @override
  String get cfgRejected => 'radio odmówiło';

  @override
  String get cfgTimeout => 'brak odpowiedzi radia (mogło przyjąć)';

  @override
  String get cfgNotStored =>
      'radio odpowiedziało OK, ale zachowało inną wartość';

  @override
  String get telemetryPolicy => 'Telemetria: kto może pytać';

  @override
  String get telemetryPolicyHint =>
      '\"Kontakty z uprawnieniem\" to kontakty z włączonym uprawnieniem (szczegóły kontaktu).';

  @override
  String get telemetryBase => 'Podstawowa (bateria)';

  @override
  String get telemetryLocation => 'Lokalizacja';

  @override
  String get telemetryEnvironment => 'Środowisko (czujniki)';

  @override
  String get telemetryNobody => 'Nikt';

  @override
  String get telemetryContacts => 'Kontakty z uprawnieniem';

  @override
  String get telemetryEveryone => 'Wszyscy';

  @override
  String get ownTelemetry => 'Własna telemetria';

  @override
  String get telemetryRead => 'Odczytaj';

  @override
  String get telemetryMayBeDenied =>
      'Kontakt, który nie pozwala Ci czytać swojej telemetrii, też nie odpowiada.';

  @override
  String get telemetryRequest => 'Poproś o telemetrię';

  @override
  String get telemetryNone => 'Brak zgłoszonych wartości.';

  @override
  String telemetryChannel(int n) {
    return 'Kanał $n';
  }

  @override
  String telemetryChannelSelf(int n) {
    return 'Kanał $n · sam węzeł';
  }

  @override
  String get telemetryMcuTemp => 'Temperatura procesora';

  @override
  String get contactTelemetry => 'Telemetria';

  @override
  String get telemetryPermissionsHint =>
      'Działa tylko tam, gdzie ustawienie telemetrii radia to \"Kontakty z uprawnieniem\" (Moje radio).';

  @override
  String get radioStatus => 'Stan';

  @override
  String get statsReadAt => 'Odczyt';

  @override
  String get statsBattery => 'Bateria';

  @override
  String get statsStorage => 'Zajęta pamięć';

  @override
  String get statsUptime => 'Czas pracy';

  @override
  String get statsContacts => 'Kontakty w radiu';

  @override
  String get statsChannels => 'Kanały';

  @override
  String get statsRssi => 'Ostatnie RSSI';

  @override
  String get statsSnr => 'Ostatnie SNR';

  @override
  String get statsNoise => 'Poziom szumu';

  @override
  String get statsAirtime => 'Czas nadawania/odbioru';

  @override
  String get statsTxAir => 'Czas nadawania';

  @override
  String get statsRxAir => 'Czas odbioru';

  @override
  String get statsUtilisation => 'Wykorzystanie kanału';

  @override
  String get statsSent => 'Pakiety wysłane';

  @override
  String get statsReceived => 'Pakiety odebrane';

  @override
  String get statsDuplicates => 'Duplikaty';

  @override
  String get statsRxErrors => 'Błędy odbioru';

  @override
  String get statsPosts => 'Posty / wysłane';

  @override
  String get statsQueue => 'Kolejka';

  @override
  String get statsErrors => 'Flagi błędów';

  @override
  String get statusSystem => 'System';

  @override
  String get statusRadio => 'Radio';

  @override
  String get statusPackets => 'Pakiety';

  @override
  String get clockTitle => 'Zegar';

  @override
  String get clockRadio => 'Zegar radia';

  @override
  String get clockServer => 'Zegar serwera';

  @override
  String get clockOffset => 'Różnica';

  @override
  String get clockNotRead => 'jeszcze nie odczytany';

  @override
  String get clockReadAt => 'Odczytano o';

  @override
  String get clockInSync => 'zgodny';

  @override
  String clockAheadBy(String d) {
    return 'radio śpieszy się o $d';
  }

  @override
  String clockBehindBy(String d) {
    return 'radio spóźnia się o $d';
  }

  @override
  String get clockRead => 'Odczytaj zegar';

  @override
  String get clockSync => 'Synchronizuj zegar';

  @override
  String get clockSyncConfirm =>
      'Ustawić zegar radia według serwera? Serwer przestawia go tylko do przodu: radio, które się śpieszy, zachowa swój czas do restartu.';

  @override
  String get clockOutcomeSet => 'Zegar ustawiony według serwera';

  @override
  String get clockOutcomeInSync => 'Zegar był już zgodny';

  @override
  String get clockOutcomeAhead =>
      'Radio śpieszy się względem serwera: nic nie zmieniono (firmware nie cofa zegara). Wyrówna to restart.';

  @override
  String get rebootTitle => 'Restart';

  @override
  String get rebootHint => 'Restartuje radio. Na kilka sekund znika z sieci.';

  @override
  String get rebootConfirm =>
      'Zrestartować radio?\n\nNa kilka sekund zniknie z sieci. Wiadomości wysłane do Ciebie w tym czasie mogą zginąć. Serwer połączy się ponownie sam.';

  @override
  String get rebootSent => 'Restart wysłany: radio się uruchamia';

  @override
  String get paramsWarning =>
      'Każdy węzeł, z którym rozmawiasz, musi mieć dokładnie tę samą częstotliwość, szerokość pasma, SF i CR. Z innymi wartościami to radio wypada z Twojej sieci: żadnych wiadomości, dopóki nie przywrócisz ich tutaj.';

  @override
  String get paramsTxWarning =>
      'Mniejsza moc: mniej węzłów słyszy to radio. Większa moc: tylko w granicach prawa w Twoim regionie.';

  @override
  String get paramsNoReboot => 'Radio przyjmuje zmianę od razu (bez restartu).';

  @override
  String get paramsConfirmTitle => 'Zmienić ustawienia radia?';

  @override
  String get paramsApply => 'Zapisz w radiu';

  @override
  String paramsCurrent(String params) {
    return 'Teraz: $params';
  }

  @override
  String get paramsPreset => 'Ustawienie regionalne';

  @override
  String get paramsFreq => 'Częstotliwość';

  @override
  String get paramsBw => 'Szerokość pasma';

  @override
  String get paramsSf => 'Spreading factor';

  @override
  String get paramsCr => 'Coding rate';

  @override
  String paramsFreqInvalid(int min, int max) {
    return 'Od $min do $max MHz';
  }

  @override
  String paramsTxInvalid(int min, int max) {
    return 'Od $min do $max dBm';
  }

  @override
  String paramsTxRange(int min, int max) {
    return 'Od $min do $max dBm w tym radiu';
  }

  @override
  String get paramsRepeatHint =>
      'Przy włączonym powtarzaniu firmware przyjmuje tylko swoje częstotliwości powtarzania. Najpierw wyłącz powtarzanie w interfejsie WWW.';

  @override
  String get positionPickHint =>
      'Dotknij mapy, użyj pozycji telefonu albo wpisz liczby.';

  @override
  String get latitude => 'Szerokość';

  @override
  String get longitude => 'Długość';

  @override
  String get myPosition => 'Moja pozycja';

  @override
  String opWaiting(int s) {
    return 'Czekam na sieć… $s s';
  }

  @override
  String get opTryAgain => 'Spróbuj ponownie';

  @override
  String opFailedTimes(int n) {
    return '($n prób bez odpowiedzi)';
  }

  @override
  String opReceivedAt(String time) {
    return 'Odpowiedź z $time';
  }

  @override
  String opShowingOlder(String time) {
    return 'Ostatnia odpowiedź, z $time:';
  }

  @override
  String get opCancelled => 'Anulowano';

  @override
  String get opNoReply =>
      'Brak odpowiedzi. Odpowiedzi często giną w eterze: spróbuj ponownie.';

  @override
  String get opLost => 'Serwer zgubił zapytanie (restart?). Spróbuj ponownie.';

  @override
  String get opTraceTooLong =>
      'Za dużo skoków na jeden trace przez to radio. Użyj mniejszej liczby albo krótszych.';

  @override
  String get opTooMany => 'Trwa inne zapytanie. Spróbuj za chwilę.';

  @override
  String get errLoginRequired => 'Najpierw zaloguj się do tego repeatera.';

  @override
  String get errAdminRequired => 'Wymaga logowania jako administrator.';

  @override
  String get errPasswordRequired => 'Nie ma zapisanego hasła: wpisz je.';

  @override
  String get errPasswordUnreadable =>
      'Zapisanego hasła nie da się odczytać na tym serwerze: wpisz je.';

  @override
  String get errNotFoundOnRadio => 'Nie znaleziono w radiu.';

  @override
  String get ownerOnly => 'Tylko dla właściciela serwera.';

  @override
  String get diagnostics => 'Diagnostyka';

  @override
  String get traceTitle => 'Śledź ścieżkę';

  @override
  String traceTitleTo(String name) {
    return 'Śledzenie do $name';
  }

  @override
  String get traceSubtitle => 'SNR na każdym skoku ścieżki';

  @override
  String get traceHint =>
      'Repeatery, przez które przejdzie śledzenie, jako hashe skoków (początki ich kluczy). Każdy zapisuje, jak dobrze usłyszał pakiet.';

  @override
  String get traceHops => 'Skoki';

  @override
  String get traceErrHex => 'Tylko hex, oddzielone przecinkami';

  @override
  String get traceErrSize =>
      'Wszystkie skoki jednego rozmiaru: 1, 2, 4 lub 8 bajtów';

  @override
  String get traceErrLong => 'Najwyżej 64 skoki';

  @override
  String get traceCut3Byte =>
      'Hashe 3-bajtowe są skrócone do 2 bajtów: śledzenie przyjmuje 1, 2, 4 lub 8.';

  @override
  String get traceReturnPath => 'Wróć tą samą drogą';

  @override
  String get traceReturnPathHint =>
      'Dodaje drogę powrotną, żeby odpowiedź wróciła do tego radia';

  @override
  String get traceStart => 'Wyślij śledzenie';

  @override
  String get traceEmpty => 'Odpowiedź nie ma skoków.';

  @override
  String get traceSnrExplained => 'SNR, z jakim każdy węzeł usłyszał pakiet:';

  @override
  String get traceBackHere => 'Z powrotem w tym radiu';

  @override
  String get traceUnknownNode => 'Nieznany węzeł';

  @override
  String traceNodeOrMore(String name, int n) {
    return '$name lub $n inne';
  }

  @override
  String pingTitle(String name) {
    return 'Ping $name';
  }

  @override
  String get pingHint =>
      'Śledzenie na jeden skok: działa dla bezpośrednich sąsiadów, którzy przekazują pakiety (repeatery, pokoje; companiony tylko z włączonym powtarzaniem).';

  @override
  String get pingStart => 'Ping';

  @override
  String get pingSnrThere => 'SNR tam';

  @override
  String get pingSnrBack => 'SNR z powrotem';

  @override
  String get pingRtt => 'Czas w obie strony';

  @override
  String get pingHash => 'Hash';

  @override
  String get repeatersTitle => 'Repeatery';

  @override
  String get repeatersSubtitle => 'Logowanie, stan, telemetria';

  @override
  String get repeatersNone => 'Brak repeatera w radiu i na liście serwera.';

  @override
  String get repeatersListed => 'Moje repeatery (lista serwera)';

  @override
  String get repeatersOnRadio => 'Inne repeatery w radiu';

  @override
  String repeaterLoggedIn(String role) {
    return 'Zalogowano jako $role';
  }

  @override
  String get repeaterPasswordSaved => 'hasło zapisane';

  @override
  String get repeaterManage => 'Repeater';

  @override
  String get repeaterMoreInWeb => 'Więcej w interfejsie WWW';

  @override
  String get repeaterMoreInWebHint =>
      'Analizator tras i reszta: strona tego repeatera w interfejsie WWW serwera.';

  @override
  String get repeaterSession => 'Sesja';

  @override
  String repeaterLastLogin(String time) {
    return 'Ostatnie logowanie: $time';
  }

  @override
  String get repeaterStaleHint =>
      'Radio połączyło się ponownie od czasu logowania. Repeater zwykle nadal nas zna; zaloguj się ponownie, gdy nie odpowiada.';

  @override
  String get repeaterNotSaved =>
      'Hasła nie zapisano (tuż wcześniej inne logowanie pozostało bez odpowiedzi): zaloguj się później ponownie, żeby je zapisać.';

  @override
  String get repeaterLoginTimeout =>
      'Brak odpowiedzi: złe hasło i zgubiona odpowiedź wyglądają tak samo. Spróbuj ponownie.';

  @override
  String get repeaterLoginAgain => 'Zaloguj ponownie';

  @override
  String get repeaterLogoutBody =>
      'Radio zapomni sesję; repeater zostawi nas na swojej liście.';

  @override
  String get repeaterNotOnRadio =>
      'Tego repeatera nie ma w radiu: dodaj go do radia (szczegóły kontaktu), żeby się zalogować.';

  @override
  String get repeaterStatus => 'Stan';

  @override
  String get repeaterRequestStatus => 'Pobierz stan';

  @override
  String get repeaterLoginFirst => 'Najpierw się zaloguj.';

  @override
  String get repeaterTelemetry => 'Telemetria';

  @override
  String get repeaterClock => 'Zegar';

  @override
  String get repeaterClockNode => 'Zegar repeatera';

  @override
  String get repeaterClockOk => 'Jego zegar jest mniej więcej dobry.';

  @override
  String repeaterClockBehind(String d) {
    return 'Jego zegar spóźnia się o $d: zsynchronizuj go w interfejsie WWW.';
  }

  @override
  String repeaterClockAhead(String d) {
    return 'Jego zegar śpieszy się o $d.';
  }

  @override
  String get repeaterPassword => 'Hasło';

  @override
  String get repeaterPasswordHint =>
      'Hasło administratora lub gościa, najwyżej 15 znaków. Puste: rola, którą repeater pamięta dla tego radia, a jeśli żadnej, logowanie gościa przy domyślnym pustym haśle gościa. Trafia tylko do serwera, nigdy nie jest zapisywane w tym telefonie.';

  @override
  String get permissionRemoteCli => 'Zdalne polecenia (CLI)';

  @override
  String get permissionRemoteCliHint =>
      'Może uruchamiać polecenia wiersza poleceń w tym radiu (firmware 1.18+).';

  @override
  String permissionRemoteCliConfirm(String name) {
    return 'Kontakt $name uzyska możliwość uruchamiania poleceń w radiu serwera przez sieć, także takich, które zmieniają jego ustawienia. Zezwolić?';
  }

  @override
  String get contactPermissions => 'Uprawnienia w tym radiu';

  @override
  String get allow => 'Zezwól';

  @override
  String get repeaterSessionUnknown =>
      'Nie ma go na liście serwera: sesja nie jest tu znana. Zaloguj się albo po prostu zapytaj (odpowie, jeśli sesja trwa).';

  @override
  String get repeaterPasswordTooLong =>
      'Najwyżej 15 bajtów (litery z ogonkami liczą się podwójnie)';

  @override
  String get repeaterPasswordBlanks => 'Bez spacji na początku i na końcu';

  @override
  String traceEndsBefore(String name) {
    return '$name nie przekazuje śledzenia (companion): śledzenie kończy się na ostatnim repeaterze przed nim.';
  }

  @override
  String get positionInvalid =>
      'Wpisz poprawną szerokość i długość geograficzną';

  @override
  String get hopAddSearch => 'Dodaj repeater';

  @override
  String get hopAddMap => 'Wybierz na mapie';

  @override
  String get hopSearch => 'Nazwa lub klucz';

  @override
  String get hopSearchHint =>
      'Fragment nazwy albo klucza (hex). Repeatery w radiu i w pamięci serwera.';

  @override
  String get hopNoMatch => 'Żaden znany repeater nie pasuje';

  @override
  String get hopPickOnMap => 'Wybierz repeater';

  @override
  String get hopPickOnMapHint =>
      'Dotknij repeatera, żeby dodać go jako następny skok. Widać tylko repeatery z pozycją.';

  @override
  String get renameServer => 'Zmień nazwę serwera';

  @override
  String get serverNameLabel => 'Nazwa';

  @override
  String get serverNameHelper =>
      'Widoczna tylko na tym telefonie. Puste pole: nazwa z adresu serwera.';

  @override
  String get jumpToLatest => 'Najnowsze wiadomości';

  @override
  String get draftLabel => 'Szkic';

  @override
  String get shareTitle => 'Udostępnij w wiadomości';

  @override
  String get shareMyContact => 'Mój kontakt';

  @override
  String get shareContact => 'Kontakt';

  @override
  String get shareChannel => 'Kanał';

  @override
  String get shareMyPosition => 'Pozycja mojego radia';

  @override
  String get shareNoPosition => 'Radio nie ma ustawionej pozycji';

  @override
  String get sharePositionFromMap => 'Pozycja z mapy';

  @override
  String get shareInsert => 'Wstaw';

  @override
  String get shareUnshareable =>
      'Tego kontaktu nie da się udostępnić (brak nazwy albo uszkodzony klucz).';

  @override
  String get shareSearchHint => 'Nazwa lub klucz';

  @override
  String get shareMe => 'ja';

  @override
  String get shareNothingFound => 'Nic nie znaleziono';

  @override
  String shareTruncated(int shown, int total) {
    return 'Pokazano $shown z $total: wpisz, aby zawęzić';
  }

  @override
  String get shareChannelNoKey =>
      'Serwer nie zna klucza tego kanału, więc nie da się go udostępnić.';

  @override
  String shareTooLong(int bytes, int max) {
    return 'Zajmuje $bytes bajtów, a wiadomość może mieć $max: nie da się go skrócić bez uszkodzenia.';
  }

  @override
  String shareOverBudget(int bytes, int max) {
    return 'Wiadomość ma teraz $bytes z $max bajtów: skróć resztę tekstu.';
  }

  @override
  String get sharePreview => 'Inni zobaczą to jako:';

  @override
  String get dmStopRetry => 'Przerwij ponawianie';

  @override
  String get dmStopRetryHint =>
      'Serwer przestanie wysyłać ją ponownie; zostanie oznaczona jako niedostarczona.';

  @override
  String get dmRetryStopped => 'Ponawianie przerwane.';

  @override
  String get dmRetryNotRunning =>
      'Nie ma czego przerywać: ponawianie już się skończyło (czeka tylko na spóźnione potwierdzenie).';

  @override
  String get dmMutualHint =>
      'Wiadomości prywatne docierają tylko wtedy, gdy obie strony mają się nawzajem w kontaktach. Od tego kontaktu nic jeszcze nie przyszło.';

  @override
  String get hideHint => 'Ukryj';

  @override
  String get blockedTitle => 'Zablokowani';

  @override
  String get blockedHint =>
      'Wiadomości zablokowanych nadawców są ukryte na wszystkich urządzeniach tego serwera.';

  @override
  String get blockedNone => 'Nikt nie jest zablokowany.';

  @override
  String get blockedContacts => 'Kontakty';

  @override
  String get blockedNames => 'Nazwy nadawców';

  @override
  String blockedSince(String time) {
    return 'od $time';
  }

  @override
  String get unblock => 'Odblokuj';

  @override
  String unblockTitle(String name) {
    return 'Odblokować $name?';
  }

  @override
  String unblockBody(String name) {
    return 'Wiadomości od $name znów będą widoczne, także te zapisane w czasie blokady.';
  }

  @override
  String unblocked(String name) {
    return 'Odblokowano $name.';
  }

  @override
  String get channelInfo => 'Kanał';

  @override
  String get channelAddTitle => 'Dodaj kanał';

  @override
  String get channelSlotsLoading => 'Odczytuję miejsca na kanały w radiu…';

  @override
  String get channelSlotsUnknown =>
      'Wolne miejsca na kanały w radiu: nieznane.';

  @override
  String channelSlotsFree(Object free, Object max) {
    return 'Wolne miejsca na kanały w radiu: $free z $max.';
  }

  @override
  String channelSlotsFull(Object max) {
    return 'Wszystkie miejsca na kanały w radiu ($max) są zajęte. Najpierw usuń jakiś kanał.';
  }

  @override
  String get channelJoinHashtag => 'Kanał hashtagowy';

  @override
  String get channelJoinHashtagHint =>
      'Publiczny kanał #nazwa: klucz wynika z nazwy';

  @override
  String get channelScanQr => 'Zeskanuj kod QR';

  @override
  String get channelPasteLink => 'Dołącz przez link';

  @override
  String get channelJoinByKey => 'Dołącz podając nazwę i klucz';

  @override
  String get channelJoinByKeyHint =>
      'Kanał prywatny, którego klucz masz od kogoś';

  @override
  String get channelCreatePrivate => 'Nowy kanał prywatny';

  @override
  String get channelCreatePrivateHint =>
      'Nowy losowy klucz; udostępnij go osobom, które mają czytać kanał';

  @override
  String get channelCreate => 'Utwórz';

  @override
  String get channelName => 'Nazwa kanału';

  @override
  String get channelNameEmpty => 'Wpisz nazwę.';

  @override
  String get channelNameTooLong =>
      'Najwyżej 31 bajtów (mniej z polskimi literami lub emoji).';

  @override
  String get channelNameChars => 'Tylko litery, cyfry, _ i - (bez spacji).';

  @override
  String get channelNameControl => 'Nazwa zawiera niedozwolone znaki.';

  @override
  String get channelNameCharsHint => 'Litery, cyfry, _ i -';

  @override
  String get channelHashtagCaseHint =>
      'Wielkość liter ma znaczenie: #Krakow i #krakow to różne kanały.';

  @override
  String get channelKeyLabel => 'Klucz kanału';

  @override
  String get channelKeyOptionalHashtag =>
      '32 znaki szesnastkowe; zostaw puste dla kanału #nazwa';

  @override
  String get channelKeyRequired => 'Kanał bez # wymaga klucza.';

  @override
  String get channelKeyFormat => 'Klucz to 32 znaki szesnastkowe (0-9, a-f).';

  @override
  String get channelKeyZero => 'Klucz z samych zer jest niedozwolony.';

  @override
  String get channelLinkHint => 'meshcore://channel/add?… albo #nazwa';

  @override
  String get channelNotALink => 'To nie jest link do kanału.';

  @override
  String get channelScanHint => 'Skieruj aparat na kod QR kanału';

  @override
  String get channelJoinTitle => 'Dołącz do kanału';

  @override
  String get channelJoin => 'Dołącz';

  @override
  String channelUseRegion(Object region) {
    return 'Wysyłaj w regionie $region';
  }

  @override
  String get channelRegionShared =>
      'Osoba, która go udostępniła, ustawiła kanałowi ten region.';

  @override
  String channelAddRegion(Object region) {
    return 'Dodaj region $region i wysyłaj w nim';
  }

  @override
  String channelRegionUnknown(Object region) {
    return 'Ten serwer nie zna jeszcze regionu $region. Bez niego Twoje wiadomości na tym kanale wyjdą bez regionu.';
  }

  @override
  String channelRegionsUnreadable(Object region) {
    return 'Nie udało się odczytać regionów: kanał zostanie dodany bez regionu $region.';
  }

  @override
  String channelNameTaken(Object name) {
    return 'W radiu jest już inny kanał o nazwie $name (z innym kluczem). Najpierw go usuń.';
  }

  @override
  String channelAlreadyJoined(Object name) {
    return 'Kanał $name już jest w radiu.';
  }

  @override
  String channelJoined(Object name) {
    return 'Dołączono do kanału $name.';
  }

  @override
  String channelCreated(Object name) {
    return 'Utworzono kanał $name.';
  }

  @override
  String get channelPublic => 'Kanał publiczny (nie da się go usunąć)';

  @override
  String get channelSlot => 'Miejsce w radiu';

  @override
  String get channelRegion => 'Region';

  @override
  String get channelRegionNone => 'Brak (domyślny radia)';

  @override
  String channelRegionFor(Object name) {
    return 'Region kanału $name';
  }

  @override
  String get channelRegionHint =>
      'Tylko repeatery zezwalające na wybrany region będą przekazywać wiadomości z tego kanału.';

  @override
  String get channelRegionCleared => 'Kanał nie ma już regionu.';

  @override
  String channelRegionSetTo(Object region) {
    return 'Ustawiono region $region.';
  }

  @override
  String get channelShare => 'Udostępnij (kod QR i link)';

  @override
  String get channelShareHint => 'Inni skanują go, żeby dołączyć';

  @override
  String get channelShareWarning =>
      'Każdy, kto ma ten kod albo link, może czytać i pisać na kanale.';

  @override
  String get channelCopyKey => 'Kopiuj klucz';

  @override
  String get channelDelete => 'Usuń kanał';

  @override
  String channelDeleteTitle(Object name) {
    return 'Usunąć kanał $name?';
  }

  @override
  String get channelDeleteBody =>
      'Kanał zostanie usunięty z radia, a serwer skasuje jego wiadomości. Tego nie da się cofnąć; możesz dołączyć ponownie, jeśli masz jego klucz.';

  @override
  String channelDeleted(Object name) {
    return 'Usunięto kanał $name.';
  }

  @override
  String get channelViewerHint =>
      'Kanały zmienia, udostępnia i usuwa tylko właściciel serwera.';

  @override
  String get channelOpen => 'Otwórz';

  @override
  String get channelAdd => 'Dodaj kanał';

  @override
  String get shareChannelJoined => 'Już jest w radiu';

  @override
  String get shareChannelConflict => 'Nazwa zajęta przez inny klucz';

  @override
  String get errNoFreeSlot =>
      'W radiu nie ma wolnego miejsca na kanał. Najpierw usuń jakiś kanał.';

  @override
  String get errChannelExists => 'Ten kanał już jest w radiu.';

  @override
  String get errChannelChanged =>
      'W tym miejscu radia jest teraz inny kanał. Odśwież i spróbuj ponownie.';

  @override
  String get errChannelProtected => 'Kanału publicznego nie da się usunąć.';

  @override
  String get errRadioStarting =>
      'Radio się uruchamia (odczytuje kanały). Spróbuj za chwilę.';

  @override
  String errInvalidRequest(Object reason) {
    return 'Serwer odmówił: $reason';
  }

  @override
  String get regionAdd => 'Dodaj region';

  @override
  String get regionName => 'Nazwa regionu';

  @override
  String get regionNameHint =>
      'Najwyżej 30 bajtów: litery, cyfry, -, \$, # i _ (np. pl, pl-ma).';

  @override
  String get regionIsDefault => 'Domyślny radia';

  @override
  String get regionListEmpty => 'Ten serwer nie ma jeszcze regionów.';

  @override
  String get searchChats => 'Szukaj czatów';

  @override
  String get chatSort => 'Sortowanie';

  @override
  String get chatSortRecent => 'Najnowsze najpierw';

  @override
  String get chatSortName => 'A-Z';

  @override
  String get noChatMatches => 'Żaden czat nie pasuje.';

  @override
  String channelDeletedOneSlot(Object name) {
    return 'Kanał $name zajmuje dwa miejsca w radiu: jedno zwolniono, kanał zostaje.';
  }

  @override
  String channelNameExists(Object name) {
    return 'W radiu jest już kanał o nazwie $name. Wybierz inną nazwę.';
  }

  @override
  String get clear => 'Wyczyść';

  @override
  String get close => 'Zamknij';

  @override
  String get notifyChannelTitle => 'Powiadomienia';

  @override
  String get notifyModeAll => 'Każda wiadomość';

  @override
  String get notifyModeAllHint => 'Powiadamia każda nowa wiadomość.';

  @override
  String get notifyModeAnyProfile => 'Dowolny z profili';

  @override
  String get notifyModeAnyProfileHint =>
      'Powiadamia, gdy wiadomość pasuje do choć jednego profilu, także dodanego później.';

  @override
  String get notifyModeAnyProfileNone =>
      'Nie ma żadnych profili, więc powiadamia każda wiadomość.';

  @override
  String get notifyModeMuted => 'Wyciszony';

  @override
  String get notifyModeMutedHint =>
      'Bez powiadomień; nieprzeczytane nadal są liczone.';

  @override
  String notifyModeProfile(Object name) {
    return 'Profil: $name';
  }

  @override
  String get notifySaved => 'Zapisano.';

  @override
  String get notifyProfilesTitle => 'Profile powiadomień';

  @override
  String get notifyProfilesManage => 'Zarządzaj profilami';

  @override
  String get notifyProfilesIntro =>
      'Profil sprawia, że ruchliwy kanał powiadamia tylko o niektórych wiadomościach: z nazwą tego radia, z danym słowem albo od danego nadawcy. Profile są zapisane na serwerze i wspólne dla wszystkich urządzeń; wybierasz je na stronie kanału. O powiadomieniu decyduje serwer, więc telefon, interfejs WWW i liczniki nieprzeczytanych zawsze się zgadzają.';

  @override
  String get notifyProfilesEmpty => 'Nie ma jeszcze profili.';

  @override
  String get notifyProfilesViewerHint =>
      'Profile i powiadomienia kanałów zmienia tylko właściciel serwera.';

  @override
  String get notifyProfileAdd => 'Nowy profil';

  @override
  String get notifyProfileEdit => 'Edycja profilu';

  @override
  String get notifyProfileName => 'Nazwa';

  @override
  String get notifyProfileNameHint => 'np. Tylko wzmianki';

  @override
  String get notifyProfileMatch => 'Powiadamiaj, gdy';

  @override
  String get notifyMatchAny => 'Pasuje dowolna reguła';

  @override
  String get notifyMatchAll => 'Pasują wszystkie';

  @override
  String get notifyProfileRules => 'Reguły';

  @override
  String get notifyRuleMention => 'Wzmianka';

  @override
  String get notifyRuleText => 'Tekst';

  @override
  String get notifyRuleSender => 'Nadawca';

  @override
  String get notifyRuleMentionHint => 'Wiadomość zawiera nazwę tego radia.';

  @override
  String get notifyRuleTextHint => 'Słowo lub fraza w wiadomości';

  @override
  String get notifyRuleSenderHint => 'Fragment nazwy nadawcy';

  @override
  String get notifyRuleAdd => 'Dodaj regułę';

  @override
  String get notifyRuleRemove => 'Usuń regułę';

  @override
  String get notifyProfileHelp =>
      'Wielkość liter i polskie znaki nie mają znaczenia („Krakow” pasuje do „Kraków”).';

  @override
  String get notifyRuleMentionShort => 'wzmianka';

  @override
  String notifyRuleTextShort(Object value) {
    return 'tekst „$value”';
  }

  @override
  String notifyRuleSenderShort(Object value) {
    return 'nadawca „$value”';
  }

  @override
  String get notifyJoinAny => ' lub ';

  @override
  String get notifyJoinAll => ' i ';

  @override
  String notifyProfileUsedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Używa go $count kanałów',
      few: 'Używają go $count kanały',
      one: 'Używa go 1 kanał',
    );
    return '$_temp0';
  }

  @override
  String get notifyProfileNameMissing => 'Nadaj profilowi nazwę.';

  @override
  String notifyProfileNameTooLong(int max) {
    return 'Nazwa może mieć najwyżej $max znaków.';
  }

  @override
  String get notifyProfileNoRules => 'Dodaj co najmniej jedną regułę.';

  @override
  String get notifyRuleValueMissing =>
      'Wpisz tekst w każdej regule typu tekst i nadawca.';

  @override
  String notifyRuleValueTooLong(int max) {
    return 'Tekst reguły może mieć najwyżej $max znaków.';
  }

  @override
  String get notifyProfileExists => 'Inny profil ma już tę nazwę.';

  @override
  String notifyProfilesTooMany(int max) {
    return 'Serwer przechowuje najwyżej $max profili.';
  }

  @override
  String notifyProfileDeleteTitle(Object name) {
    return 'Usunąć $name?';
  }

  @override
  String get notifyProfileDeleteBody =>
      'Profil zostanie usunięty z serwera dla wszystkich urządzeń.';

  @override
  String notifyProfileDeleteUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Używa go $count kanałów, które znów będą',
      few: 'Używają go $count kanały, które znów będą',
      one: 'Używa go 1 kanał, który znów będzie',
    );
    return '$_temp0 powiadamiać o każdej wiadomości.';
  }

  @override
  String notifyProfileDeleted(Object name) {
    return 'Usunięto $name.';
  }

  @override
  String get roomSettings => 'Ustawienia pokoju';

  @override
  String get roomMute => 'Wycisz';

  @override
  String get roomMuteHint =>
      'Posty nie powiadamiają (na żadnym urządzeniu tego serwera).';

  @override
  String get roomAutoLogin => 'Loguj automatycznie';

  @override
  String get roomAutoLoginHint =>
      'Serwer loguje się ponownie po każdym połączeniu radia i co jakiś czas.';

  @override
  String get roomAutoLoginNeedsPassword => 'Wymaga zapisanego hasła.';

  @override
  String get roomSavedPassword => 'Zapisane hasło';

  @override
  String get roomPasswordSaved => 'Zapisane na serwerze';

  @override
  String get roomPasswordNone => 'Brak';

  @override
  String get roomPasswordSet => 'Zapisz';

  @override
  String get roomPasswordChange => 'Zmień';

  @override
  String get roomPasswordForget => 'Usuń';

  @override
  String roomPasswordForgetTitle(Object name) {
    return 'Usunąć zapisane hasło do $name?';
  }

  @override
  String get roomPasswordForgetBody => 'Serwer przestanie je przechowywać.';

  @override
  String get roomPasswordForgetAuto =>
      'Automatyczne logowanie przestanie działać.';

  @override
  String get roomPasswordForgotten => 'Usunięto zapisane hasło.';

  @override
  String get roomPasswordStored => 'Hasło zapisane.';

  @override
  String get roomPasswordSaveHint =>
      'Serwer użyje go przy logowaniu; teraz nie jest sprawdzane. Telefon go nie przechowuje.';

  @override
  String get roomViewers => 'Co mogą widzowie';

  @override
  String get roomViewersHidden => 'Nic (pokój jest przed nimi ukryty)';

  @override
  String get roomViewersRead => 'Czytać posty';

  @override
  String get roomViewersPost => 'Czytać i pisać';

  @override
  String get roomViewersPostHint =>
      'O ile serwer w ogóle pozwala widzom wysyłać.';

  @override
  String get searchMessages => 'Szukaj w wiadomościach';

  @override
  String searchMessagesFor(Object query) {
    return 'Szukaj „$query” w wiadomościach';
  }

  @override
  String get searchInChat => 'Szukaj w tym czacie';

  @override
  String get searchMessagesHint => 'Szukaj w wiadomościach';

  @override
  String searchInChatHint(Object name) {
    return 'Szukaj w: $name';
  }

  @override
  String get searchMessagesIntro =>
      'Wpisz słowa, aby znaleźć wiadomości we wszystkich czatach, które możesz czytać. Każde słowo musi być w wiadomości; ostatnie może być początkiem słowa. Wielkość liter i polskie znaki nie mają znaczenia.';

  @override
  String get searchNoResults => 'Nic nie znaleziono.';

  @override
  String get searchMore => 'Więcej wyników';

  @override
  String get searchTruncated =>
      'Część wiadomości nie została przeszukana (trwało to za długo). Pomogą dłuższe albo dodatkowe słowa.';

  @override
  String get searchBusy =>
      'Serwer jest zajęty innymi wyszukiwaniami. Spróbuj za chwilę.';

  @override
  String get searchInvalid =>
      'Serwer nie może tego wyszukać. Spróbuj innych słów.';

  @override
  String get searchYou => 'Ty';

  @override
  String get searchUnknownChat => 'Nieznany czat';

  @override
  String get searchNotLoaded =>
      'Ta wiadomość jest zbyt daleko wstecz, by ją tu otworzyć.';

  @override
  String get devicesTitle => 'Sparowane urządzenia';

  @override
  String get devicesIntro =>
      'Aplikacje sparowane z tym serwerem. Odebranie dostępu działa od razu; urządzenie trzeba będzie sparować ponownie.';

  @override
  String get devicesEmpty => 'Brak sparowanych urządzeń.';

  @override
  String get deviceThis => 'ta aplikacja';

  @override
  String get deviceRoleOwner => 'Właściciel';

  @override
  String get deviceRoleViewer => 'Widz';

  @override
  String get deviceRoleOwnerHint =>
      'Pełna kontrola: wysyłanie, ustawienia, radio.';

  @override
  String get deviceRoleViewerHint =>
      'Czyta; wysyła tylko wtedy, gdy serwer pozwala widzom wysyłać.';

  @override
  String get devicePairedCode => 'sparowane kodem';

  @override
  String get devicePairedPassword => 'sparowane hasłem';

  @override
  String get devicePairedDemo => 'dołączyło do demo';

  @override
  String deviceLastSeen(Object when) {
    return 'Ostatnio: $when';
  }

  @override
  String devicePairedOn(Object date) {
    return 'Sparowane: $date';
  }

  @override
  String get deviceRevoke => 'Odbierz dostęp';

  @override
  String deviceRevokeTitle(Object name) {
    return 'Odebrać dostęp: $name?';
  }

  @override
  String get deviceRevokeBody =>
      'Urządzenie od razu straci dostęp i trzeba będzie sparować je ponownie.';

  @override
  String deviceRevoked(Object name) {
    return 'Odebrano dostęp: $name.';
  }

  @override
  String get devicePairNew => 'Sparuj urządzenie';

  @override
  String get deviceNameHint => 'np. Telefon Anny (opcjonalnie)';

  @override
  String get deviceRole => 'Rola';

  @override
  String get devicePairCreate => 'Utwórz kod';

  @override
  String get devicePairTitleOwner => 'Kod parowania (właściciel)';

  @override
  String get devicePairTitleViewer => 'Kod parowania (widz)';

  @override
  String get devicePairCode => 'Kod';

  @override
  String devicePairExpiresIn(Object time) {
    return 'Ważny jeszcze $time';
  }

  @override
  String get devicePairHint =>
      'Na nowym urządzeniu: dodaj serwer i zeskanuj ten kod QR albo wpisz kod. Działa jeden raz.';

  @override
  String get devicePairExpired => 'Kod wygasł. Utwórz nowy.';

  @override
  String get devicePairCancel => 'Anuluj kod';

  @override
  String get devicePaired => 'Urządzenie sparowane.';

  @override
  String get notifyProfileUnknownRules =>
      'Ma reguły, których ta aplikacja nie zna: zmień go w interfejsie WWW.';

  @override
  String get routeMapTitle => 'Trasa na mapie';

  @override
  String get routeMapShow => 'Pokaż na mapie';

  @override
  String get routeMapOtherCopies => 'Wszystkie ścieżki';

  @override
  String routeMapPaths(Object count) {
    return 'Ścieżki wiadomości ($count)';
  }

  @override
  String get routeMapAllRepeaters => 'Wszystkie repeatery';

  @override
  String get routeMapNoRouted =>
      'Żadna kopia nie przeszła przez repeater: nie ma trasy do narysowania.';

  @override
  String get routeMapNothingPlaced =>
      'Żaden przeskok tej kopii nie ma znanej pozycji.';

  @override
  String get routeMapOwnNoPosition =>
      'Twoje radio nie ma pozycji: linie do niego i od niego nie są rysowane.';

  @override
  String get routeMapHint =>
      'Od nadawcy do Twojego radia. Linia przerywana: przeskoki pomiędzy nie mają znanej pozycji.';

  @override
  String get routeMapHintOwn =>
      'Z Twojego radia i z powrotem do niego. Linia przerywana: przeskoki pomiędzy nie mają znanej pozycji.';

  @override
  String get routeMapSender => 'Nadawca';

  @override
  String routeMapCandidates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kandydatów',
      few: '$count kandydatów',
      one: '1 kandydat',
    );
    return '$_temp0';
  }

  @override
  String get routeMapUnknownPosition => 'nieznana pozycja';

  @override
  String get routeMapUnknownNode => 'brak znanego węzła';

  @override
  String routeMapUnplaced(Object names) {
    return '$names: bez pozycji';
  }

  @override
  String routeMapCandidateOf(Object n, Object token) {
    return 'Kandydat na przeskok $n ($token)';
  }

  @override
  String routeMapUsePick(Object n) {
    return 'Użyj dla przeskoku $n';
  }

  @override
  String get routeMapUndoPick => 'Cofnij ten wybór';

  @override
  String get routeMapResetPicks => 'Resetuj wybory';

  @override
  String routeMapNotDrawn(Object count) {
    return 'Nierysowane: $count (prosto od nadawcy albo uszkodzone)';
  }

  @override
  String get routeMapCopyRoute => 'Kopiuj trasę';

  @override
  String get routeMapLoading => 'Wczytywanie kontaktów…';

  @override
  String get traceMapTitle => 'Ścieżka na mapie';

  @override
  String get traceMapHint =>
      'Z Twojego radia i z powrotem. SNR: jak każdy węzeł usłyszał pakiet.';

  @override
  String get discoverTitle => 'Wykryj węzły w pobliżu';

  @override
  String get discoverSubtitle => 'Węzły, które słyszą Twoje radio bezpośrednio';

  @override
  String get discoverHint =>
      'Twoje radio pyta w eterze; repeatery i czujniki w bezpośrednim zasięgu odpowiadają w ciągu 30 sekund. Companiony, pokoje i dalsze węzły nie odpowiadają.';

  @override
  String get discoverStart => 'Wykryj';

  @override
  String get discoverTypeAll => 'Wszystkie';

  @override
  String get discoverNone => 'Żaden węzeł nie odpowiedział.';

  @override
  String discoverFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odpowiedziało $count węzłów',
      few: 'Odpowiedziały $count węzły',
      one: 'Odpowiedział 1 węzeł',
    );
    return '$_temp0';
  }

  @override
  String discoverSnr(Object there, Object back) {
    return 'nas słyszy: $there · my słyszymy: $back';
  }

  @override
  String discoverRssi(Object rssi) {
    return 'RSSI $rssi dBm';
  }

  @override
  String get discoverNotContact => 'Nie ma w kontaktach';

  @override
  String get discoverKeyPrefix => 'Wysłał tylko początek klucza';

  @override
  String get discoverMapNone => 'Żaden z nich nie ma znanej pozycji.';

  @override
  String discoverOnMap(Object shown, Object total) {
    return '$shown z $total na mapie';
  }

  @override
  String get webUiSigningIn => 'Logowanie…';

  @override
  String webUiSignOnFailed(Object reason) {
    return 'Automatyczne logowanie nie powiodło się ($reason); widać logowanie interfejsu WWW.';
  }

  @override
  String get webToolsTitle => 'Narzędzia interfejsu WWW';

  @override
  String get webPathAnalyzer => 'Analizator tras';

  @override
  String get webPathAnalyzerHint =>
      'Trasy, repeatery i statystyki odebranych wiadomości';

  @override
  String get webArchive => 'Archiwum';

  @override
  String get webArchiveHint => 'Wiadomości z jednego dnia';

  @override
  String get webChannelArchiveHint =>
      'Wiadomości tego kanału z jednego dnia (interfejs WWW)';

  @override
  String get webContactCleanup => 'Porządki w kontaktach';

  @override
  String get webContactCleanupHint =>
      'Usuwanie starych lub nieużywanych kontaktów według filtrów';

  @override
  String get webAnalyzerTemplates => 'Linki analizatorów';

  @override
  String get webAnalyzerTemplatesHint =>
      'Zewnętrzne analizatory pakietów otwierane z wiadomości';

  @override
  String get webServerSection => 'Serwer';

  @override
  String get webObserver => 'Obserwator i MQTT';

  @override
  String get webObserverHint => 'Udostępnianie odebranych pakietów mapom sieci';

  @override
  String get webDiagnostics => 'Diagnostyka';

  @override
  String get webDiagnosticsHint => 'Zapis raportu diagnostycznego';

  @override
  String get webSystemLog => 'Dziennik systemu';

  @override
  String get webSystemLogHint => 'Dziennik samego serwera';

  @override
  String get webConsole => 'Konsola';

  @override
  String get webConsoleHint => 'Wiersz poleceń radia';

  @override
  String get webBackups => 'Kopie zapasowe';

  @override
  String get webBackupsHint =>
      'Kopie bazy danych: tworzenie, pobieranie, przywracanie';

  @override
  String get webUpdater => 'Aktualizacje';

  @override
  String get webUpdaterHint => 'Wersja serwera i sprawdzenie aktualizacji';

  @override
  String get webFullHint => 'Wszystko, z menu samego interfejsu WWW';

  @override
  String get webRoutesFrom => 'Trasy jego wiadomości (analizator tras)';

  @override
  String get searchChatsAndMessages => 'Szukaj czatów i wiadomości';

  @override
  String get searchSectionChats => 'Czaty';

  @override
  String get searchSectionMessages => 'Wiadomości we wszystkich czatach';

  @override
  String get searchInChatIntro =>
      'Wpisz słowa, aby znaleźć wiadomości w tym czacie. Każde słowo musi być w wiadomości; ostatnie może być początkiem słowa. Wielkość liter i polskie znaki nie mają znaczenia.';

  @override
  String get chatFilterUnread => 'Nieprzeczytane';

  @override
  String get chatFilterKind => 'Rodzaj';

  @override
  String get chatFilterDirect => 'Prywatne';

  @override
  String get chatFilterChannels => 'Kanały';

  @override
  String get chatFilterRooms => 'Pokoje';

  @override
  String get channelFavourite => 'Ulubiony';

  @override
  String get channelFavouriteHint =>
      'Oznaczony gwiazdką na liście czatów; filtr może pokazać tylko ulubione.';

  @override
  String get chatSortNewest => 'Najnowsze';

  @override
  String get saved => 'Zapisano.';

  @override
  String get copy => 'Kopiuj';

  @override
  String get fieldRequired => 'Pole wymagane.';

  @override
  String get fieldInvalid => 'Nieprawidłowa wartość.';

  @override
  String get fieldOutOfRange => 'Poza dozwolonym zakresem.';

  @override
  String get fieldNameTaken => 'Ta nazwa jest już zajęta.';

  @override
  String get analyzersTitle => 'Analizatory';

  @override
  String get analyzersSubtitle =>
      'Linki do analizatora pakietów pod wiadomościami z kanałów';

  @override
  String analyzersIntro(String placeholder) {
    return 'Usługi analizatora pakietów dostępne pod wiadomością z kanału. URL musi zawierać $placeholder: w jego miejsce trafia hash pakietu wiadomości.';
  }

  @override
  String get analyzersEmpty => 'Brak analizatorów.';

  @override
  String get analyzersTip =>
      'Oznacz gwiazdką jeden analizator, aby otwierał się bez pytania; bez gwiazdki aplikacja pyta za każdym razem. Wyłączone analizatory zostają na liście, ale nie są proponowane.';

  @override
  String get analyzersViewerHint =>
      'Analizatory może zmieniać tylko właściciel serwera.';

  @override
  String get analyzerAdd => 'Dodaj analizator';

  @override
  String get analyzerEdit => 'Edytuj analizator';

  @override
  String get analyzerSetDefault => 'Ustaw jako domyślny';

  @override
  String get analyzerClearDefault => 'Wyczyść domyślny';

  @override
  String get analyzerOff => 'Wyłączony';

  @override
  String get analyzerName => 'Nazwa';

  @override
  String get analyzerNameHint => 'np. Mój analizator';

  @override
  String get analyzerUrl => 'Szablon URL';

  @override
  String analyzerUrlHint(String placeholder) {
    return 'Musi zawierać $placeholder.';
  }

  @override
  String get analyzerUrlScheme =>
      'URL musi zaczynać się od http:// lub https://.';

  @override
  String analyzerUrlPlaceholder(String placeholder) {
    return 'URL musi zawierać $placeholder.';
  }

  @override
  String get analyzerEnabled => 'Włączony';

  @override
  String get analyzerEnabledHint => 'Proponowany pod wiadomościami z kanałów.';

  @override
  String analyzerDeleteTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String get analyzerDeleteBody =>
      'Analizator zniknie dla wszystkich urządzeń tego serwera.';

  @override
  String analyzerDeleted(String name) {
    return 'Usunięto „$name”.';
  }

  @override
  String get observerTitle => 'Observer (MQTT)';

  @override
  String get observerSubtitle =>
      'Publikowanie pakietów słyszanych przez radio do brokerów MQTT';

  @override
  String get observerIntro =>
      'Serwer publikuje każdy pakiet mesh usłyszany przez radio do brokerów MQTT (format meshcore-packet-capture, tematy meshcore/IATA/KLUCZ/packets), dla analizatorów pakietów w stylu letsmesh.';

  @override
  String get observerEnable => 'Observer';

  @override
  String get observerOff => 'Wyłączony';

  @override
  String get observerRunning => 'Działa';

  @override
  String get observerWaiting => 'Czeka';

  @override
  String observerCounters(int seen, int published) {
    return 'Przechwycone pakiety: $seen, opublikowane: $published';
  }

  @override
  String get observerIata => 'Kod lokalizacji (IATA)';

  @override
  String get observerIataHint => 'np. KRK';

  @override
  String get observerIataHelp =>
      'Trzy litery, używane w tematach MQTT. Puste: płaskie tematy meshcore/packets.';

  @override
  String get observerIataNone => 'Brak (płaskie tematy)';

  @override
  String get observerIataInvalid => 'Puste albo dokładnie 3 litery.';

  @override
  String get observerAdvert => 'Interwał flood advert';

  @override
  String get observerAdvertHelp =>
      'Godziny między zaplanowanymi flood advertami, od 0 do 8760. 0: wyłączone.';

  @override
  String get observerAdvertOff => 'Wyłączony';

  @override
  String observerAdvertEvery(int hours) {
    return 'Co $hours h';
  }

  @override
  String get observerAdvertInvalid => 'Liczba całkowita od 0 do 8760.';

  @override
  String get observerBrokers => 'Brokery MQTT';

  @override
  String get observerBrokersEmpty => 'Brak brokerów.';

  @override
  String get observerBrokerAdd => 'Dodaj brokera';

  @override
  String get observerBrokerEdit => 'Edytuj brokera';

  @override
  String get observerBrokerConnected => 'Połączony';

  @override
  String get observerBrokerError => 'Brak połączenia';

  @override
  String get observerBrokerOffline => 'Łączenie…';

  @override
  String get observerBrokerIdle => 'Observer wyłączony';

  @override
  String get observerBrokerOff => 'Wyłączony';

  @override
  String get observerTokenTag => 'token';

  @override
  String get observerBrokerType => 'Typ brokera';

  @override
  String get observerBrokerCustom => 'Własny (host, port, login)';

  @override
  String get observerPresetToken =>
      'Bez loginu i hasła: broker przyjmuje token, który radio podpisuje własnym kluczem. Host, port i TLS ustawia serwer.';

  @override
  String get observerPresetIataRequired =>
      'Ten broker wymaga kodu lokalizacji (IATA). Ustaw go na stronie observera, inaczej broker pozostanie nieaktywny.';

  @override
  String observerPresetApproval(String contact) {
    return 'Ten broker może wymagać zatwierdzenia węzła: wyślij poniższy klucz publiczny węzła na $contact.';
  }

  @override
  String get observerPresetKeyUnknown =>
      '(podłącz radio, aby zobaczyć jego klucz)';

  @override
  String get observerPresetUnknown => 'Serwer nie zna tego typu brokera.';

  @override
  String get observerBrokerName => 'Nazwa';

  @override
  String get observerBrokerNameHint => 'np. Mój serwer MQTT';

  @override
  String get observerHost => 'Host';

  @override
  String get observerPort => 'Port';

  @override
  String get observerPortInvalid => 'Od 1 do 65535.';

  @override
  String get observerPortsHint =>
      'Typowe porty: 1883 (bez szyfrowania), 8883 (TLS).';

  @override
  String get observerUsername => 'Nazwa użytkownika';

  @override
  String get observerPassword => 'Hasło';

  @override
  String get observerPasswordKeep =>
      'Hasło jest zapisane. Zostaw to pole puste, aby je zachować.';

  @override
  String get observerPasswordClear => 'Usuń zapisane hasło';

  @override
  String get observerUseTls => 'Użyj TLS';

  @override
  String get observerVerifyTls => 'Weryfikuj certyfikat TLS';

  @override
  String get observerBrokerEnabled => 'Włączony';

  @override
  String observerBrokerDeleteTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String get observerBrokerDeleteBody =>
      'Serwer przestanie publikować do tego brokera.';

  @override
  String observerBrokerDeleted(String name) {
    return 'Usunięto „$name”.';
  }

  @override
  String get chatsMarkAllRead => 'Oznacz wszystkie jako przeczytane';

  @override
  String get chatsMarkAllReadTitle => 'Oznaczyć wszystkie jako przeczytane?';

  @override
  String chatsMarkAllReadBody(int count) {
    return 'Zeruje licznik nieprzeczytanych w czatach, które lista teraz pokazuje (z uwzględnieniem filtra). Czatów z nieprzeczytanymi: $count.';
  }

  @override
  String get chatMarkRead => 'Oznacz jako przeczytane';

  @override
  String get chatsNothingUnread =>
      'Na liście nie ma nieprzeczytanych wiadomości.';

  @override
  String chatsMarkedRead(int count) {
    return 'Oznaczono jako przeczytane: $count';
  }

  @override
  String chatsMarkReadFailed(int failed, int total, String error) {
    return 'Nie udało się oznaczyć $failed z $total czatów: $error';
  }

  @override
  String get channelPublicNoDelete => 'Kanału Public nie można usunąć.';

  @override
  String pushUnblockTitle(String name) {
    return 'Odblokować $name?';
  }

  @override
  String get pushUnblockBody =>
      'Zablokowanego kontaktu nie można wgrać do radia. Wgranie go odblokuje; jego wiadomości wrócą przy następnej synchronizacji.';

  @override
  String get pushUnblockOk => 'Odblokuj i wgraj';

  @override
  String get pushedToRadioCleared =>
      'Wgrano do radia (już nie ignorowany ani zablokowany)';

  @override
  String get consoleTitle => 'Wiersz poleceń';

  @override
  String get consoleHint => 'Polecenia dla repeatera, z historią';

  @override
  String consoleIntro(String name) {
    return 'Polecenia trafiają do $name dokładnie tak, jak je wpiszesz, także niestandardowe. Potrzebne jest logowanie administratora. Dotknij polecenia, żeby je znów edytować.';
  }

  @override
  String get consoleInputHint => 'Polecenie';

  @override
  String get consoleWaiting => 'Czekam na odpowiedź…';

  @override
  String get consoleEmptyReply => '(pusta odpowiedź)';

  @override
  String get consoleNotWaited => 'Wysłano; nie czekano na odpowiedź';

  @override
  String consoleElapsed(String s) {
    return '$s s';
  }

  @override
  String get consoleHistory => 'Historia poleceń';

  @override
  String get consoleHistoryEmpty => 'Brak poleceń.';

  @override
  String get consoleClearHistory => 'Wyczyść historię poleceń';

  @override
  String get consoleClearHistoryBody =>
      'Polecenia zapisane na tym telefonie dla tego repeatera zostaną usunięte. Okno konsoli zostaje.';

  @override
  String get consoleClearOutput => 'Wyczyść okno konsoli';

  @override
  String consoleTooLong(int max) {
    return 'Polecenie może mieć najwyżej $max bajtów.';
  }

  @override
  String get consoleConfirmTitle => 'Potwierdź nazwą';

  @override
  String consoleConfirmBody(String name) {
    return 'Po tym poleceniu repeater może nie wrócić: wyłączyć się, stać się nieosiągalny albo dostać inny klucz. Żeby je wysłać, wpisz nazwę repeatera: $name';
  }

  @override
  String get consoleConfirmNoName =>
      'Ten repeater nie ma nazwy do potwierdzenia, więc tego polecenia nie da się wysłać.';

  @override
  String get consoleNameLabel => 'Nazwa repeatera';

  @override
  String get consoleFavorites => 'Ulubione polecenia';

  @override
  String get consoleFavoritesHint =>
      'Przyciski pod oknem konsoli każdego repeatera. Przytrzymaj polecenie i przeciągnij, żeby zmienić kolejność.';

  @override
  String get consoleFavoriteAdd => 'Dodaj';

  @override
  String get consoleFavoriteRemove => 'Usuń';

  @override
  String get consoleFavoritesReset => 'Przywróć domyślne';

  @override
  String get consoleFavoritesNone => 'Brak ulubionych poleceń.';

  @override
  String consoleFavoriteNotAdded(int max) {
    return 'Nie dodano: polecenie już jest na liście albo lista ma $max poleceń.';
  }

  @override
  String get neighboursTitle => 'Sąsiedzi';

  @override
  String get neighboursHint => 'Węzły, które słyszy bezpośrednio';

  @override
  String get neighboursLoadingHint =>
      'Długie listy przychodzą w częściach i może to chwilę potrwać.';

  @override
  String neighboursCount(int count) {
    return 'Sąsiedzi: $count';
  }

  @override
  String neighboursPartial(int count) {
    return 'odczytano $count, reszta odpowiedzi zginęła';
  }

  @override
  String get neighboursNone => 'Repeater nie zgłosił jeszcze żadnych sąsiadów.';

  @override
  String get neighboursNoneHint =>
      'Repeater poznaje sąsiadów z advertów zero-hop innych repeaterów.';

  @override
  String get neighbourHeard => 'Słyszany';

  @override
  String neighbourHeardAgo(String d) {
    return 'słyszany $d temu';
  }

  @override
  String get neighbourKeyPrefix => 'Początek klucza';

  @override
  String get neighbourPosition => 'Pozycja';

  @override
  String get neighbourOpenContact => 'Szczegóły kontaktu';

  @override
  String get neighbourRemove => 'Usuń z listy';

  @override
  String neighbourRemoveTitle(String name) {
    return 'Usunąć $name?';
  }

  @override
  String get neighbourRemoveBody =>
      'Lista jest na repeaterze: usunięty sąsiad wróci, gdy tylko repeater znów go usłyszy.';

  @override
  String neighbourRemoved(String name) {
    return '$name: usunięto z listy sąsiadów.';
  }

  @override
  String get neighboursRemoveAll => 'Usuń wszystkich sąsiadów';

  @override
  String neighboursRemoveAllTitle(String name) {
    return 'Usunąć wszystkich sąsiadów z $name?';
  }

  @override
  String get neighboursRemoveAllBody =>
      'Lista na repeaterze zostanie wyczyszczona. Sąsiedzi wrócą, gdy tylko repeater znów ich usłyszy.';

  @override
  String get neighboursRemovedAll => 'Lista sąsiadów wyczyszczona.';

  @override
  String get neighboursRemoving => 'Usuwanie…';

  @override
  String get neighboursDiscover => 'Wykryj sąsiadów';

  @override
  String get neighboursDiscovering => 'Wysyłanie żądania wykrywania…';

  @override
  String get neighboursDiscoverSent =>
      'Żądanie wykrywania wysłane. Pobliskie repeatery mogą odpowiadać nawet 60 sekund: odśwież listę, żeby zobaczyć nowych sąsiadów.';

  @override
  String neighboursOnMap(int placed, int total) {
    return 'Na mapie: $placed z $total (pozostali nie mają znanej pozycji)';
  }

  @override
  String get neighboursMapNoCenter =>
      'Repeater nie ma znanej pozycji: bez linii do niego.';

  @override
  String get repeaterOutcomeUnsupported => 'Repeater nie zna tego polecenia.';

  @override
  String repeaterOutcomeRefused(String message) {
    return 'Repeater odmówił: $message';
  }

  @override
  String repeaterOutcomeUnclear(String message) {
    return 'Repeater odpowiedział: $message. Odśwież, żeby sprawdzić, czy się udało.';
  }

  @override
  String neighbourAgo(String d) {
    return '$d temu';
  }

  @override
  String get neighboursExport => 'Eksportuj do CSV';

  @override
  String neighboursExportSubject(String name) {
    return 'Sąsiedzi repeatera $name';
  }

  @override
  String get rsTitle => 'Ustawienia';

  @override
  String get rsHint => 'Nazwa, radio, adverty, hasła';

  @override
  String get rsIntro =>
      'Nic nie jest odczytywane, dopóki o to nie poprosisz: każde pole to jedna podróż przez sieć mesh. Wartości z wcześniejszego odczytu mówią, kiedy je odczytano. Dotknij wartości, żeby ją zmienić, przytrzymaj, żeby zobaczyć opis. Zapisywane jest tylko to, co zmienisz.';

  @override
  String get rsGroupIdentity => 'Tożsamość';

  @override
  String get rsGroupPasswords => 'Hasła';

  @override
  String get rsGroupRadio => 'Radio';

  @override
  String get rsGroupAdverts => 'Adverty i flood';

  @override
  String get rsGroupRepeating => 'Przekazywanie';

  @override
  String get rsGroupAdvanced => 'Zaawansowane';

  @override
  String get rsName => 'Nazwa repeatera';

  @override
  String get rsNameHelp =>
      'Nazwa, którą repeater rozgłasza w sieci mesh i pod którą widnieje na listach kontaktów. Firmware odrzuca nietypowe znaki. Inni zobaczą nową nazwę, gdy repeater wyśle kolejny advert. Najwyżej 31 bajtów.';

  @override
  String get rsLat => 'Szerokość geogr.';

  @override
  String get rsLon => 'Długość geogr.';

  @override
  String get rsPositionHelp =>
      'Stopnie dziesiętne, rozgłaszane w advertach repeatera i używane do umieszczenia go na mapach. Wybierz na mapie wypełnia oba pola.';

  @override
  String get rsPickOnMap => 'Wybierz na mapie';

  @override
  String get rsUsePosition => 'Użyj tej pozycji';

  @override
  String get rsOwnerInfo => 'Dane właściciela';

  @override
  String get rsOwnerInfoHelp =>
      'Dowolny tekst z danymi operatora lub kontaktem, widoczny dla klientów. Można użyć wielu linii; może być pusty.';

  @override
  String get rsPassword => 'Hasło administratora';

  @override
  String get rsPasswordHelp =>
      'Tylko do zapisu: bieżące hasło nigdy nie jest pokazywane. Zmiana nie wylogowuje otwartych sesji. Najwyżej 15 bajtów, bez spacji na początku i końcu.';

  @override
  String get rsPasswordAgain => 'Powtórz hasło';

  @override
  String get rsGuestPassword => 'Hasło gościa';

  @override
  String get rsGuestPasswordHelp =>
      'Hasło do logowania gościa w trybie tylko do odczytu. Najwyżej 15 bajtów. Nie jest przechowywane w telefonie.';

  @override
  String get rsRadio => 'Parametry radia';

  @override
  String get rsRadioHelp =>
      'Częstotliwość w MHz, pasmo w kHz, współczynnik rozpraszania (SF) i kodowania (CR). Muszą dokładnie odpowiadać reszcie sieci, inaczej repeater stanie się dla niej niewidoczny, także dla Ciebie. Limity firmware: 150–2500 MHz, 7–500 kHz, SF 5–12, CR 5–8. Działa po restarcie.';

  @override
  String get rsRadioNote =>
      'Częstotliwość, pasmo, SF i CR działają po restarcie. Moc TX działa od razu.';

  @override
  String get rsFreq => 'Częstotliwość (MHz)';

  @override
  String get rsBw => 'Pasmo (kHz)';

  @override
  String get rsSf => 'Współczynnik rozpraszania (SF)';

  @override
  String get rsCr => 'Współczynnik kodowania (CR)';

  @override
  String get rsTx => 'Moc TX (dBm)';

  @override
  String get rsTxHelp =>
      'Moc nadawania w dBm, 0–30. Użyteczny zakres zależy od płytki i od limitów mocy w miejscu, gdzie stoi repeater. Działa od razu.';

  @override
  String get rsRxgain => 'Wzmocnienie RX (boosted gain)';

  @override
  String get rsRxgainHelp =>
      'Podbite wzmocnienie LNA przy odbiorze: nieco większa czułość kosztem trochę wyższego poboru prądu. Nie ma go każdy układ radiowy: węzły bez tej funkcji zgłaszają pole jako nieobsługiwane.';

  @override
  String get rsAdvertInterval => 'Lokalny interwał advert (minuty)';

  @override
  String get rsAdvertIntervalHelp =>
      'Firmware przyjmuje 60–240 minut albo 0, żeby wyłączyć.';

  @override
  String get rsFloodAdvertInterval => 'Interwał flood advert (godziny)';

  @override
  String get rsFloodAdvertIntervalHelp =>
      'Jak często repeater rozsyła floodem swój advert po całej sieci, w godzinach. Firmware przyjmuje 3–168 albo 0, żeby wyłączyć. Każdy taki advert dociera do całej sieci, więc krótki interwał kosztuje czas antenowy wszystkich.';

  @override
  String get rsFloodMax => 'Maks. liczba hopów flood';

  @override
  String get rsFloodMaxHelp =>
      'Limit hopów dla każdego pakietu flood przekazywanego przez repeater: pakiet, który przeszedł już tyle hopów, jest odrzucany. Domyślnie 64. Dwa węższe limity działają dodatkowo.';

  @override
  String get rsFloodMaxUnscoped => 'Maks. liczba hopów flood (bez zakresu)';

  @override
  String get rsFloodMaxUnscopedHelp =>
      'Limit hopów dla pakietów flood bez zakresu regionu. Domyślnie 64.';

  @override
  String get rsFloodMaxAdvert => 'Maks. liczba hopów flood (adverty)';

  @override
  String get rsFloodMaxAdvertHelp =>
      'Limit hopów tylko dla advertów rozsyłanych floodem. Domyślnie 8.';

  @override
  String get rsRepeat => 'Przekazuj pakiety';

  @override
  String get rsRepeatHelp =>
      'Główny przełącznik przekazywania. Wyłączony: węzeł przestaje przekazywać cudze pakiety; nadal wysyła własne adverty i odpowiada na komendy administracyjne.';

  @override
  String get rsAllowReadOnly => 'Dostęp gościa (tylko odczyt)';

  @override
  String get rsAllowReadOnlyHelp =>
      'Pozwala zalogować się hasłem gościa, żeby zobaczyć status i ustawienia, bez możliwości zmian.';

  @override
  String get rsMultiAcks => 'Wysyłaj wiele ACK';

  @override
  String get rsMultiAcksHelp =>
      'Wyłączone wysyła jedno potwierdzenie za dostarczony pakiet, włączone wysyła je dwukrotnie: częściej dochodzi, kosztem czasu antenowego.';

  @override
  String get rsLoopDetect => 'Wykrywanie pętli';

  @override
  String get rsLoopDetectHelp =>
      'Odrzuca pakiety flood, które wracają do tego węzła w kółko, czyli pętlę routingu widzianą stąd. Ostrzejsze poziomy wyłapują pętlę szybciej, ale też szybciej odrzucą prawidłowy pakiet, który przebył długą drogę.';

  @override
  String get rsDutycycle => 'Duty cycle (%)';

  @override
  String get rsDutycycleHelp =>
      'Największy udział czasu, jaki repeater może poświęcić na nadawanie, 1–100 %. 100 to brak ograniczenia.';

  @override
  String get rsPathHashMode => 'Tryb hasha ścieżki (0–2)';

  @override
  String get rsPathHashModeHelp =>
      'Bajty na hop w ścieżkach budowanych przez ten repeater: 0 = 1 bajt (najwięcej kolizji prefiksów), 1 = 2 bajty, 2 = 3 bajty (najmniej).';

  @override
  String get rsRxdelay => 'Baza opóźnienia RX (0–20)';

  @override
  String get rsRxdelayHelp =>
      'Rozsuwa w czasie przekazywanie pakietów flood według jakości odbioru: węzeł, który dobrze odebrał pakiet, przekazuje go wcześniej. 0 wyłącza (domyślnie w firmware).';

  @override
  String get rsTxdelay => 'Współczynnik opóźnienia TX (0–2)';

  @override
  String get rsTxdelayHelp =>
      'Losowe opóźnienie przed przekazaniem pakietu flood, jako wielokrotność jego czasu antenowego, żeby sąsiednie repeatery nie kolidowały. 0 przekazuje od razu.';

  @override
  String get rsDirectTxdelay => 'Współczynnik opóźnienia TX direct (0–2)';

  @override
  String get rsDirectTxdelayHelp =>
      'To samo opóźnienie dla pakietów przekazywanych znaną ścieżką direct. Zwykle niższe niż przy floodzie.';

  @override
  String get rsIntThresh => 'Próg zakłóceń (dB)';

  @override
  String get rsIntThreshHelp =>
      'dB ponad poziomem szumów: dopóki repeater słyszy coś silniejszego, uznaje kanał za zajęty i czeka. 0 wyłącza tę kontrolę.';

  @override
  String get rsAgcReset => 'Interwał resetu AGC';

  @override
  String get rsAgcResetHelp =>
      'Wielokrotność 4; 0 wyłącza okresowe resety AGC.';

  @override
  String get rsCad => 'Wykrywanie aktywności kanału (CAD)';

  @override
  String get rsCadHelp =>
      'Radio sprawdza przed nadawaniem, czy kanał jest zajęty, i czeka, jeśli tak. Firmware 1.17 lub nowszy.';

  @override
  String rsCliName(String key) {
    return 'W wierszu poleceń: $key';
  }

  @override
  String get rsOn => 'Włączone';

  @override
  String get rsOff => 'Wyłączone';

  @override
  String get rsNotRead => 'Jeszcze nie odczytane';

  @override
  String get rsWriteOnly => 'Tylko do zapisu, nigdy nie pokazywane';

  @override
  String get rsUnsupported => 'Nieobsługiwane przez ten repeater';

  @override
  String rsReadEarlier(String when) {
    return 'Z wcześniejszego odczytu ($when), może być nieaktualne';
  }

  @override
  String rsChangedTo(String value) {
    return 'Nowe: $value';
  }

  @override
  String get rsReadNoReply => 'Nie odczytano: brak odpowiedzi';

  @override
  String get rsReadNotTried =>
      'Nie odczytano: wcześniejsze pole nie dostało odpowiedzi';

  @override
  String get rsReadCancelled => 'Nie odczytano: anulowano';

  @override
  String rsReadFailed(String code) {
    return 'Nie odczytano ($code)';
  }

  @override
  String rsReadFailedSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pól nie zostało odczytanych.',
      few: '$count pola nie zostały odczytane.',
      one: '1 pole nie zostało odczytane.',
    );
    return '$_temp0';
  }

  @override
  String get rsReadAgain => 'Odczytaj je';

  @override
  String get rsReadGroup => 'Odczytaj';

  @override
  String get rsReadAll => 'Odczytaj wszystko';

  @override
  String get rsReadField => 'Odczytaj to pole';

  @override
  String rsReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pól',
      few: '$count pola',
      one: '1 pole',
    );
    return 'Odczyt: $_temp0…';
  }

  @override
  String rsReadingStep(int done, int total, String field) {
    return 'Odczytano $done z $total: $field';
  }

  @override
  String get rsReadingHint => 'Jedna podróż przez sieć na pole, do 30 s każda.';

  @override
  String rsWriting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pól',
      few: '$count pola',
      one: '1 pole',
    );
    return 'Zapis: $_temp0…';
  }

  @override
  String rsWritingStep(int done, int total, String field) {
    return 'Zapisano $done z $total: $field';
  }

  @override
  String get rsActing => 'Wysyłanie polecenia…';

  @override
  String get rsWritten => 'Zapisano';

  @override
  String get rsWrittenReboot => 'Zapisano: działa po restarcie';

  @override
  String get rsWriteUnsupported =>
      'Nieobsługiwane przez ten repeater (mogło zostać zapisane mimo to)';

  @override
  String get rsWriteNoReply =>
      'Brak odpowiedzi: mogło zostać zapisane. Odczytaj ponownie, żeby sprawdzić.';

  @override
  String get rsWriteNoReplyPassword =>
      'Brak odpowiedzi: hasło administratora mogło się zmienić. Przy następnym logowaniu spróbuj najpierw nowego.';

  @override
  String rsWriteRefused(String message) {
    return 'Odrzucono: $message';
  }

  @override
  String get rsWriteNotTried =>
      'Nie zapisano: wcześniejsze pole nie dostało odpowiedzi albo anulowano';

  @override
  String rsWriteFailed(String code) {
    return 'Nie zapisano ($code)';
  }

  @override
  String get rsWriteAllFailed => 'Nic nie zostało zapisane.';

  @override
  String rsWroteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisano $count ustawień',
      few: 'Zapisano $count ustawienia',
      one: 'Zapisano 1 ustawienie',
    );
    return '$_temp0';
  }

  @override
  String rsUnsupportedCount(int count) {
    return 'nieobsługiwane: $count';
  }

  @override
  String rsFailedCount(int count) {
    return 'niezapisane: $count';
  }

  @override
  String rsApply(int count) {
    return 'Zapisz ($count)';
  }

  @override
  String rsApplyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisać $count ustawień?',
      few: 'Zapisać $count ustawienia?',
      one: 'Zapisać 1 ustawienie?',
    );
    return '$_temp0';
  }

  @override
  String get rsApplyRadioWarning =>
      'Błędne parametry radia sprawią, że repeater stanie się nieosiągalny w sieci mesh, także dla Ciebie: naprawić to może tylko ktoś na miejscu. Działają po restarcie.';

  @override
  String get rsApplyPasswordWarning =>
      'Od teraz logujesz się do tego repeatera nowym hasłem administratora. Hasło zapisane na serwerze zostanie zmienione razem z nim.';

  @override
  String get rsApplyNameNote =>
      'Inni zobaczą nową nazwę po następnym advercie repeatera; do tego czasu listy serwera pokazują starą.';

  @override
  String get rsApplyRepeatOffWarning =>
      'Z wyłączonym przekazywaniem węzeł przestaje przekazywać pakiety: przestaje być repeaterem.';

  @override
  String get rsApplyPositionNote =>
      'Pozycja jest rozgłaszana w każdym advercie repeatera.';

  @override
  String rsTypeName(String name) {
    return 'Wpisz nazwę repeatera ($name), żeby potwierdzić:';
  }

  @override
  String get rsUnderstood => 'Rozumiem';

  @override
  String get rsWrite => 'Zapisz';

  @override
  String get rsSetValue => 'Ustaw';

  @override
  String get rsUndo => 'Cofnij zmianę';

  @override
  String get rsShow => 'Pokaż';

  @override
  String get rsHide => 'Ukryj';

  @override
  String get rsLeaveTitle => 'Odrzucić zmiany?';

  @override
  String get rsLeaveBody =>
      'Zmiany wprowadzone tutaj nie zostały zapisane w repeaterze.';

  @override
  String get rsAdminOnly =>
      'Ustawienia wymagają zalogowania do repeatera jako administrator.';

  @override
  String get rsRebootNeeded => 'Część zmian działa dopiero po restarcie.';

  @override
  String get rsSavedPasswordUpdated =>
      'Hasło zapisane na serwerze zostało zmienione na nowe.';

  @override
  String get rsSavedPasswordNotStored =>
      'Nie udało się zmienić hasła zapisanego na serwerze: następne automatyczne logowanie się nie uda. Zaloguj się nowym hasłem i zapisz je.';

  @override
  String get rsRoomPasswordUpdated =>
      'Zapisane hasło pokoju zostało zmienione na nowe.';

  @override
  String get rsAutoLoginOff =>
      'Nie udało się zapisać hasła pokoju: jego automatyczne logowanie zostało wyłączone.';

  @override
  String get rsAutoLoginLeftOn =>
      'Nie udało się zapisać hasła pokoju, a jego automatyczne logowanie jest nadal włączone: nie uda się.';

  @override
  String get rsErrEmpty => 'Nie może być puste';

  @override
  String get rsErrControl => 'Bez znaków sterujących';

  @override
  String rsErrLong(int max) {
    return 'Najwyżej $max bajtów';
  }

  @override
  String get rsErrBlank => 'Bez spacji na początku i końcu';

  @override
  String get rsErrNumber => 'To nie jest liczba';

  @override
  String get rsErrInteger => 'Liczba całkowita';

  @override
  String rsErrRange(String min, String max) {
    return 'Od $min do $max';
  }

  @override
  String rsErrMin(String min) {
    return 'Co najmniej $min';
  }

  @override
  String rsErrStep(int step) {
    return 'Wielokrotność $step';
  }

  @override
  String get rsErrRadio =>
      'Częstotliwość 150–2500 MHz, pasmo 7–500 kHz, SF 5–12, CR 5–8';

  @override
  String get rsErrCommand => 'Za długie na jedno polecenie (160 bajtów)';

  @override
  String get rsErrMismatch => 'Hasła się różnią';

  @override
  String get rsActZerohop => 'Wyślij advert zero-hop';

  @override
  String get rsActFlood => 'Wyślij flood advert';

  @override
  String get rsActFloodBody =>
      'Advert zostanie rozesłany floodem po całej sieci, co ją obciąża. Zwykle wystarczy advert zero-hop.';

  @override
  String get rsActSend => 'Wyślij';

  @override
  String get rsActClockSync => 'Ustaw zegar według serwera';

  @override
  String get rsActReboot => 'Restartuj repeater';

  @override
  String get rsActRebootButton => 'Restartuj';

  @override
  String rsRebootTitle(String name) {
    return 'Zrestartować $name?';
  }

  @override
  String get rsRebootBody =>
      'Repeater zniknie z sieci mesh na kilka sekund. Firmware nie odpowiada na to polecenie.';

  @override
  String get rsRebootSent =>
      'Restart wysłany: repeater powinien się restartować (nie odpowiada na to polecenie).';

  @override
  String get rsActPoweroff => 'Wyłącz repeater';

  @override
  String get rsActPoweroffButton => 'Wyłącz';

  @override
  String get rsPoweroffBody =>
      'Nie da się go włączyć zdalnie przez sieć mesh: pozostanie wyłączony, dopóki ktoś nie włączy go na miejscu. Firmware 1.17 lub nowszy.';

  @override
  String get rsPoweroffNoName =>
      'Ten repeater nie ma nazwy, więc nie można potwierdzić wyłączenia.';

  @override
  String get rsPoweroffSent =>
      'Wyłączenie wysłane: repeater powinien się wyłączać.';

  @override
  String get rsActDone => 'Gotowe.';

  @override
  String rsWarnUnusual(String rule) {
    return 'Nietypowo: $rule. Repeater może to odrzucić.';
  }

  @override
  String get moreInfo => 'Więcej informacji';

  @override
  String get rgTitle => 'Regiony';

  @override
  String get rgHint => 'Które regiony powtarza';

  @override
  String get rgListTitle => 'Regiony na repeaterze';

  @override
  String get rgInfo =>
      'Które pakiety z zakresem regionu ten repeater przekazuje dalej. Region z dozwolonym floodem jest powtarzany, a z zablokowanym odrzucany. Wiersz * dotyczy pakietów bez zakresu regionu. Zmiany działają od razu, ale do zapisania są tylko w pamięci repeatera. Dotknij regionu, żeby zobaczyć akcje.';

  @override
  String get rgWildcard => 'Pakiety bez regionu';

  @override
  String get rpAdvert => 'Advert';

  @override
  String get rpAdvertHint =>
      'Zero-hop: do węzłów, które słyszą go bezpośrednio';

  @override
  String get rpAdvertSent => 'Advert wysłany.';

  @override
  String get rpFloodAdvert => 'Flood advert';

  @override
  String get rpFloodAdvertHint => 'Po całej sieci';

  @override
  String get rpFloodAdvertSent => 'Flood advert wysłany.';

  @override
  String get rgAnonHint => 'Tylko podgląd: regiony, które przekazuje floodem';

  @override
  String get rgAnonRead => 'Odczytaj regiony';

  @override
  String get rgAnonInfo =>
      'Bez logowania administratora repeater podaje tylko płaską listę: nazwy regionów, dla których przekazuje pakiety flood. Bez drzewa, bez regionów zablokowanych, bez regionu domowego i domyślnego zakresu. „Pakiety bez regionu” znaczy, że przekazuje też pakiety bez zakresu regionu. Zapytanie idzie bez logowania: repeater odpowiada na nie tylko po trasie bezpośredniej (nie, gdy trasa do niego to flood) i tylko na 4 takie zapytania na 3 minuty od wszystkich razem.';

  @override
  String get rgAnonNone => 'Repeater nie przekazuje floodem żadnego regionu.';

  @override
  String get rgFloodAllowed => 'Flood dozwolony';

  @override
  String get rgFloodDenied => 'Flood zablokowany';

  @override
  String get rgHome => 'macierzysty';

  @override
  String get rgNone => 'Brak regionów: jest tylko wiersz *.';

  @override
  String get rgTruncated => 'Lista może być niepełna.';

  @override
  String get rgTruncatedInfo =>
      'Repeater ma więcej regionów, niż mieści jedna odpowiedź (160 bajtów): brakuje końca, a ostatnia nazwa może być ucięta. Resztę zobaczysz w wierszu poleceń: region list allowed.';

  @override
  String get rgLastCut =>
      'Nazwa może być ucięta (lista jest niepełna): zmień ten region w wierszu poleceń.';

  @override
  String get rgUnsaved => 'Niezapisane: przepadną po restarcie repeatera.';

  @override
  String get rgSave => 'Zapisz';

  @override
  String get rgSaving => 'Zapisywanie…';

  @override
  String get rgSaved => 'Regiony zapisane na repeaterze.';

  @override
  String get rgWorking => 'Wysyłanie…';

  @override
  String get rgDone => 'Gotowe.';

  @override
  String get rgReadAgain => 'Odczytaj listę ponownie, żeby sprawdzić.';

  @override
  String get rgAdd => 'Dodaj region';

  @override
  String get rgAddOk => 'Dodaj';

  @override
  String get rgName => 'Nazwa';

  @override
  String get rgNameInfo =>
      'Litery, cyfry oraz - \$ #, bez spacji; do 30 bajtów.';

  @override
  String get rgNameEmpty => 'Podaj nazwę.';

  @override
  String get rgNameLong => 'Za długa: do 30 bajtów.';

  @override
  String get rgNameChar => 'Tylko litery, cyfry oraz - \$ #.';

  @override
  String get rgNameTaken => 'Repeater ma już ten region.';

  @override
  String get rgParent => 'Wewnątrz';

  @override
  String get rgTopLevel => 'Najwyższy poziom';

  @override
  String rgAdded(String name) {
    return 'Dodano region $name.';
  }

  @override
  String rgAddedUnder(String name, String parent) {
    return 'Dodano region $name wewnątrz $parent.';
  }

  @override
  String get rgAllowFlood => 'Zezwól na flood';

  @override
  String get rgDenyFlood => 'Zablokuj flood';

  @override
  String get rgSetHome => 'Ustaw jako region macierzysty';

  @override
  String rgHomeSet(String name) {
    return '$name jest teraz regionem macierzystym.';
  }

  @override
  String get rgMove => 'Przenieś do innego regionu';

  @override
  String rgMoveTitle(String name) {
    return 'Przenieś $name do';
  }

  @override
  String get rgMoveInfo =>
      'Wybierz region, w którym ma się znaleźć, albo najwyższy poziom. Zagnieżdżone w nim regiony przenoszą się razem z nim.';

  @override
  String get rgMoveOk => 'Przenieś';

  @override
  String rgMoved(String name, String parent) {
    return 'Przeniesiono $name do $parent.';
  }

  @override
  String rgMovedTop(String name) {
    return 'Przeniesiono $name na najwyższy poziom.';
  }

  @override
  String rgMovedFloodLost(String name) {
    return 'Przeniesiono $name, ale nie udało się z powrotem zablokować floodu: teraz go przepuszcza. Zablokuj go ponownie.';
  }

  @override
  String get rgRemove => 'Usuń region';

  @override
  String rgRemoveTitle(String name) {
    return 'Usunąć region $name?';
  }

  @override
  String get rgRemoveBody =>
      'Regionu, w którym są zagnieżdżone inne, nie da się usunąć.';

  @override
  String rgRemoved(String name) {
    return 'Usunięto region $name.';
  }

  @override
  String get rgDefaultTitle => 'Domyślny zakres';

  @override
  String get rgDefaultInfo =>
      'Region, którym ten repeater oznacza wysyłane przez siebie pakiety flood: przekażą je tylko repeatery, które ten region przepuszczają. Zapisywany na repeaterze od razu, bez Zapisz. Jeśli flood był dla niego zablokowany, repeater go odblokuje.';

  @override
  String get rgDefaultNone => 'Brak (bez zakresu)';

  @override
  String get rgDefaultUnknown => 'Nie udało się odczytać: odśwież';

  @override
  String rgDefaultSet(String name) {
    return 'Domyślny zakres: $name.';
  }

  @override
  String get rgDefaultCleared =>
      'Bez domyślnego zakresu: własne pakiety flood wychodzą bez zakresu.';

  @override
  String get rgApply => 'Zastosuj';

  @override
  String get rgLeaveTitle => 'Wyjść bez zapisywania?';

  @override
  String get rgLeaveBody =>
      'Zmiany regionów już działają, ale repeater zapomni je po restarcie. Możesz je zapisać później na tym ekranie.';

  @override
  String get rgLeave => 'Wyjdź';

  @override
  String get roleAdminShort => 'Admin';

  @override
  String get roleGuestShort => 'Gość';

  @override
  String get repeaterAnalyzer => 'Analizator tras';

  @override
  String get repeaterAnalyzerHint =>
      'Ostatnie wiadomości, które przekazał ten repeater';

  @override
  String get repeaterSessionUnknownShort => 'Sesja nieznana';

  @override
  String routeBubbleAdvert(String ago) {
    return 'advert $ago';
  }

  @override
  String get rgAddTruncated =>
      'Lista jest niepełna: repeater może już mieć tę nazwę, a ponowne dodanie przeniosłoby ten region.';

  @override
  String get languageTitle => 'Język';

  @override
  String get languageSystem => 'Systemowy';

  @override
  String get roleReadOnlyShort => 'Tylko odczyt';

  @override
  String get roleReadWriteShort => 'Odczyt i zapis';

  @override
  String get repeaterRoleGuest => 'gość';

  @override
  String get repeaterRoleGuestHelp =>
      'Logowanie gościa daje status, sąsiadów, właściciela i wersję oraz podstawową telemetrię (bateria, a na niektórych płytkach temperatura). Konsola, ustawienia i regiony wymagają logowania jako administrator.';

  @override
  String get repeaterRoleReadHelp =>
      'To logowanie daje status, telemetrię, sąsiadów oraz właściciela i wersję. Konsola, ustawienia i regiony wymagają logowania jako administrator.';

  @override
  String get repeaterNotLoggedInHelp =>
      'Zaloguj się, żeby odczytać status, telemetrię i sąsiadów. Puste hasło daje rolę, którą repeater pamięta dla tego radia, a jeśli żadnej, logowanie gościa, gdy hasło gościa jest domyślne (puste).';

  @override
  String get repeaterAdminToolHint =>
      'Repeater odpowiada na to tylko administratorowi; przy innym logowaniu milczy. Zaloguj się hasłem administratora.';

  @override
  String get repeaterNoReplyRelogin =>
      'Znowu brak odpowiedzi. Repeater mógł zapomnieć logowanie: kończy je restart, a logowanie gościa znika jako pierwsze, gdy repeater ma ich wiele. Zaloguj się ponownie.';

  @override
  String get neighboursNoReplyRelogin =>
      'Znowu brak odpowiedzi. Repeater mógł zapomnieć logowanie (restart albo wiele logowań): zaloguj się ponownie na stronie repeatera.';

  @override
  String get rpOwnerRequest => 'Właściciel i wersja';

  @override
  String get rpOwnerName => 'Nazwa';

  @override
  String get rpOwnerText => 'Właściciel';

  @override
  String get rpOwnerFirmware => 'Firmware';

  @override
  String get rpOwnerNone => '(brak)';

  @override
  String get rpOwnerVersionNeedsServer => 'wymaga aktualizacji serwera';

  @override
  String get rpOwnerAnonNoReply =>
      'Zapytanie bez logowania: repeater odpowiada tylko po trasie bezpośredniej i tylko na kilka takich zapytań (4 na 3 minuty od wszystkich razem). Spróbuj później.';

  @override
  String get rpOwnerVersionTooOld => 'firmware starsze niż 1.12 jej nie podaje';

  @override
  String get rpOwnerVersionLogin => 'zaloguj się, żeby ją zobaczyć';

  @override
  String repeaterClockAheadBy(String d) {
    return 'repeater śpieszy się o $d';
  }

  @override
  String repeaterClockBehindBy(String d) {
    return 'repeater spóźnia się o $d';
  }

  @override
  String get contactInfo => 'Kontakt';

  @override
  String get contactMenu => 'Działania kontaktu';

  @override
  String get setDirect => 'Ustaw direct';

  @override
  String get setDirectTitle => 'Ustawić ścieżkę direct?';

  @override
  String get setDirectBody =>
      'Wiadomości pójdą wprost do węzła, bez repeatera po drodze. Zmienia to tylko ścieżkę w radiu; zapisane ścieżki zostają.';

  @override
  String get directSet => 'Ustawiono ścieżkę direct';

  @override
  String get routeMapHintDm =>
      'Z Twojego radia do kontaktu, tak jak poszła wiadomość. Linia przerywana: przeskoki pomiędzy nie mają znanej pozycji.';

  @override
  String get routeMapPeerNoPosition =>
      'Kontakt nie ma znanej pozycji: trasa kończy się na ostatnim przeskoku z pozycją.';

  @override
  String get routeMapOpen => 'Pokaż trasę na mapie';

  @override
  String get messageSettingsTitle => 'Wysyłanie wiadomości';

  @override
  String get messageSettingsSubtitle =>
      'Ponawianie wiadomości prywatnych, kanały';

  @override
  String get messageSettingsSaved => 'Zapisano na serwerze';

  @override
  String get dmRetryTitle => 'Wiadomości prywatne: ponawianie';

  @override
  String get dmRetryIntro =>
      'Gdy nie przychodzi potwierdzenie, serwer wysyła wiadomość prywatną ponownie. Ponowienia liczone są po pierwszym wysłaniu: 3 ponowienia = 4 próby.';

  @override
  String get dmRetryDirectHeader => 'Gdy ścieżka jest znana (direct)';

  @override
  String get dmRetryFloodHeader => 'Gdy brak ścieżki (flood)';

  @override
  String get dmRetryOtherHeader => 'Inne';

  @override
  String get dmRetryDirectRetries => 'Próby direct';

  @override
  String get dmRetryDirectRetriesHint =>
      'Próby znaną ścieżką przed przełączeniem na flood';

  @override
  String get dmRetryFloodAfterDirect => 'Próby flood';

  @override
  String get dmRetryFloodAfterDirectHint =>
      'Próby flood po wyczerpaniu prób direct (gdy kontakt nie ma zapisanych ścieżek)';

  @override
  String get dmRetryInterval => 'Interwał (s)';

  @override
  String get dmRetryDirectIntervalHint =>
      'Ile sekund czekać między próbami direct';

  @override
  String get dmRetryFloodRetries => 'Maks. prób';

  @override
  String get dmRetryFloodRetriesHint =>
      'Próby flood (używane także po wypróbowaniu po kolei zapisanych ścieżek)';

  @override
  String get dmRetryFloodIntervalHint =>
      'Ile sekund czekać między próbami flood';

  @override
  String get dmRetryGrace => 'Okres karencji (s)';

  @override
  String get dmRetryGraceHint =>
      'Czekaj na spóźnione potwierdzenie po ostatniej próbie';

  @override
  String valueRange(int min, int max) {
    return 'Od $min do $max';
  }

  @override
  String get echoNotHeard => 'Żaden repeater nie powtórzył tej wiadomości';

  @override
  String get echoNotHeardResent =>
      'Żaden repeater nie powtórzył tej wiadomości, także po automatycznym ponownym wysłaniu';

  @override
  String get detailsRssi => 'RSSI';

  @override
  String get channelResendTitle => 'Kanały: automatyczne ponowne wysłanie';

  @override
  String get channelResendOn =>
      'Wyślij ponownie, gdy żaden repeater nie powtórzy';

  @override
  String get channelResendHint =>
      'Po wysłaniu na kanał serwer nasłuchuje, czy jakiś repeater powtórzy wiadomość. Gdy żadnego nie usłyszy, wysyła ten sam pakiet jeszcze raz (jak „Powtórz w eterze”), nasłuchuje ponownie i oznacza wiadomość jako nieusłyszaną, jeśli dalej nic. Tylko raz, nigdy w pętli.';

  @override
  String get channelResendDelay => 'Opóźnienie (s)';

  @override
  String get channelResendDelayHint =>
      'Ile sekund czekać po pierwszym sprawdzeniu przed ponownym wysłaniem';

  @override
  String get cleanupWhere => 'Gdzie';

  @override
  String get cleanupWhereInfo =>
      'Radio: kontakty z radia znikają z niego, ale serwer nadal je zna. Pamięć: kontakty znane tylko serwerowi zostają zapomniane. Oba: znikają z radia i zostają zapomniane.';

  @override
  String get cleanupScopeRadio => 'Radio';

  @override
  String get cleanupScopeCache => 'Pamięć';

  @override
  String get cleanupScopeBoth => 'Oba';

  @override
  String get cleanupFilters => 'Filtry';

  @override
  String get cleanupFiltersInfo =>
      'Kontakt musi pasować do wszystkich ustawionych filtrów. Zawsze zostają: kontakty chronione, ulubione, z wiadomościami i z własnymi zapisanymi ścieżkami, Moje repeatery, repeatery z zapisanych ścieżek i używane pokoje.';

  @override
  String get cleanupNotHeard => 'Niesłyszane od (dni)';

  @override
  String get cleanupNotHeardInfo =>
      'Według tego, kiedy serwer słyszał go ostatnio. Kontakt bez tej daty nigdy nie pasuje.';

  @override
  String get cleanupFarther => 'Dalej niż (km)';

  @override
  String get cleanupFartherInfo =>
      'Od pozycji Twojego radia. Kontakt bez pozycji nigdy nie pasuje.';

  @override
  String get cleanupNoPosition => 'Bez pozycji';

  @override
  String get cleanupOneDay => 'Słyszane tylko jednego dnia';

  @override
  String get cleanupOneDayInfo =>
      'Pierwszy i ostatni raz słyszane tego samego dnia, który już minął.';

  @override
  String get cleanupSameName => 'Ta sama nazwa co nowszy';

  @override
  String get cleanupSameNameInfo =>
      'Inny kontakt o dokładnie tej samej nazwie był słyszany później (np. węzeł z nowym kluczem). Zostaje tylko ostatnio słyszany.';

  @override
  String get cleanupNameContains => 'Nazwa zawiera';

  @override
  String get cleanupNameExcludes => 'Nazwa nie zawiera';

  @override
  String get cleanupNightly => 'Automatyczne porządki w nocy';

  @override
  String get cleanupShow => 'Pokaż kontakty';

  @override
  String get cleanupPickFilter => 'Ustaw jakiś filtr';

  @override
  String get cleanupNoOwnPosition =>
      'Twoje radio nie ma ustawionej pozycji, więc nie da się policzyć odległości';

  @override
  String cleanupKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zostaje $n pasujących kontaktów',
      few: 'Zostają $n pasujące kontakty',
      one: 'Zostaje 1 pasujący kontakt',
    );
    return '$_temp0';
  }

  @override
  String get cleanupKeptProtected => 'chronione';

  @override
  String get cleanupKeptMessages => 'z wiadomościami';

  @override
  String get cleanupKeptMyRepeater => 'Moje repeatery';

  @override
  String get cleanupKeptSavedPath => 'w zapisanej ścieżce';

  @override
  String get cleanupKeptRoom => 'używany pokój';

  @override
  String get cleanupKeptBlocked => 'zablokowane';

  @override
  String get cleanupKeptFavourite => 'ulubione';

  @override
  String get cleanupKeptOwnPaths => 'z zapisanymi ścieżkami';

  @override
  String get cleanupKeptOther => 'inny powód';

  @override
  String get cleanupNone => 'Nie ma pasujących kontaktów.';

  @override
  String cleanupSelected(int n, int total) {
    return 'Zaznaczone: $n z $total';
  }

  @override
  String get cleanupSelectAll => 'Wszystkie';

  @override
  String get cleanupSelectNone => 'Żaden';

  @override
  String cleanupDelete(int n) {
    return 'Usuń zaznaczone ($n)';
  }

  @override
  String cleanupTooMany(int n) {
    return 'Najwyżej $n naraz';
  }

  @override
  String cleanupConfirmTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Usunąć $n kontaktów?',
      few: 'Usunąć $n kontakty?',
      one: 'Usunąć 1 kontakt?',
    );
    return '$_temp0';
  }

  @override
  String get cleanupConfirmDevice =>
      'Znikną z radia, ale serwer nadal będzie je znał: można je wgrać z powrotem.';

  @override
  String get cleanupConfirmCache =>
      'Serwer zapomni je, dopóki znowu ich nie usłyszy.';

  @override
  String get cleanupConfirmAll =>
      'Znikną z radia, a serwer zapomni je, dopóki znowu ich nie usłyszy.';

  @override
  String cleanupConfirmRepeaters(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Jest wśród nich $n repeaterów. Zapomniany repeater widać w trasach wiadomości tylko jako hash, dopóki nie zostanie znowu usłyszany.',
      few:
          'Są wśród nich $n repeatery. Zapomniany repeater widać w trasach wiadomości tylko jako hash, dopóki nie zostanie znowu usłyszany.',
      one: 'Jest wśród nich 1 repeater. Zapomniany repeater widać w trasach wiadomości tylko jako hash, dopóki nie zostanie znowu usłyszany.',
    );
    return '$_temp0';
  }

  @override
  String get cleanupConfirmBackup => 'Najpierw serwer zrobi kopię bazy.';

  @override
  String get cleanupReasonSilent => 'dawno niesłyszany';

  @override
  String get cleanupReasonFar => 'daleko';

  @override
  String get cleanupReasonNoPosition => 'bez pozycji';

  @override
  String get cleanupReasonOneDay => 'słyszany jednego dnia';

  @override
  String cleanupReasonOneDayOn(String date) {
    return 'słyszany tylko $date';
  }

  @override
  String get cleanupReasonSameName => 'jest nowszy o tej nazwie';

  @override
  String cleanupReasonNewer(String key, String ago) {
    return 'nowszy: $key ($ago)';
  }

  @override
  String get cleanupReasonName => 'nazwa';

  @override
  String get cleanupReasonType => 'typ';

  @override
  String get cleanupBackup => 'Kopia bazy…';

  @override
  String cleanupProgress(int n, int total) {
    return 'Usunięto $n z $total';
  }

  @override
  String cleanupFailed(int n) {
    return 'Nieusunięte: $n';
  }

  @override
  String get cleanupMayLeave =>
      'Możesz wyjść z tego ekranu, serwer pracuje dalej.';

  @override
  String cleanupDone(int n) {
    return 'Usunięto: $n';
  }

  @override
  String cleanupCancelled(int n) {
    return 'Przerwano. Wcześniej usunięto: $n';
  }

  @override
  String cleanupBackupFile(String file) {
    return 'Kopia: $file';
  }

  @override
  String get cleanupOutGone => 'już go nie było';

  @override
  String get cleanupOutOnRadio => 'jest teraz w radiu';

  @override
  String get cleanupOutNotOnRadio => 'nie było go w radiu';

  @override
  String get cleanupNightlyOn => 'Co noc';

  @override
  String get cleanupNightlyInfo =>
      'Serwer sam usuwa pasujące kontakty, bez pytania. Te filtry są osobne od filtrów ręcznych porządków, a „Niesłyszane od” musi być ustawione.';

  @override
  String get cleanupNightlyHour => 'Godzina';

  @override
  String get cleanupNightlyPaused =>
      'Wyłączone przy aktualizacji serwera: starych ustawień nie dało się bezpiecznie przenieść. Sprawdź filtry i włącz ponownie.';

  @override
  String get cleanupNightlyNeedsDays => 'Ustaw „Niesłyszane od (dni)”';

  @override
  String get cleanupNightlyConfirmTitle => 'Robić porządki co noc?';

  @override
  String cleanupNightlyConfirmBody(String hour) {
    return 'O $hour serwer usunie wszystkie pasujące kontakty, bez pytania.';
  }

  @override
  String serviceRadioConnected(String name) {
    return '$name: połączono';
  }

  @override
  String serviceRadioConnecting(String name) {
    return '$name: łączenie';
  }

  @override
  String get addDevice => 'Dodaj urządzenie';

  @override
  String get devicesSection => 'Urządzenia';

  @override
  String get startEmpty =>
      'Nic tu jeszcze nie ma.\n\nSerwer: sparuj ten telefon ze swoim serwerem mc-webui. W jego interfejsie WWW otwórz Urządzenia i pokaż kod parowania.\nUrządzenie: połącz się wprost z radiem MeshCore w pobliżu, przez Bluetooth, USB lub Wi-Fi.';

  @override
  String get deviceAddIntro =>
      'Radio rozmawia tylko z jedną aplikacją naraz. Najpierw rozłącz je w innych aplikacjach, także na innych telefonach i komputerach.';

  @override
  String get deviceBluetooth => 'Bluetooth';

  @override
  String get deviceSearch => 'Szukaj radia';

  @override
  String get deviceSearching => 'Szukam… dotknij, żeby przerwać';

  @override
  String get deviceSearchHint => 'Radio musi być włączone i blisko';

  @override
  String get deviceSearchFailed =>
      'Nie udało się rozpocząć szukania. Odczekaj chwilę i spróbuj ponownie.';

  @override
  String get deviceNoneFound =>
      'Nie znaleziono radia. Radio połączone z inną aplikacją lub telefonem nie jest tu widoczne. Na Androidzie 11 i starszych musi być też włączona lokalizacja.';

  @override
  String deviceSignal(int rssi) {
    return 'Sygnał $rssi dBm';
  }

  @override
  String get deviceUsb => 'USB';

  @override
  String get deviceUsbConnect => 'Połącz kablem';

  @override
  String get deviceUsbHint =>
      'Najpierw podłącz radio do telefonu. Musi mieć firmware w wersji USB.';

  @override
  String get deviceNetwork => 'Wi-Fi lub sieć';

  @override
  String get deviceNetworkHint =>
      'Dla radia z firmware Wi-Fi w tej samej sieci co telefon.';

  @override
  String get deviceHost => 'Adres';

  @override
  String get devicePort => 'Port';

  @override
  String get deviceBadAddress =>
      'Podaj adres, np. 192.168.1.20, i port od 1 do 65535.';

  @override
  String get deviceConnect => 'Połącz';

  @override
  String get deviceDisconnect => 'Rozłącz';

  @override
  String get deviceRetry => 'Spróbuj ponownie';

  @override
  String get deviceConnecting => 'Łączę z radiem…';

  @override
  String get devicePinHint =>
      'Jeśli Android zapyta o PIN, wpisz ten z ekranu radia. Radio bez ekranu ma zwykle 123456.';

  @override
  String deviceOtherRadio(String found, String wanted) {
    return 'Odpowiedziało tu radio $found, a nie $wanted. Nic nie zmieniono.';
  }

  @override
  String get deviceSharedTitle => 'Tego radia używa serwer';

  @override
  String deviceSharedBody(String name, String server) {
    return '$name to radio Twojego serwera $server. Radio obsługuje jedno połączenie: gdy telefon jest połączony, serwer może nie dostać wiadomości, a telefon może nie dostać tych, które zabierze serwer. Łącz się tylko wtedy, gdy serwer go nie używa.';
  }

  @override
  String get deviceConnectAnyway => 'Połącz mimo to';

  @override
  String deviceDisconnectFirst(String name) {
    return 'Rozłączyć $name?';
  }

  @override
  String get deviceDisconnectFirstBody =>
      'Telefon utrzymuje jedno radio naraz, więc obecne trzeba najpierw rozłączyć. Jeśli niczego nie dodasz, połączy się ponownie.';

  @override
  String get deviceNotConnected =>
      'Niepołączone. Zapisane wiadomości są dostępne.';

  @override
  String get deviceReading => 'Połączono, odczytuję…';

  @override
  String get deviceSettings => 'Nazwa i połączenie';

  @override
  String get deviceRename => 'Zmień nazwę urządzenia';

  @override
  String get deviceNameHelper =>
      'Tylko na tym telefonie. Radio zachowuje własną nazwę.';

  @override
  String get deviceRemove => 'Usuń urządzenie';

  @override
  String deviceRemoveConfirm(String name) {
    return 'Usunąć $name z tego telefonu? Zapisane tu wiadomości zostaną trwale skasowane. W radiu nic się nie zmieni.';
  }

  @override
  String get deviceAddresses => 'Sposoby połączenia';

  @override
  String get deviceAddressesHint =>
      'Używany jest pierwszy. Dotknij innego, żeby się na niego przełączyć; historia jest wspólna.';

  @override
  String get deviceAddressUsed => 'używany';

  @override
  String get deviceAddAddress => 'Dodaj sposób połączenia';

  @override
  String get deviceEditAddress => 'Zmień adres';

  @override
  String get bluetoothAskTitle => 'Dostęp do Bluetooth';

  @override
  String get bluetoothAskBody =>
      'Android zapyta teraz, czy mc-app może znajdować urządzenia w pobliżu i łączyć się z nimi. Aplikacja używa tego tylko do Twojego radia.\n\nAndroid 11 i starsze pytają zamiast tego o lokalizację, bo bez niej nie pozwalają szukać przez Bluetooth. Aplikacja nie odczytuje przy tym Twojego położenia.';

  @override
  String get bluetoothTurnOn => 'Włącz';

  @override
  String get continueButton => 'Dalej';

  @override
  String get linkBluetoothOff => 'Bluetooth w telefonie jest wyłączony.';

  @override
  String get linkNoPermission =>
      'mc-app nie ma dostępu do Bluetooth. Zezwól jej na „Urządzenia w pobliżu” w ustawieniach Androida (Android 11 i starsze: „Lokalizacja”).';

  @override
  String get linkNotFound =>
      'Radio nie odpowiada. Może być wyłączone, za daleko albo połączone z inną aplikacją lub telefonem.';

  @override
  String get linkInUse =>
      'Radia używa inna aplikacja lub serwer. Rozłącz je tam i spróbuj ponownie.';

  @override
  String get linkPairing =>
      'Parowanie nie powiodło się: PIN był błędny albo radio nie pamięta już tego telefonu. Spróbuj ponownie. Radio z ekranem pokazuje na nim PIN, po każdym restarcie nowy, chyba że ma ustawiony własny; radio bez ekranu ma zwykle 123456. Jeśli to nie pomoże, najpierw usuń radio w ustawieniach Bluetooth Androida.';

  @override
  String get linkUsbMissing =>
      'Brak radia na porcie USB. Podłącz je; telefon musi obsługiwać urządzenia USB (OTG).';

  @override
  String get linkUsbRefused =>
      'Android nie dostał zgody na użycie radia USB. Odłącz je, podłącz i zezwól.';

  @override
  String get linkUnreachable =>
      'Pod tym adresem nic nie odpowiada. Sprawdź, czy telefon i radio są w tej samej sieci.';

  @override
  String get linkWrongRadio =>
      'Odpowiada tu inne radio. Nic z niego nie odczytano.';

  @override
  String get errRadioOffline => 'Radio nie jest teraz połączone.';

  @override
  String get errNotSupported =>
      'To jeszcze nie działa przy bezpośrednim połączeniu z radiem.';

  @override
  String get outRadioOffline => 'radio nie jest połączone';

  @override
  String get outChannelNotOnRadio => 'tego kanału nie ma już w radiu';

  @override
  String get storedOnPhone => 'tylko w tym telefonie';

  @override
  String get batteryExplainRadio =>
      'Żeby połączenie z radiem trwało, gdy telefon śpi, Android nie może usypiać mc-app. Na następnym ekranie pokaż wszystkie aplikacje, znajdź mc-app i wybierz „Nie optymalizuj” (Samsung: Aplikacje, mc-app, Bateria, Bez ograniczeń).';

  @override
  String get batteryWarningRadio =>
      'Połączenie z radiem może się zrywać, gdy telefon śpi: optymalizacja baterii jest włączona dla mc-app.';

  @override
  String get deviceStillBusy =>
      'Połączenie z radiem jest jeszcze zamykane. Spróbuj ponownie za chwilę.';

  @override
  String get deviceOff => 'Niepołączone';

  @override
  String get deviceLinkDown => 'Rozłączone';

  @override
  String get sourceMute => 'Wycisz powiadomienia';

  @override
  String get sourceUnmute => 'Włącz powiadomienia';

  @override
  String get sourceMuted => 'Powiadomienia wyciszone';

  @override
  String get movedToPhone => 'Zdjęto z radia (zostaje w telefonie)';

  @override
  String get deleteFromRadioPhone => 'Z radia (zostaw w telefonie)';

  @override
  String get filterPhone => 'Tylko w telefonie';

  @override
  String get hopSearchHintRadio =>
      'Fragment nazwy albo klucza (hex). Repeatery w radiu i w telefonie.';

  @override
  String get signedAdvertHintRadio => 'Radio sprawdzi podpis';

  @override
  String msgBlockBodyRadio(String name) {
    return 'Wiadomości od $name będą ukryte w tej aplikacji. Lista z odblokowaniem: Kontakty > menu > Zablokowani.';
  }

  @override
  String get blockedHintRadio =>
      'Wiadomości zablokowanych nadawców są ukryte w tej aplikacji.';

  @override
  String get channelKeyMissing =>
      'Klucza tego kanału nie ma w telefonie. Połącz radio i spróbuj ponownie.';

  @override
  String get dmStopRetryHintRadio =>
      'Nie będzie wysyłana ponownie; zostanie oznaczona jako niedostarczona.';

  @override
  String get channelDeleteBodyRadio =>
      'Kanał zostanie usunięty z radia, a jego wiadomości z tego telefonu. Tego nie da się cofnąć; możesz dołączyć ponownie, jeśli masz jego klucz.';

  @override
  String get dmRetryIntroRadio =>
      'Gdy nie przychodzi potwierdzenie, aplikacja wysyła wiadomość prywatną ponownie. Ponowienia liczone są po pierwszym wysłaniu: 3 ponowienia = 4 próby.';

  @override
  String get messageSettingsSubtitleRadio => 'Ponawianie wiadomości prywatnych';

  @override
  String get messageSettingsSavedRadio => 'Zapisano w telefonie';

  @override
  String permissionRemoteCliConfirmRadio(String name) {
    return 'Kontakt $name uzyska możliwość uruchamiania poleceń w Twoim radiu przez sieć, także takich, które zmieniają jego ustawienia. Zezwolić?';
  }

  @override
  String get pushUnblockBodyRadio =>
      'Ten kontakt jest zablokowany. Wgranie go do radia odblokuje go; jego wiadomości wrócą.';

  @override
  String channelRegionUnknownRadio(String region) {
    return 'Regionu $region nie ma jeszcze na liście w aplikacji. Bez niego Twoje wiadomości na tym kanale wyjdą w domyślnym regionie radia, jeśli jest ustawiony.';
  }

  @override
  String get regionListEmptyRadio => 'Nie ma jeszcze regionów.';

  @override
  String get errRegionExists => 'Ten region już jest na liście.';

  @override
  String get radioDefaultScopeHintRadio =>
      'Używany dla tego, co jest wysyłane bez własnego regionu (kanały bez regionu). Radio go pamięta. Region dodaje się do listy w szczegółach kanału.';

  @override
  String get channelResendHintRadio =>
      'Po wysłaniu na kanał aplikacja nasłuchuje, czy jakiś repeater powtórzy wiadomość. Gdy żadnego nie usłyszy, wysyła ten sam pakiet jeszcze raz (jak „Powtórz w eterze”), nasłuchuje ponownie i oznacza wiadomość jako nieusłyszaną, jeśli dalej nic. Tylko raz i tylko wtedy, gdy radio pozostaje połączone.';

  @override
  String get pickTarget => 'Gdzie dodać?';

  @override
  String get errInvalidAdvert => 'Link jest uszkodzony albo ma zły podpis.';

  @override
  String get errNoAdvert =>
      'Radio nie słyszało jeszcze ogłoszenia tego kontaktu.';

  @override
  String get errInvalidInput => 'Ta wartość jest nieprawidłowa.';

  @override
  String get errRadioRefused => 'Radio odmówiło.';

  @override
  String get errNotKnown => 'Nie ma już tego w aplikacji.';

  @override
  String get errDuplicatePath => 'Ta ścieżka jest już zapisana dla kontaktu.';

  @override
  String get errTooManyPaths =>
      'Kontakt ma już największą dozwoloną liczbę zapisanych ścieżek.';

  @override
  String get errAppInternal =>
      'Coś poszło nie tak w aplikacji. Spróbuj ponownie.';

  @override
  String get telemetryPermissionsHintRadio =>
      'Działa tylko, gdy ustawienie telemetrii w radiu to „Kontakty z uprawnieniem” (Radio, Moje radio).';

  @override
  String get dmRetryNotRunningRadio =>
      'Nie ma czego zatrzymywać: ponowienia już się skończyły.';

  @override
  String get radioNotConnectedRadio =>
      'Radio nie jest teraz połączone. Widać to, co podało ostatnio; zmiany nie są możliwe.';

  @override
  String get radioUnknownRadio =>
      'Nic jeszcze nie wiadomo o tym radiu. Połącz się z nim raz.';

  @override
  String get clockPhone => 'Zegar telefonu';

  @override
  String get clockSyncConfirmRadio =>
      'Ustawić zegar radia według telefonu? Da się go przestawić tylko do przodu: radio, które się śpieszy, nadal będzie się śpieszyć.';

  @override
  String get clockOutcomeSetRadio => 'Zegar ustawiony według telefonu';

  @override
  String get clockOutcomeAheadRadio =>
      'Radio śpieszy się względem telefonu: nic nie zmieniono, bo firmware nie cofa zegara. Restart zwykle też nie pomaga.';

  @override
  String get clockAutoHint =>
      'Aplikacja sama pilnuje zegara radia: przy każdym połączeniu i co godzinę.';

  @override
  String get errPhoneClock =>
      'Zegar telefonu wygląda na zły. Najpierw ustaw go w telefonie.';

  @override
  String get rebootConfirmRadio =>
      'Zrestartować radio?\n\nNa kilka sekund zniknie z sieci. Wiadomości wysłane do Ciebie w tym czasie mogą zginąć. Aplikacja połączy się ponownie sama.';

  @override
  String get paramsRepeatHintRadio =>
      'Przy włączonym powtarzaniu firmware przyjmuje tylko swoje częstotliwości powtarzania. Ta aplikacja nie umie jeszcze go wyłączyć.';

  @override
  String get pinTitle => 'PIN Bluetooth';

  @override
  String get pinOwn => 'Własny';

  @override
  String get pinRadios => 'Ustalony przez radio';

  @override
  String get pinHint =>
      'Sześć cyfr. Nowy PIN działa po restarcie radia, dla telefonów parowanych od tej chwili. Radiu bez Bluetooth nic nie daje.';

  @override
  String get pinInvalid => 'Sześć cyfr, pierwsza inna niż 0';

  @override
  String get pinUseRadios => 'Użyj ustalonego przez radio';

  @override
  String get pinSaved => 'Zapisano. Zadziała po restarcie radia.';

  @override
  String get contactMute => 'Wycisz';

  @override
  String get contactUnmute => 'Wyłącz wyciszenie';

  @override
  String get contactMuted =>
      'Wyciszono: bez powiadomień, nieprzeczytane są nadal liczone.';

  @override
  String get contactUnmuted => 'Powiadomienia znów włączone.';

  @override
  String get notifyProfilesIntroRadio =>
      'Profil sprawia, że ruchliwy kanał powiadamia tylko o niektórych wiadomościach: z nazwą tego radia, z danym słowem albo od danego nadawcy. Profile są zapisane w tym telefonie i wspólne dla wszystkich jego radii; wybierasz je na stronie kanału. Zależy od nich także kolor licznika nieprzeczytanych.';

  @override
  String notifyProfilesTooManyRadio(int max) {
    return 'Aplikacja przechowuje najwyżej $max profili.';
  }

  @override
  String get notifyProfileDeleteBodyRadio =>
      'Profil zostanie usunięty dla wszystkich radii w tym telefonie. Kanały, które go używają, znów będą powiadamiać o każdej wiadomości.';

  @override
  String get analyzerDeleteBodyRadio =>
      'Analizator zniknie dla wszystkich radii w tym telefonie.';

  @override
  String get searchInvalidRadio => 'Wpisz co najmniej jedną literę lub cyfrę.';

  @override
  String get notifyProfileUnknownRulesRadio =>
      'Ma reguły, których ta wersja aplikacji nie zna. Aby go zmienić, zaktualizuj aplikację.';

  @override
  String get libraryTitle => 'Ustawienia z serwera';

  @override
  String get librarySubtitle =>
      'Analizatory, profile powiadomień, regiony i brokery MQTT ze sparowanego serwera; kopiowanie kanałów i kontaktów';

  @override
  String get libraryIntro =>
      'Analizatory, profile powiadomień i brokery MQTT są wspólne dla wszystkich radii w tym telefonie. Mogą być własne albo skopiowane ze sparowanego serwera; kopia odświeża się, gdy serwer jest osiągalny. Na serwer nic nie jest wysyłane.';

  @override
  String get libraryRegions => 'Regiony';

  @override
  String get libraryOwn => 'Własne';

  @override
  String get libraryOwnHint => 'Zmieniane w tym telefonie';

  @override
  String libraryFrom(String server) {
    return 'Z serwera $server';
  }

  @override
  String get libraryFromHint => 'Zmieniane na serwerze, tutaj tylko do odczytu';

  @override
  String libraryAsOf(String when) {
    return 'Stan z $when';
  }

  @override
  String get libraryReadOnly =>
      'Pochodzi z serwera: zmień to tam albo przełącz na własne.';

  @override
  String get libraryRefresh => 'Odśwież teraz';

  @override
  String get libraryReplaceTitle => 'Zastąpić własną listę?';

  @override
  String libraryReplaceAnalyzers(String server) {
    return 'Analizatory w tym telefonie zostaną zastąpione tymi z serwera $server.';
  }

  @override
  String libraryReplaceProfiles(String server) {
    return 'Profile w tym telefonie zostaną zastąpione tymi z serwera $server. Kanały, które używają Twoich, będą powiadamiać o każdej wiadomości, dopóki nie wybierzesz innego profilu.';
  }

  @override
  String get libraryReplaceOk => 'Zastąp';

  @override
  String get libraryNoServer =>
      'Nie ma sparowanego serwera, z którego można teraz czytać.';

  @override
  String get copyTitle => 'Skopiuj do tego radia';

  @override
  String get copySubtitle => 'Kanały i kontakty z serwera, jednorazowo';

  @override
  String get copyServer => 'Serwer';

  @override
  String copyIntro(String server) {
    return 'Kopiuje z serwera $server to, co wybierzesz. To jednorazowa kopia: późniejsze zmiany na serwerze już tu nie trafią. Na serwerze nic się nie zmienia, a z radia nic nie znika.';
  }

  @override
  String get copyChannels => 'Kanały';

  @override
  String get copyOwnerOnly => 'Kanały może skopiować tylko właściciel serwera.';

  @override
  String get copyNoChannels => 'Radio ma już wszystkie kanały tego serwera.';

  @override
  String get copyContacts => 'Kontakty';

  @override
  String get copyContactsHint => 'Razem z zapisanymi ścieżkami.';

  @override
  String get copyPathsOnly =>
      'Jest już w radiu: skopiują się tylko zapisane ścieżki';

  @override
  String copyStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kopiuj ($count)',
      zero: 'Kopiuj',
    );
    return '$_temp0';
  }

  @override
  String copyProgress(int done, int total) {
    return 'Kopiowanie: $done z $total';
  }

  @override
  String get copyStop => 'Zatrzymaj';

  @override
  String copyDone(int done, int total) {
    return 'Skopiowano $done z $total';
  }

  @override
  String get copyNotTried => 'Nie skopiowano';

  @override
  String get copyAgain => 'Kopiuj dalej';

  @override
  String get libraryRefreshed => 'Odświeżono';

  @override
  String get libraryStale =>
      'Nie udało się odświeżyć wszystkiego: serwer nie odpowiedział albo odmówił. Zostaje ostatnia kopia.';

  @override
  String get libraryNotAsked =>
      'Ten serwer trzeba sparować ponownie; kopia się nie odświeża.';

  @override
  String copyPartly(String reason) {
    return 'Kontakt jest w radiu, ale nie wszystkie ścieżki się skopiowały: $reason';
  }

  @override
  String get notifyProfilesSubtitle =>
      'O których wiadomościach z kanału powiadamiać';

  @override
  String get regionsSubtitle => 'Dokąd są przekazywane wiadomości z kanału';

  @override
  String get regionsIntro =>
      'Regiony, do których można wysyłać wiadomości z kanału: przekazują je tylko repeatery zezwalające na dany region. Region kanału wybierasz na jego stronie, a domyślny region radia w „Moje radio”.';

  @override
  String regionUsedBy(String channels) {
    return 'Używany przez: $channels';
  }

  @override
  String get regionFromServer => 'Z serwera';

  @override
  String regionDeleteTitle(String name) {
    return 'Usunąć region $name?';
  }

  @override
  String get regionDeleteBody =>
      'Zniknie z listy tego radia. Zapisane wiadomości zachowają jego nazwę.';

  @override
  String regionDeleted(String name) {
    return 'Usunięto $name.';
  }

  @override
  String get errRegionInUse =>
      'Ten region jest ustawiony w kanale. Najpierw wybierz dla kanału inny.';

  @override
  String get errRegionDefault =>
      'To domyślny region radia. Najpierw wybierz inny domyślny w „Moje radio”.';

  @override
  String get errRegionFromServer =>
      'Ten region pochodzi z serwera i zostałby dodany ponownie. Najpierw przełącz listę na własną.';

  @override
  String get libraryRegionsNote =>
      'Nowe regiony z serwera dochodzą same. Możesz też dodać własne.';

  @override
  String get librarySourceChange => 'Zmień źródło';

  @override
  String get libraryMakeOwn => 'Przełącz na własne';

  @override
  String get libraryNowOwn => 'Lista jest teraz własna.';

  @override
  String get observerIntroRadio =>
      'Publikuje każdy pakiet usłyszany przez radio do publicznych analizatorów pakietów albo do Twojego brokera MQTT, dopóki telefon jest połączony z radiem. Domyślnie wyłączone.';

  @override
  String get observerInfoRadio =>
      'Co staje się publiczne: każdy pakiet usłyszany przez radio, jego nazwa i klucz, model, firmware i parametry, wersja tej aplikacji oraz kod lokalizacji. Repeatery na trasie pakietów zdradzają w przybliżeniu, gdzie i kiedy było radio.\n\nBrakuje pakietów dłuższych niż 173 bajty, bo radio nie przekazuje ich do telefonu.\n\nPrzez dane komórkowe to około 10 MB dziennie na każdego brokera, a w ruchliwej sieci więcej.';

  @override
  String get observerPresetTokenRadio =>
      'Bez loginu i hasła: broker przyjmuje token, który radio podpisuje własnym kluczem.';

  @override
  String get observerBrokerDeleteRadio =>
      'Wszystkie radia w tym telefonie przestaną do niego publikować.';

  @override
  String get observerRadioAway => 'radio nie jest połączone';

  @override
  String get observerNoBrokers => 'żaden broker nie jest włączony';

  @override
  String get observerNeedsIata => 'Potrzebny jest kod lokalizacji (IATA).';

  @override
  String get observerCannotSign =>
      'Firmware radia nie potrafi podpisać logowania.';

  @override
  String get observerSignFailed =>
      'Radio nie podpisało logowania. Kolejna próba za kilka minut.';

  @override
  String get observerRefused =>
      'Broker odrzucił logowanie. Kolejne próby co 10 minut.';

  @override
  String get observerUnreachable => 'Nie można połączyć się z brokerem.';

  @override
  String get observerLost => 'Połączenie zostało przerwane.';

  @override
  String get observerNeedsPassword =>
      'Brakuje hasła, bo hasła nie są kopiowane. Otwórz brokera i je wpisz.';

  @override
  String get observerUnknownPreset =>
      'Ta wersja aplikacji nie zna tego rodzaju brokera.';

  @override
  String libraryReplaceBrokers(String server) {
    return 'Brokery MQTT w tym telefonie, razem z hasłami, zostaną zastąpione listą z serwera $server. Lista przychodzi bez haseł.';
  }

  @override
  String get libraryBrokersNote =>
      'Lista jest tu tylko do odczytu. Przełącznik dotyczy tylko tego radia, a hasła wpisuje się w telefonie.';

  @override
  String get observerWifiOnly => 'Tylko przez Wi-Fi';

  @override
  String get observerWifiOnlyHint =>
      'Przez dane komórkowe nic nie jest publikowane.';

  @override
  String get observerNoWifi => 'telefon nie jest w sieci Wi-Fi';

  @override
  String get observerDuplicate => 'Ten broker jest już na liście.';

  @override
  String get observerBrokerChanged =>
      'Ten broker zmienił się w międzyczasie. Wróć, otwórz go ponownie i sprawdź adres.';

  @override
  String get errLoginRefused => 'Węzeł odrzucił logowanie.';

  @override
  String get loginNotSaved =>
      'Zalogowano. Hasło nie zostało zapisane, bo może nie być właściwe.';

  @override
  String get logoutBodyRadio =>
      'Telefon nie będzie logował się ponownie; pokój może nadal przysyłać posty.';

  @override
  String get roomAutoLoginHintRadio =>
      'Telefon loguje się ponownie po ponownym uruchomieniu radia, gdy post zostanie bez odpowiedzi albo gdy pokój milczy od 12 godzin.';

  @override
  String get roomMuteHintRadio => 'Posty nie powiadamiają.';

  @override
  String get roomPasswordForgetBodyRadio =>
      'Telefon przestanie je przechowywać.';

  @override
  String get roomPasswordHintRadio =>
      'Zostaw puste, jeśli pokój już zna Twoje radio.';

  @override
  String get roomPasswordSavedRadio => 'Zapisane w tym telefonie';

  @override
  String get roomPasswordSaveHintRadio =>
      'Telefon użyje go przy logowaniu; teraz nie jest sprawdzane.';

  @override
  String get roomStaleRadio =>
      'pokój mógł zapomnieć logowanie: zaloguj się jeszcze raz';

  @override
  String get savePasswordOnPhone => 'Zapisz hasło w tym telefonie';

  @override
  String get useSavedPasswordRadio => 'Użyj zapisanego hasła';

  @override
  String get searchRooms => 'Szukaj pokoi';

  @override
  String get cleanupFiltersInfoRadio =>
      'Bez filtrów widać wszystkie kontakty, żaden nie jest zaznaczony. Z filtrami kontakt musi pasować do wszystkich. Zawsze zostają na swoim miejscu: kontakty chronione, ulubione, z wiadomościami i z własnymi zapisanymi ścieżkami, repeatery z zapisanych ścieżek i te, do których się logowałeś, oraz pokoje, do których jesteś zalogowany. Zablokowane nigdy nie są usuwane.';

  @override
  String get cleanupNotHeardInfoRadio =>
      'Według tego, kiedy radio słyszało go ostatnio. Kontakt bez tej daty nigdy nie pasuje.';

  @override
  String get cleanupWhereManual =>
      'Radio: kontakty zapisane w radiu. Można je przenieść do pamięci serwera albo usunąć całkiem. Pamięć: kontakty, które zna tylko serwer. Można je wgrać do radia albo zapomnieć. Oba: tylko usuwanie.';

  @override
  String get cleanupWhereRadio =>
      'Radio: kontakty zapisane w radiu. Można je przenieść do telefonu albo usunąć całkiem. Telefon: kontakty, które zna tylko ten telefon. Można je wgrać do radia albo zapomnieć. Oba: tylko usuwanie.';

  @override
  String get cleanupScopePhone => 'Telefon';

  @override
  String cleanupMoveTickedCache(int n) {
    return 'Przenieś zaznaczone do pamięci ($n)';
  }

  @override
  String cleanupPushTicked(int n) {
    return 'Wgraj zaznaczone do radia ($n)';
  }

  @override
  String cleanupConfirmTitleCache(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Przenieść $n kontaktów do pamięci?',
      few: 'Przenieść $n kontakty do pamięci?',
      one: 'Przenieść 1 kontakt do pamięci?',
    );
    return '$_temp0';
  }

  @override
  String cleanupConfirmTitlePush(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Wgrać $n kontaktów do radia?',
      few: 'Wgrać $n kontakty do radia?',
      one: 'Wgrać 1 kontakt do radia?',
    );
    return '$_temp0';
  }

  @override
  String get cleanupConfirmPush => 'Ignorowane przestaną być ignorowane.';

  @override
  String cleanupFreePlaces(int n) {
    return 'Wolne miejsca w radiu: $n.';
  }

  @override
  String cleanupNoRoom(int n, int free) {
    return 'Za mało miejsca w radiu: wolne $free, zaznaczone $n.';
  }

  @override
  String get cleanupPush => 'Wgraj';

  @override
  String get cleanupConfirmForgetRadio =>
      'Znikną z radia, a ten telefon zapomni je, dopóki radio znowu ich nie usłyszy.';

  @override
  String get cleanupConfirmForgetPhone =>
      'Ten telefon zapomni je, dopóki radio znowu ich nie usłyszy.';

  @override
  String cleanupDoneCache(int n) {
    return 'Przeniesiono do pamięci: $n';
  }

  @override
  String cleanupDonePush(int n) {
    return 'Wgrano do radia: $n';
  }

  @override
  String cleanupFailedPush(int n) {
    return 'Niewgrane: $n';
  }

  @override
  String cleanupProgressPush(int n, int total) {
    return 'Wgrano $n z $total';
  }

  @override
  String get cleanupMayLeavePush =>
      'Możesz wyjść z tego ekranu, ale nie zamykaj aplikacji, dopóki to trwa.';

  @override
  String get cleanupMove => 'Przenieś';

  @override
  String cleanupMoveTicked(int n) {
    return 'Przenieś zaznaczone do telefonu ($n)';
  }

  @override
  String cleanupConfirmTitleRadio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Przenieść $n kontaktów do telefonu?',
      few: 'Przenieść $n kontakty do telefonu?',
      one: 'Przenieść 1 kontakt do telefonu?',
    );
    return '$_temp0';
  }

  @override
  String get cleanupConfirmRadio =>
      'Znikną z radia i zostaną w tym telefonie. Dopóki tam są, radio nie może do nich pisać ani odczytać ich wiadomości.';

  @override
  String cleanupProgressRadio(int n, int total) {
    return 'Przeniesiono $n z $total';
  }

  @override
  String cleanupFailedRadio(int n) {
    return 'Nieprzeniesione: $n';
  }

  @override
  String get cleanupMayLeaveRadio =>
      'Możesz wyjść z tego ekranu, telefon pracuje dalej.';

  @override
  String cleanupDoneRadio(int n) {
    return 'Przeniesiono do telefonu: $n';
  }

  @override
  String cleanupCancelledRadio(int n) {
    return 'Przerwano. Wcześniej przeniesiono: $n';
  }

  @override
  String get errNoPath =>
      'Nie znamy ścieżki do niego, a na to odpowiada tylko po ścieżce. Najpierw się zaloguj albo ustaw ścieżkę.';

  @override
  String get errAnswerOpen =>
      'Nie wysłano: odpowiedź na poprzednie polecenie może jeszcze przyjść i zostałaby wzięta za odpowiedź na to. Spróbuj ponownie za pół minuty.';

  @override
  String get errRegionLoad =>
      'Nie wysłano: po region load repeater czyta każde następne polecenie jako wiersz listy.';

  @override
  String get errBadAnswer =>
      'Przyszła odpowiedź, której aplikacja nie rozumie.';

  @override
  String get repeatersNoneRadio => 'Brak repeaterów w radiu.';

  @override
  String get repeatersListedRadio => 'Moje repeatery';

  @override
  String get repeaterPasswordHintRadio =>
      'Hasło administratora albo gościa, najwyżej 15 znaków. Puste: rola, którą repeater pamięta dla tego radia, a jeśli jej nie ma, logowanie jako gość, gdy hasło gościa jest domyślne (puste).';

  @override
  String repeaterClockBehindRadio(Object d) {
    return 'Jego zegar spóźnia się o $d.';
  }

  @override
  String get rsApplyPasswordWarningRadio =>
      'Od teraz logujesz się do tego repeatera nowym hasłem administratora. Hasło zapisane w tym telefonie zostanie zmienione razem z nim.';

  @override
  String get rsApplyNameNoteRadio =>
      'Inni, a także ten telefon, zobaczą nową nazwę po następnym advercie repeatera.';

  @override
  String get rsSavedPasswordUpdatedRadio =>
      'Hasło zapisane w tym telefonie zostało zmienione na nowe.';

  @override
  String get rsSavedPasswordNotStoredRadio =>
      'Nie udało się zmienić hasła zapisanego w tym telefonie. Zaloguj się nowym hasłem i zapisz je.';

  @override
  String get rsActClockSyncRadio => 'Ustaw zegar według tego telefonu';

  @override
  String get errFloodUnsure =>
      'Brak odpowiedzi. Region mógł zostać przeniesiony i może teraz przepuszczać flood, który był zablokowany.';

  @override
  String get radioAdvanced => 'Zaawansowane';

  @override
  String get ownConsoleHint => 'Polecenia dla samego radia';

  @override
  String ownConsoleIntro(String name) {
    return 'Polecenia trafiają do Twojego radia $name dokładnie tak, jak je wpiszesz. Nic nie idzie w eter. Dotknij polecenia, żeby je znów edytować.';
  }

  @override
  String get ownConsoleSilent =>
      'Wykonano. Na to polecenie radio nie odpowiada.';

  @override
  String ownConsoleConfirmBody(String name) {
    return 'Po tym poleceniu telefon może stracić radio: wyłączy się albo zniknie z sieci Wi-Fi. Żeby je wysłać, wpisz nazwę radia: $name';
  }

  @override
  String get ownConsoleClearHistoryBody =>
      'Polecenia zapisane na tym telefonie dla tego radia zostaną usunięte. Okno konsoli zostaje.';

  @override
  String get wifiTitle => 'Wi-Fi radia';

  @override
  String get wifiHint => 'Sieć, do której łączy się radio';

  @override
  String get wifiNone => 'To radio albo jego oprogramowanie nie ma Wi-Fi.';

  @override
  String get wifiEnabled => 'Wi-Fi włączone';

  @override
  String get wifiNetwork => 'Nazwa sieci (SSID)';

  @override
  String get wifiNetworkBad => 'Od 1 do 32 bajtów';

  @override
  String get wifiPassword => 'Hasło';

  @override
  String get wifiPasswordKept =>
      'Puste: hasło zostaje bez zmian. Aplikacja nie odczytuje go z radia.';

  @override
  String get wifiPasswordNew => 'Inna sieć wymaga podania hasła.';

  @override
  String get wifiPasswordBad => 'Od 8 do 63 znaków';

  @override
  String get wifiOpen => 'Sieć bez hasła';

  @override
  String wifiConnectedAs(String ip) {
    return 'Połączone, adres $ip';
  }

  @override
  String get wifiNotConnected => 'Niepołączone';

  @override
  String get wifiSaved => 'Zapisano. Zadziała po restarcie radia.';

  @override
  String get wifiLoseTitle => 'Zmienić Wi-Fi?';

  @override
  String get wifiLoseBody =>
      'Telefon łączy się z tym radiem przez Wi-Fi. Jeśli nowe ustawienia będą błędne, po restarcie nie da się z nim połączyć inaczej niż przez Bluetooth albo USB.';

  @override
  String get identityTitle => 'Klucz tożsamości';

  @override
  String get identityHint => 'Kopia klucza albo wgranie innego';

  @override
  String get identityExport => 'Pokaż klucz prywatny';

  @override
  String get identityExportHint =>
      'Kopia pozwala przywrócić tożsamość tego radia, także na innym sprzęcie.';

  @override
  String get identityExportConfirm =>
      'Kto ma ten klucz, może się pod Ciebie podszywać i czytać Twoje wiadomości prywatne. Klucza nie da się unieważnić. Pokaż go tylko tam, gdzie nikt inny nie widzi ekranu.';

  @override
  String get identityShow => 'Pokaż';

  @override
  String get identityCopyHint =>
      'Przechowuj go w menedżerze haseł. Skopiowaną treść mogą odczytać inne aplikacje.';

  @override
  String get identityImport => 'Wgraj inny klucz';

  @override
  String get identityImportHint =>
      'Radio staje się innym węzłem: ma inny klucz i nowy, pusty wpis w aplikacji. Dotychczasowa historia zostaje pod starym wpisem.';

  @override
  String get identityField => 'Klucz prywatny (128 cyfr szesnastkowych)';

  @override
  String get identityImportConfirm =>
      'Obecny klucz radia zostanie nadpisany. Bez kopii przepadnie na zawsze, a Twoje kontakty będą znać radio tylko z nowego klucza.';

  @override
  String get identityImportButton => 'Nadpisz klucz';

  @override
  String get identitySame => 'Radio ma już ten klucz.';

  @override
  String identityChanged(String key) {
    return 'Radio ma nowy klucz: $key';
  }

  @override
  String get resetTitle => 'Przywracanie ustawień fabrycznych';

  @override
  String get resetHint => 'Czyści radio: ustawienia, kontakty, kanały i klucz';

  @override
  String resetBody(String name) {
    return 'Z radia zniknie wszystko: ustawienia, kontakty, kanały, czekające wiadomości i klucz tożsamości. Bez kopii klucza ta tożsamość przepadnie na zawsze. Historia w telefonie zostaje.\n\nŻeby kontynuować, wpisz nazwę radia: $name';
  }

  @override
  String get resetButton => 'Wyczyść';

  @override
  String get resetDoneTitle => 'Radio wyczyszczone';

  @override
  String get resetDoneBody =>
      'Uruchamia się z nowym kluczem, więc dodaj je do aplikacji ponownie. Własny PIN Bluetooth też zniknął: wpisz ten z ekranu radia, a dla radia bez ekranu zwykle 123456. Jeśli nie połączy się przez Bluetooth, najpierw usuń je z urządzeń sparowanych w ustawieniach Bluetooth telefonu.';

  @override
  String get radioNameLabel => 'Nazwa radia';

  @override
  String get errKeyDisabled =>
      'Oprogramowanie tego radia nie wydaje klucza i nie przyjmuje innego.';

  @override
  String get errInvalidKey =>
      'To nie jest klucz prywatny, którego radio może użyć.';

  @override
  String get packetsTitle => 'Pakiety na żywo';

  @override
  String get packetsSubtitle => 'Wszystko, co słyszy radio, na bieżąco';

  @override
  String packetsHint(int max, int bytes) {
    return 'Ostatnie $max pakietów, tylko dopóki ten ekran jest otwarty. Brakuje pakietów dłuższych niż $bytes bajtów: radio ich nie zgłasza.';
  }

  @override
  String get packetsWaiting =>
      'Nasłuch. Pakiety pojawią się tu, gdy radio je usłyszy.';

  @override
  String get packetsPause => 'Wstrzymaj';

  @override
  String get packetsResume => 'Wznów';

  @override
  String get packetsClear => 'Wyczyść listę';

  @override
  String packetsBytes(int n) {
    return '$n B';
  }

  @override
  String packetsRegion(String name) {
    return 'region $name';
  }

  @override
  String get packetsRegionUnknown => 'nieznany region';

  @override
  String get packetsFlood => 'flood';

  @override
  String get packetsDirect => 'direct';

  @override
  String packetsHops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n skoku',
      many: '$n skoków',
      few: '$n skoki',
      one: '1 skok',
      zero: 'bez skoków',
    );
    return '$_temp0';
  }

  @override
  String get packetsCut => 'niepełny';

  @override
  String get packetReq => 'Zapytanie';

  @override
  String get packetResponse => 'Odpowiedź';

  @override
  String get packetText => 'Wiadomość prywatna';

  @override
  String get packetAck => 'Potwierdzenie';

  @override
  String get packetAdvert => 'Advert';

  @override
  String get packetChannel => 'Wiadomość na kanale';

  @override
  String get packetChannelData => 'Dane na kanale';

  @override
  String get packetAnonReq => 'Zapytanie bez logowania';

  @override
  String get packetPath => 'Ścieżka';

  @override
  String get packetTrace => 'Trace';

  @override
  String get packetMultipart => 'Część serii';

  @override
  String get packetControl => 'Sterowanie';

  @override
  String get packetCustom => 'Niestandardowy';

  @override
  String get packetUnknown => 'Nieczytelny';

  @override
  String get resetUnsureTitle => 'Radio prawdopodobnie wyczyszczone';

  @override
  String get resetUnsureBody =>
      'Radio dostało polecenie, ale jeszcze nie wróciło, więc nie ma pewności. Jeśli znów połączy się pod tym wpisem, nie zostało wyczyszczone. W przeciwnym razie dodaj je do aplikacji ponownie: ma nowy klucz. Przy Bluetooth najpierw usuń je z urządzeń sparowanych w ustawieniach Bluetooth telefonu, a potem wpisz PIN z ekranu radia (bez ekranu zwykle 123456).';

  @override
  String get errNotWiped =>
      'Radio wróciło ze starym kluczem: nie zostało wyczyszczone.';

  @override
  String get errKeyUnsure =>
      'Nie ma pewności, czy radio przyjęło klucz. Jeśli ten wpis pokaże, że odpowiada inne radio, dodaj radio do aplikacji ponownie.';

  @override
  String get alertsOfferTitle => 'Powiadamiać o nowych wiadomościach?';

  @override
  String get alertsOfferBody =>
      'Aplikacja może powiadamiać, gdy działa w tle. Zmienisz to w Ustawieniach, a dla kanałów osobno.';

  @override
  String get alertsOfferBodyServers =>
      'Aplikacja może powiadamiać, gdy działa w tle: o wiadomościach z tego radia i z Twoich serwerów. Zmienisz to w Ustawieniach, a dla kanałów osobno.';

  @override
  String get alertsOfferNo => 'Nie teraz';

  @override
  String get alertsOfferYes => 'Włącz';

  @override
  String toPhoneN(int n) {
    return 'Do telefonu ($n)';
  }

  @override
  String toRadioN(int n) {
    return 'Do radia ($n)';
  }

  @override
  String keptOnPhoneCount(int n) {
    return 'Zapisano tylko w telefonie: $n.';
  }

  @override
  String get takeTitle => 'Kontakty serwera do telefonu';

  @override
  String get takeSubtitle => 'Wszystkie naraz, dla nazw i tras. Nie do radia.';

  @override
  String takeIntro(String server) {
    return 'Zapisuje w telefonie, dla tego radia, kontakty znane serwerowi $server, także ignorowane: nazwy w czatach, pozycje na mapach i trasy. Do radia nie trafiają. To jednorazowa kopia: aby dostać nowe, zrób ją jeszcze raz.';
  }

  @override
  String takeStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisz w telefonie ($count)',
      zero: 'Zapisz w telefonie',
    );
    return '$_temp0';
  }

  @override
  String takeDone(int added, int updated, int same) {
    return 'Nowe: $added. Zaktualizowane: $updated. Już były: $same.';
  }

  @override
  String get newNodesTitle => 'Nowe węzły';

  @override
  String get newNodesPhone => 'Zapisuj tylko w telefonie';

  @override
  String get newNodesPhoneHint =>
      'Nowe węzły trafiają do kontaktów w telefonie: widzisz je na liście, na mapie i w trasach. Nie zajmują miejsca w radiu.';

  @override
  String get newNodesAsk => 'Niech czekają na zatwierdzenie';

  @override
  String get newNodesAskHint =>
      'O każdym decydujesz sam: do telefonu, do radia albo odrzuć.';

  @override
  String get newNodesRadio => 'Dodawaj do radia';

  @override
  String get newNodesRadioHint =>
      'Radio dodaje każdy usłyszany węzeł, aż jego lista się zapełni.';

  @override
  String get newNodesFirstMessage =>
      'Radio odczyta wiadomości prywatne tylko od własnych kontaktów. Kto nie jest w radiu, nie napisze do Ciebie pierwszy: wiadomość przepadnie, a radio ani aplikacja o tym nie powie. Osoby, od których chcesz dostawać wiadomości, wgraj do radia.';

  @override
  String get newNodesWhere =>
      'To, czy radio samo dodaje węzły, jest zapisane w radiu i działa też w innych aplikacjach. Zmienisz to później: Kontakty, Czekające na zatwierdzenie.';

  @override
  String get newNodesLeave => 'Zostaw, jak jest';

  @override
  String get manualApprovalHintRadio => 'Radio nie dodaje samo nowych węzłów';

  @override
  String get autoIgnoreRadio => 'Nowe węzły tylko w telefonie';

  @override
  String get consoleOtaTitle => 'Uruchomić aktualizację firmware?';

  @override
  String consoleOtaBody(String name) {
    return '$name działa dalej i czeka na nowe oprogramowanie: przez własną sieć Wi-Fi (MeshCore-OTA) albo przez Bluetooth, zależnie od płytki. Żeby wgrać plik, musisz być blisko. Restart repeatera kończy czekanie.';
  }

  @override
  String get consoleOtaStart => 'Uruchom';

  @override
  String get confirmNameLenient =>
      'Wystarczą litery i cyfry. Wielkość liter, symbole i emoji nie mają znaczenia.';

  @override
  String get consoleTempRadioTitle => 'Zmienić na chwilę parametry radia?';

  @override
  String consoleTempRadioBody(String name) {
    return '$name przełączy się na te parametry i na Twoich będzie nieosiągalny, dopóki nie minie podany czas w minutach. Potem sam wróci do poprzednich.';
  }

  @override
  String get consoleClockRebootTitle => 'Cofnąć zegar i zrestartować?';

  @override
  String consoleClockRebootBody(String name) {
    return '$name cofnie zegar do 15 maja 2024 i się zrestartuje. Na to polecenie nie odpowiada. Potem ustaw mu zegar, bo inaczej inne węzły mogą pomijać jego ogłoszenia.';
  }

  @override
  String get consoleRiskTitle => 'Wysłać to polecenie?';

  @override
  String consoleRiskBody(String name) {
    return '$name może po tym poleceniu nie wrócić: wyłączyć się, stać się nieosiągalny albo dostać inny klucz.';
  }
}
