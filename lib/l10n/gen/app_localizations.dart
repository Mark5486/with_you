import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'With You'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your eyes on the written world'**
  String get appTagline;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @cameraPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'We need camera access'**
  String get cameraPermissionTitle;

  /// No description provided for @cameraPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'With You uses the camera to read text around you. No photos are ever saved.'**
  String get cameraPermissionMessage;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get openSettings;

  /// No description provided for @cameraInitializing.
  ///
  /// In en, this message translates to:
  /// **'Starting the camera...'**
  String get cameraInitializing;

  /// No description provided for @recognizing.
  ///
  /// In en, this message translates to:
  /// **'Recognizing text...'**
  String get recognizing;

  /// No description provided for @recognitionTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Reading took too long — try again'**
  String get recognitionTimedOut;

  /// No description provided for @arabicVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No Arabic voice on your device — install one from your device settings first'**
  String get arabicVoiceUnavailable;

  /// No description provided for @englishVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No English voice on your device — install one from your device settings first'**
  String get englishVoiceUnavailable;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capture;

  /// No description provided for @pickImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo from your device'**
  String get pickImage;

  /// No description provided for @torchOn.
  ///
  /// In en, this message translates to:
  /// **'Turn flash on'**
  String get torchOn;

  /// No description provided for @torchOff.
  ///
  /// In en, this message translates to:
  /// **'Turn flash off'**
  String get torchOff;

  /// No description provided for @holdSteady.
  ///
  /// In en, this message translates to:
  /// **'Hold steady on the text until reading finishes'**
  String get holdSteady;

  /// No description provided for @newReading.
  ///
  /// In en, this message translates to:
  /// **'New reading'**
  String get newReading;

  /// No description provided for @reader.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get reader;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get languageMixed;

  /// No description provided for @playSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playSpeaking;

  /// No description provided for @pauseSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseSpeaking;

  /// No description provided for @resumeSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeSpeaking;

  /// No description provided for @stopSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopSpeaking;

  /// No description provided for @repeatReading.
  ///
  /// In en, this message translates to:
  /// **'Read again from the start'**
  String get repeatReading;

  /// No description provided for @speechRate.
  ///
  /// In en, this message translates to:
  /// **'Speech rate'**
  String get speechRate;

  /// No description provided for @speechPitch.
  ///
  /// In en, this message translates to:
  /// **'Speech pitch'**
  String get speechPitch;

  /// No description provided for @saveReading.
  ///
  /// In en, this message translates to:
  /// **'Save to history'**
  String get saveReading;

  /// No description provided for @speechFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the voice — try again'**
  String get speechFailed;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Text copied'**
  String get copiedToClipboard;

  /// No description provided for @editText.
  ///
  /// In en, this message translates to:
  /// **'Fix text'**
  String get editText;

  /// No description provided for @editTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Fix the text before reading'**
  String get editTextTitle;

  /// No description provided for @editTextHint.
  ///
  /// In en, this message translates to:
  /// **'Correct any word the scanner got wrong'**
  String get editTextHint;

  /// No description provided for @saveAndRead.
  ///
  /// In en, this message translates to:
  /// **'Save and read'**
  String get saveAndRead;

  /// No description provided for @readForMe.
  ///
  /// In en, this message translates to:
  /// **'Read for me'**
  String get readForMe;

  /// No description provided for @readForMeHint.
  ///
  /// In en, this message translates to:
  /// **'Open the camera and hear what is in front of you out loud'**
  String get readForMeHint;

  /// No description provided for @lastReading.
  ///
  /// In en, this message translates to:
  /// **'Last reading'**
  String get lastReading;

  /// No description provided for @homeFirstTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at any paper or text and tap Read for me'**
  String get homeFirstTimeHint;

  /// No description provided for @homeReadyHintOffline.
  ///
  /// In en, this message translates to:
  /// **'Always ready — works without internet'**
  String get homeReadyHintOffline;

  /// No description provided for @homeReadyHintFirstRun.
  ///
  /// In en, this message translates to:
  /// **'Works offline — only the first run downloads reading files'**
  String get homeReadyHintFirstRun;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @readPastedText.
  ///
  /// In en, this message translates to:
  /// **'Read text you type'**
  String get readPastedText;

  /// No description provided for @pastedTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Read text you type'**
  String get pastedTextTitle;

  /// No description provided for @pastedTextHint.
  ///
  /// In en, this message translates to:
  /// **'Type or paste any text here...'**
  String get pastedTextHint;

  /// No description provided for @pastedTextEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write some text first'**
  String get pastedTextEmpty;

  /// No description provided for @startReading.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get startReading;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to With You'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'An app that reads any text in front of you out loud — a paper, a medicine box, or a receipt'**
  String get onboardingWelcomeMessage;

  /// No description provided for @onboardingHowToUseTitle.
  ///
  /// In en, this message translates to:
  /// **'How do I use it?'**
  String get onboardingHowToUseTitle;

  /// No description provided for @onboardingHowToUseMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the big Read for me button, point the camera at the text, and you will hear it clearly'**
  String get onboardingHowToUseMessage;

  /// No description provided for @onboardingPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'We need the camera'**
  String get onboardingPermissionTitle;

  /// No description provided for @onboardingPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'To read text we need to see it — your photos are never stored or sent to anyone'**
  String get onboardingPermissionMessage;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start'**
  String get onboardingStart;

  /// No description provided for @onboardingReplay.
  ///
  /// In en, this message translates to:
  /// **'Hear that again'**
  String get onboardingReplay;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your progress — try again'**
  String get onboardingSaveFailed;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'Reading history'**
  String get history;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No readings yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Every paper you read and save will show up here'**
  String get historyEmptyMessage;

  /// No description provided for @searchHistory.
  ///
  /// In en, this message translates to:
  /// **'Search history'**
  String get searchHistory;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results for your search'**
  String get noSearchResults;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @readingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Reading deleted'**
  String get readingDeleted;

  /// No description provided for @exportHistory.
  ///
  /// In en, this message translates to:
  /// **'Copy the whole history as one text'**
  String get exportHistory;

  /// No description provided for @historyExportTitle.
  ///
  /// In en, this message translates to:
  /// **'With You reading history'**
  String get historyExportTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsSpeechSection.
  ///
  /// In en, this message translates to:
  /// **'Voice and reading'**
  String get settingsSpeechSection;

  /// No description provided for @settingsPreview.
  ///
  /// In en, this message translates to:
  /// **'Hear a voice sample'**
  String get settingsPreview;

  /// No description provided for @settingsPreviewSpeechText.
  ///
  /// In en, this message translates to:
  /// **'This is a sample of the With You voice at the rate and pitch you picked'**
  String get settingsPreviewSpeechText;

  /// No description provided for @arabicVoiceMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Arabic voice not downloaded'**
  String get arabicVoiceMissingTitle;

  /// No description provided for @arabicVoiceMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'To hear Arabic offline, download the Arabic voice from your device settings: Languages & input → Text-to-speech output → install the Arabic voice data, then come back.'**
  String get arabicVoiceMissingMessage;

  /// No description provided for @settingsDisplaySection.
  ///
  /// In en, this message translates to:
  /// **'Display and clarity'**
  String get settingsDisplaySection;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic (follows device)'**
  String get languageSystem;

  /// No description provided for @largeFont.
  ///
  /// In en, this message translates to:
  /// **'Larger font'**
  String get largeFont;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'Higher contrast'**
  String get highContrast;

  /// No description provided for @highlightColor.
  ///
  /// In en, this message translates to:
  /// **'Word highlight color'**
  String get highlightColor;

  /// No description provided for @cameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the camera'**
  String get cameraFailed;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access was not granted'**
  String get cameraPermissionDenied;

  /// No description provided for @recognitionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading the text'**
  String get recognitionFailed;

  /// No description provided for @noTextFound.
  ///
  /// In en, this message translates to:
  /// **'I could not find clear text, try moving closer to the paper'**
  String get noTextFound;

  /// No description provided for @networkFailed.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get networkFailed;

  /// No description provided for @storageFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with local storage'**
  String get storageFailed;

  /// No description provided for @readingNotFound.
  ///
  /// In en, this message translates to:
  /// **'That reading is no longer in your history'**
  String get readingNotFound;

  /// No description provided for @invalidReadingId.
  ///
  /// In en, this message translates to:
  /// **'That reading id is not valid'**
  String get invalidReadingId;

  /// No description provided for @emptyReading.
  ///
  /// In en, this message translates to:
  /// **'An empty reading cannot be saved'**
  String get emptyReading;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected went wrong'**
  String get unexpectedError;

  /// No description provided for @wordCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String wordCountLabel(int count);

  /// No description provided for @readingMeta.
  ///
  /// In en, this message translates to:
  /// **'{languageLabel} • {count, plural, =1{1 word} other{{count} words}}'**
  String readingMeta(String languageLabel, int count);

  /// No description provided for @onboardingStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepLabel(int current, int total);

  /// No description provided for @speechRateSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Speech rate, currently {value} out of 1.5'**
  String speechRateSemanticLabel(String value);

  /// No description provided for @speechPitchSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Speech pitch, currently {value} out of 1.5'**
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
  // Lookup logic when only language code is specified.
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
