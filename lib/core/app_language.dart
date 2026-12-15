// The app's language (testing week T15, 2026-12-15): system, en or pl, kept
// in the app's config and read by the UI and the background service alike.
//
// Android 13+ also has a per-app language in the system settings
// (android:localeConfig). The two are kept as one choice: the last one made
// wins, wherever it was made. A change in the app is written to the system
// (LocaleManager); a different system choice found when the app starts or
// comes back to the front is taken into the app's setting.
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../l10n/app_localizations.dart';

/// The values of the setting.
const appLanguages = ['system', 'en', 'pl'];

/// [language] as stored: anything unknown is the system's.
String normalLanguage(Object? language) => appLanguages.contains(language) ? language as String : 'system';

/// The locale the app is shown in; null: the phone's (MaterialApp then
/// picks from the system locales).
Locale? appLocaleOf(String language) => language == 'system' ? null : Locale(language);

/// The locale of the background service, which has no MaterialApp: the
/// chosen one, or the phone's language when it is one of the app's.
Locale serviceLocaleOf(String language, {String? systemLocale}) {
  final chosen = appLocaleOf(language);
  if (chosen != null) return chosen;
  final lang = (systemLocale ?? Platform.localeName).split(RegExp('[_-]')).first;
  return AppLocalizations.supportedLocales.firstWhere(
    (l) => l.languageCode == lang,
    orElse: () => const Locale('en'),
  );
}

/// The system's per-app language (Android 13+, MainActivity's channel).
class SystemAppLanguage {
  SystemAppLanguage._();
  static final instance = SystemAppLanguage._();

  static const _channel = MethodChannel('mc_app/language');

  /// What the system has for the app: system, en or pl; null when it has no
  /// such setting (before Android 13, not Android, a test).
  Future<String?> read() async {
    try {
      final v = await _channel.invokeMethod<String>('get');
      if (v == null) return null;
      // A list ("pl,en") or a tag ("pl-PL"): the first language counts.
      final lang = v.split(',').first.split(RegExp('[_-]')).first.trim();
      return lang.isEmpty ? 'system' : normalLanguage(lang);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Sets the system's per-app language ('system': none, the phone's).
  Future<void> write(String language) async {
    try {
      await _channel.invokeMethod<void>('set', language == 'system' ? '' : language);
    } on MissingPluginException {
      // no such setting here
    } on PlatformException {
      // the system refused: the app's own setting still holds
    }
  }
}
