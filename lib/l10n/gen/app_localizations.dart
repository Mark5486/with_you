import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  String get appName;

  String get appTagline;

  String get retry;

  String get cancel;

  String get today;

  String get pageNotFound;

  String get cameraPermissionTitle;

  String get cameraPermissionMessage;

  String get openSettings;

  String get cameraInitializing;

  String get recognizing;

  String get recognitionTimedOut;

  String get arabicVoiceUnavailable;

  String get englishVoiceUnavailable;

  String get capture;

  String get pickImage;

  String get torchOn;

  String get torchOff;

  String get holdSteady;

  String get newReading;

  String get reader;

  String get languageArabic;

  String get languageEnglish;

  String get languageMixed;

  String get playSpeaking;

  String get pauseSpeaking;

  String get resumeSpeaking;

  String get stopSpeaking;

  String get repeatReading;

  String get speechRate;

  String get speechPitch;

  String get saveReading;

  String get speechFailed;

  String get copyText;

  String get copiedToClipboard;

  String get editText;

  String get editTextTitle;

  String get editTextHint;

  String get saveAndRead;

  String get readForMe;

  String get readForMeHint;

  String get lastReading;

  String get homeFirstTimeHint;

  String get homeReadyHintOffline;

  String get homeReadyHintFirstRun;

  String get quickActions;

  String get readPastedText;

  String get pastedTextTitle;

  String get pastedTextHint;

  String get pastedTextEmpty;

  String get startReading;

  String get onboardingWelcomeTitle;

  String get onboardingWelcomeMessage;

  String get onboardingHowToUseTitle;

  String get onboardingHowToUseMessage;

  String get onboardingPermissionTitle;

  String get onboardingPermissionMessage;

  String get onboardingNext;

  String get onboardingStart;

  String get onboardingReplay;

  String get onboardingSkip;

  String get onboardingSaveFailed;

  String get history;

  String get historyEmptyTitle;

  String get historyEmptyMessage;

  String get searchHistory;

  String get noSearchResults;

  String get pin;

  String get unpin;

  String get undo;

  String get readingDeleted;

  String get exportHistory;

  String get historyExportTitle;

  String get settings;

  String get settingsSpeechSection;

  String get settingsPreview;

  String get settingsPreviewSpeechText;

  String get arabicVoiceMissingTitle;

  String get arabicVoiceMissingMessage;

  String get settingsDisplaySection;

  String get appLanguage;

  String get languageSystem;

  String get largeFont;

  String get highContrast;

  String get highlightColor;

  String get cameraFailed;

  String get cameraPermissionDenied;

  String get recognitionFailed;

  String get noTextFound;

  String get networkFailed;

  String get storageFailed;

  String get readingNotFound;

  String get invalidReadingId;

  String get emptyReading;

  String get unexpectedError;

  String wordCountLabel(int count);

  String readingMeta(String languageLabel, int count);

  String onboardingStepLabel(int current, int total);

  String speechRateSemanticLabel(String value);

  String speechPitchSemanticLabel(String value);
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
