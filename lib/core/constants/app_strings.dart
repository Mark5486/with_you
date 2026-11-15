abstract final class AppStrings {
  static const String appName = 'عين';
  static const String appTagline = 'عيونك على العالم المكتوب';


  static const String cameraPermissionTitle = 'نحتاج الوصول إلى الكاميرا';
  static const String cameraPermissionMessage =
      'يستخدم عين الكاميرا لقراءة النصوص من حولك، ولا يتم حفظ أي صور على الإطلاق';
  static const String openSettings = 'الذهاب إلى إعدادات التطبيق';
  static const String cameraInitializing = 'جاري تشغيل الكاميرا...';


  static const String recognizing = 'جاري التعرف على النص...';
  static const String recognitionTimedOut = 'طالت عملية قراءة النص — حاول تاني';
  static const String arabicVoiceUnavailable =
      'مفيش صوت عربي متوفر على جهازك — نزّل صوت عربي من إعدادات جهازك أولاً';
  static const String englishVoiceUnavailable =
      'مفيش صوت إنجليزي متوفر على جهازك — نزّل صوت إنجليزي من إعدادات جهازك أولاً';


  static const String capture = 'التقاط';
  static const String torchOn = 'تشغيل الفلاش';
  static const String torchOff = 'إيقاف الفلاش';
  static const String holdSteady = 'اثبت على النص حتى تكتمل القراءة';
  static const String newReading = 'قراءة جديدة';


  static const String reader = 'القراءة';
  static const String languageArabic = 'عربي';
  static const String languageEnglish = 'إنجليزي';
  static const String languageMixed = 'مختلط';


  static const String pauseSpeaking = 'إيقاف مؤقت';
  static const String resumeSpeaking = 'استئناف';
  static const String stopSpeaking = 'إيقاف';
  static const String repeatReading = 'إعادة القراءة من البداية';
  static const String speechRate = 'سرعة القراءة';
  static const String speechPitch = 'نبرة الصوت';


  static const String history = 'سجل القراءات';
  static const String settings = 'الإعدادات';
  static const String saveReading = 'حفظ في السجل';


  static const String readForMe = 'اقرألي';
  static const String readForMeHint = 'افتح الكاميرا واقرأ ما أمامك بصوت عالٍ';
  static const String lastReading = 'آخر قراءة';
  static const String today = 'اليوم';
  static const String words = 'كلمة';
  static const String homeFirstTimeHint =
      'وجه الكاميرا لأي ورقة أو نص واضغط اقرألي';
  static const String homeReadyHintOffline = 'جاهز دائمًا — شغال من غير إنترنت';
  static const String homeReadyHintFirstRun =
      'شغال من غير نت — أول تشغيل بس بياخد ملفات القراءة';
  static const String quickActions = 'إجراءات سريعة';
  static const String retry = 'إعادة المحاولة';


  static const String onboardingWelcomeTitle = 'أهلاً بك في عين';
  static const String onboardingWelcomeMessage =
      'تطبيق بيقرا لك أي نص قدامك بصوت عالٍ — ورقة، علبة دوا، أو فاتورة';
  static const String onboardingHowToUseTitle = 'إزاي تستخدمه؟';
  static const String onboardingHowToUseMessage =
      'اضغط زرار اقرألي الكبير، ووجه الكاميرا للنص، وهتسمعه بصوت واضح';
  static const String onboardingPermissionTitle = 'محتاجين الكاميرا';
  static const String onboardingPermissionMessage =
      'عشان نقرا النص محتاجين نشوفه — وصورك عمرها ما بتتخزن ولا بتتبعت لأي حد';
  static const String onboardingNext = 'التالي';
  static const String onboardingStart = 'يلا نبدأ';
  static const String onboardingReplay = 'اسمع الشرح تاني';
  static const String onboardingSkip = 'تخطي';


  static const String historyEmptyTitle = 'مفيش قراءات لسه';
  static const String historyEmptyMessage =
      'كل ورقة هتقراها وتحفظها هتلاقيها هنا';


  static const String settingsSpeechSection = 'الصوت والقراءة';
  static const String settingsPreview = 'اسمع مثال على الصوت';
  static const String settingsPreviewSpeechText =
      'ده مثال على صوت عين بالسرعة والنبرة اللي اخترتها';


  static const String pageNotFound = 'الصفحة غير موجودة';




  static String readingMeta(String languageLabel, int wordCount) =>
      '$languageLabel • $wordCount $words';


  static String onboardingStepLabel(int current, int total) =>
      'صفحة $current من $total';


  static String speechRateSemanticLabel(double value) =>
      'سرعة القراءة، القيمة الحالية ${value.toStringAsFixed(1)} من 1.5';


  static String speechPitchSemanticLabel(double value) =>
      'نبرة الصوت، القيمة الحالية ${value.toStringAsFixed(1)} من 1.5';
}
