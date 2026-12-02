import 'package:flutter/widgets.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

const Locale defaultAppLocale = Locale('ar');

Locale resolveAppLocale(Locale? deviceLocale) {
  if (deviceLocale != null) {
    for (final locale in AppLocalizations.supportedLocales) {
      if (locale.languageCode == deviceLocale.languageCode) return locale;
    }
  }

  return defaultAppLocale;
}

AppLocalizations localizationsForCode(String? languageCode) {
  return lookupAppLocalizations(
    languageCode == 'en' ? const Locale('en') : defaultAppLocale,
  );
}
