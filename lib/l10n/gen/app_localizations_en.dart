// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'With You';

  @override
  String get appTagline => 'Your eyes on the written world';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get today => 'Today';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get cameraPermissionTitle => 'We need camera access';

  @override
  String get cameraPermissionMessage =>
      'With You uses the camera to read text around you. No photos are ever saved.';

  @override
  String get openSettings => 'Open app settings';

  @override
  String get cameraInitializing => 'Starting the camera...';

  @override
  String get recognizing => 'Recognizing text...';

  @override
  String get recognitionTimedOut => 'Reading took too long — try again';

  @override
  String get arabicVoiceUnavailable =>
      'No Arabic voice on your device — install one from your device settings first';

  @override
  String get englishVoiceUnavailable =>
      'No English voice on your device — install one from your device settings first';

  @override
  String get capture => 'Capture';

  @override
  String get pickImage => 'Choose a photo from your device';

  @override
  String get torchOn => 'Turn flash on';

  @override
  String get torchOff => 'Turn flash off';

  @override
  String get holdSteady => 'Hold steady on the text until reading finishes';

  @override
  String get newReading => 'New reading';

  @override
  String get reader => 'Reader';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMixed => 'Mixed';

  @override
  String get playSpeaking => 'Play';

  @override
  String get pauseSpeaking => 'Pause';

  @override
  String get resumeSpeaking => 'Resume';

  @override
  String get stopSpeaking => 'Stop';

  @override
  String get repeatReading => 'Read again from the start';

  @override
  String get speechRate => 'Speech rate';

  @override
  String get speechPitch => 'Speech pitch';

  @override
  String get saveReading => 'Save to history';

  @override
  String get speechFailed => 'Could not start the voice — try again';

  @override
  String get copyText => 'Copy text';

  @override
  String get copiedToClipboard => 'Text copied';

  @override
  String get editText => 'Fix text';

  @override
  String get editTextTitle => 'Fix the text before reading';

  @override
  String get editTextHint => 'Correct any word the scanner got wrong';

  @override
  String get saveAndRead => 'Save and read';

  @override
  String get readForMe => 'Read for me';

  @override
  String get readForMeHint =>
      'Open the camera and hear what is in front of you out loud';

  @override
  String get lastReading => 'Last reading';

  @override
  String get homeFirstTimeHint =>
      'Point the camera at any paper or text and tap Read for me';

  @override
  String get homeReadyHintOffline => 'Always ready — works without internet';

  @override
  String get homeReadyHintFirstRun =>
      'Works offline — only the first run downloads reading files';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get readPastedText => 'Read text you type';

  @override
  String get pastedTextTitle => 'Read text you type';

  @override
  String get pastedTextHint => 'Type or paste any text here...';

  @override
  String get pastedTextEmpty => 'Write some text first';

  @override
  String get startReading => 'Start reading';

  @override
  String get onboardingWelcomeTitle => 'Welcome to With You';

  @override
  String get onboardingWelcomeMessage =>
      'An app that reads any text in front of you out loud — a paper, a medicine box, or a receipt';

  @override
  String get onboardingHowToUseTitle => 'How do I use it?';

  @override
  String get onboardingHowToUseMessage =>
      'Tap the big Read for me button, point the camera at the text, and you will hear it clearly';

  @override
  String get onboardingPermissionTitle => 'We need the camera';

  @override
  String get onboardingPermissionMessage =>
      'To read text we need to see it — your photos are never stored or sent to anyone';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Let\'s start';

  @override
  String get onboardingReplay => 'Hear that again';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingSaveFailed => 'Could not save your progress — try again';

  @override
  String get history => 'Reading history';

  @override
  String get historyEmptyTitle => 'No readings yet';

  @override
  String get historyEmptyMessage =>
      'Every paper you read and save will show up here';

  @override
  String get searchHistory => 'Search history';

  @override
  String get noSearchResults => 'No results for your search';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get undo => 'Undo';

  @override
  String get readingDeleted => 'Reading deleted';

  @override
  String get exportHistory => 'Copy the whole history as one text';

  @override
  String get historyExportTitle => 'With You reading history';

  @override
  String get settings => 'Settings';

  @override
  String get settingsSpeechSection => 'Voice and reading';

  @override
  String get settingsPreview => 'Hear a voice sample';

  @override
  String get settingsPreviewSpeechText =>
      'This is a sample of the With You voice at the rate and pitch you picked';

  @override
  String get arabicVoiceMissingTitle => 'Arabic voice not downloaded';

  @override
  String get arabicVoiceMissingMessage =>
      'To hear Arabic offline, download the Arabic voice from your device settings: Languages & input → Text-to-speech output → install the Arabic voice data, then come back.';

  @override
  String get settingsDisplaySection => 'Display and clarity';

  @override
  String get appLanguage => 'App language';

  @override
  String get languageSystem => 'Automatic (follows device)';

  @override
  String get largeFont => 'Larger font';

  @override
  String get highContrast => 'Higher contrast';

  @override
  String get highlightColor => 'Word highlight color';

  @override
  String get cameraFailed => 'Could not start the camera';

  @override
  String get cameraPermissionDenied => 'Camera access was not granted';

  @override
  String get recognitionFailed => 'Something went wrong while reading the text';

  @override
  String get noTextFound =>
      'I could not find clear text, try moving closer to the paper';

  @override
  String get networkFailed => 'No internet connection';

  @override
  String get storageFailed => 'Something went wrong with local storage';

  @override
  String get readingNotFound => 'That reading is no longer in your history';

  @override
  String get invalidReadingId => 'That reading id is not valid';

  @override
  String get emptyReading => 'An empty reading cannot be saved';

  @override
  String get unexpectedError => 'Something unexpected went wrong';

  @override
  String wordCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String readingMeta(String languageLabel, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$languageLabel • $_temp0';
  }

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String speechRateSemanticLabel(String value) {
    return 'Speech rate, currently $value out of 1.5';
  }

  @override
  String speechPitchSemanticLabel(String value) {
    return 'Speech pitch, currently $value out of 1.5';
  }
}
