// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'رعاية النبات';

  @override
  String get appSubtitle => 'لوحة تحكم خضراء';

  @override
  String get addNewPlant => 'إضافة نبات جديد';

  @override
  String get savePlant => 'حفظ النبات';

  @override
  String failedToSavePlant(String error) {
    return 'فشل حفظ النبات: $error';
  }

  @override
  String get welcome => 'مرحبا بك';

  @override
  String get plantDetails => 'تفاصيل النبات';

  @override
  String get plantNotFound => 'النبات غير موجود';

  @override
  String get tabCareInfo => 'معلومات الرعاية';

  @override
  String get tabSchedule => 'الجدول';

  @override
  String get removePlant => 'إزالة النبات';

  @override
  String removePlantConfirm(String name) {
    return 'هل تريد إزالة \"$name\" من حديقتك؟';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get remove => 'إزالة';

  @override
  String get undo => 'تراجع';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get skip => 'تخطي';

  @override
  String get next => 'التالي';

  @override
  String get myPlants => 'نباتاتي';

  @override
  String get plantCare => 'رعاية النبات';

  @override
  String heroBannerUrgent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نباتات تحتاج',
      one: 'نبات يحتاج',
    );
    return '$count $_temp0 انتباهاً';
  }

  @override
  String get heroBannerAllGood => 'جميع النباتات بخير';

  @override
  String get heroBannerHeading => 'ملاذك الأخضر';

  @override
  String urgentBannerTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نباتات تحتاج',
      one: 'نبات يحتاج',
    );
    return '$count $_temp0 رعاية';
  }

  @override
  String get urgentBannerSubtitle => 'اضغط على بطاقة نبات لاتخاذ إجراء';

  @override
  String get statTotal => 'الإجمالي';

  @override
  String get statHealthy => 'صحي';

  @override
  String get statWater => 'ماء';

  @override
  String get statFeed => 'غذاء';

  @override
  String get statTotalDesc => 'مجموعة نباتاتك';

  @override
  String statTotalDetailHealthy(int count) {
    return '$count نباتات سليمة';
  }

  @override
  String statTotalDetailWater(int count) {
    return '$count تحتاج ماء';
  }

  @override
  String statTotalDetailFood(int count) {
    return '$count تحتاج غذاء';
  }

  @override
  String statHealthyDesc(String p) {
    return '$p% من نباتاتك مزدهرة';
  }

  @override
  String get statHealthyDetail => 'عمل رائع! استمر في العناية!';

  @override
  String statWaterDesc(String p) {
    return '$p% من النباتات تحتاج ماء';
  }

  @override
  String get statWaterDetailTap => 'اضغط على النباتات لسقيها';

  @override
  String get statWaterDetailConsider => 'فكر في الري الآن';

  @override
  String statFeedDesc(String p) {
    return '$p% من النباتات تحتاج سماد';
  }

  @override
  String get statFeedDetailWeakened => 'أطعم النباتات الضعيفة';

  @override
  String get statFeedDetailFollow => 'اتبع تعليمات التغذية لكل نبات';

  @override
  String get noPlantsYet => 'لا نباتات بعد';

  @override
  String get noPlantsDesc =>
      'أضف نباتك الأول وابدأ في تتبع جدول رعايته مع تذكيرات في أيام الرعاية المستحقة.';

  @override
  String get noPlantsHint => 'اضغط على \"إضافة نبات\" للبدء';

  @override
  String get addPlant => 'إضافة نبات';

  @override
  String get unknownSpecies => 'نوع غير معروف';

  @override
  String get healthThriving => 'مزدهر';

  @override
  String get healthNeedsCare => 'يحتاج رعاية';

  @override
  String get healthUrgent => 'عاجل!';

  @override
  String get waterNow => 'اسقِ الآن';

  @override
  String get waterOk => 'تمّ السقي';

  @override
  String get feedNow => 'أطعِم الآن';

  @override
  String get feedOk => 'تمّ الإطعام';

  @override
  String get sectionPlantIdentity => 'هوية النبات';

  @override
  String get labelPlantName => 'اسم النبات';

  @override
  String get hintPlantName => 'مثال: فيدل ليف';

  @override
  String get labelSpecies => 'النوع (اختياري)';

  @override
  String get hintSpecies => 'مثال: مونستيرا ديليسيوسا';

  @override
  String get validatorEnterName => 'الرجاء إدخال اسم';

  @override
  String get sectionCareSchedule => 'جدول الرعاية';

  @override
  String get labelWaterEvery => 'اسقِ كل';

  @override
  String get labelFeedEvery => 'أطعِم كل';

  @override
  String get suffixDays => 'أيام';

  @override
  String get suffixWeeks => 'أسابيع';

  @override
  String get switchToDays => 'أيام';

  @override
  String get switchToWeeks => 'أسابيع';

  @override
  String get commonCareTips => 'نصائح الرعاية الشائعة';

  @override
  String get tipWater =>
      'الري: كل 2-3 أسابيع للنباتات العصارية، وكل 5-7 أيام للنباتات الاستوائية.';

  @override
  String get tipFeed => 'التغذية: 7-14 يوماً في موسم النمو، نادرة في الشتاء.';

  @override
  String get validatorRequired => 'مطلوب';

  @override
  String get validatorMustBePositive => 'يجب أن يكون > 0';

  @override
  String get sectionReminders => 'التذكيرات';

  @override
  String get labelWateringReminder => 'تذكير السقي';

  @override
  String get labelFeedingReminder => 'تذكير الإطعام';

  @override
  String get remindersDisabled => 'التذكيرات معطلة لهذا النبات.';

  @override
  String get careCardWatering => 'الري';

  @override
  String get careCardFeeding => 'التغذية';

  @override
  String get careCardWatered => 'تمّ الري';

  @override
  String get careCardFed => 'تمّ الإطعام';

  @override
  String get careCardWaterNow => 'اسقِ الآن!';

  @override
  String get careCardFeedNow => 'أطعِم الآن!';

  @override
  String lastWatered(String time) {
    return 'آخر ري $time';
  }

  @override
  String lastFed(String time) {
    return 'آخر إطعام $time';
  }

  @override
  String everyNDays(int n) {
    return 'كل $nي';
  }

  @override
  String everyNWeeks(int n) {
    return 'كل $nأ';
  }

  @override
  String scheduleEveryNWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'أسابيع',
      one: 'أسبوع',
    );
    return 'كل $n $_temp0';
  }

  @override
  String get justNow => 'الآن';

  @override
  String hoursAgo(int h) {
    return 'منذ $h ساعة';
  }

  @override
  String daysAgo(int d) {
    return 'منذ $d يوم';
  }

  @override
  String get careTipsHeading => 'نصائح الرعاية';

  @override
  String get tipSunlight => 'تأكد من الحصول على ضوء غير مباشر كافٍ كل يوم.';

  @override
  String get tipTemperature =>
      'حافظ على درجة حرارة ثابتة — تجنب التيارات الباردة والحرارة المباشرة.';

  @override
  String get tipPests =>
      'افحص النبات بانتظام وامسح الأوراق لتحسين التمثيل الضوئي.';

  @override
  String tipWaterInterval(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'أيام',
      one: 'يوم',
    );
    return 'اسقِ كل $n $_temp0 للحصول على أفضل النتائج.';
  }

  @override
  String tipFeedInterval(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'أيام',
      one: 'يوم',
    );
    return 'أطعِم كل $n $_temp0 ليستمر في النمو.';
  }

  @override
  String get scheduleCardIntervals => 'فترات الرعاية';

  @override
  String get scheduleCardReminders => 'أوقات التذكير';

  @override
  String get scheduleCardUpcoming => 'المواعيد القادمة';

  @override
  String get scheduleWatering => 'الري';

  @override
  String get scheduleFeeding => 'التغذية';

  @override
  String get scheduleWaterReminder => 'تذكير الري';

  @override
  String get scheduleFeedReminder => 'تذكير الإطعام';

  @override
  String get scheduleNextWatering => 'الري القادم';

  @override
  String get scheduleNextFeeding => 'الإطعام القادم';

  @override
  String scheduleEveryNDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'أيام',
      one: 'يوم',
    );
    return 'كل $n $_temp0';
  }

  @override
  String get overdue => 'متأخر!';

  @override
  String get healthThriving2 => 'مزدهر';

  @override
  String get healthNeedsCare2 => 'يحتاج رعاية';

  @override
  String get healthUrgent2 => 'عاجل!';

  @override
  String get remindersOn => 'التذكيرات مفعّلة';

  @override
  String get remindersOff => 'معطّلة';

  @override
  String get actionWatered => 'تمّ الري!';

  @override
  String get actionFed => 'تمّ الإطعام!';

  @override
  String snackWatered(String name) {
    return 'تمّ سقي $name!';
  }

  @override
  String snackFed(String name) {
    return 'تمّ إطعام $name!';
  }

  @override
  String get pushReminders => 'تذكيرات فورية';

  @override
  String get notificationsActive =>
      'تصلك التذكيرات فقط في أيام الرعاية المستحقة';

  @override
  String get tapToEnableNotifications => 'اضغط لتفعيل الإشعارات';

  @override
  String snackRemindersOn(String name) {
    return 'تمّ تشغيل التذكيرات لـ $name';
  }

  @override
  String snackRemindersOff(String name) {
    return 'تمّ إيقاف التذكيرات لـ $name';
  }

  @override
  String get editCareSchedule => 'تعديل جدول الرعاية';

  @override
  String get labelWateringInterval => 'فترة الري';

  @override
  String get labelFeedingInterval => 'فترة الإطعام';

  @override
  String get labelWateringTime => 'وقت الري';

  @override
  String get labelFeedingTime => 'وقت الإطعام';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get notifDialogTitle => 'ابقَ على اطلاع\nبرعاية نباتاتك!';

  @override
  String get notifDialogBody =>
      'فعّل الإشعارات حتى نذكّرك عندما تحتاج نباتاتك إلى الري أو التسميد.';

  @override
  String get allowNotifications => 'السماح بالإشعارات';

  @override
  String get maybeLater => 'ربما لاحقاً';

  @override
  String get pillWater => 'ماء';

  @override
  String get pillFeed => 'غذاء';

  @override
  String get pillLight => 'ضوء';

  @override
  String get onboardingWelcomeTitle => 'أنشئ غابتك\nالحضرية';

  @override
  String get onboardingWelcomeBody =>
      'نهج حديث للحفاظ على نباتاتك حية ومزدهرة.';

  @override
  String get onboardingInfoTitle1 => 'لا تفوّت قطرة';

  @override
  String get onboardingInfoBody1 =>
      'اضبط تذكيرات مخصصة للري والتسميد وإعادة الزراعة. نباتاتك ستشكرك.';

  @override
  String get onboardingInfoTitle2 => 'خصوصية البيانات';

  @override
  String get onboardingInfoBody2 =>
      'تُخزن بياناتك على جهازك.\nيتيح لك التتبع عالي الأداء الاستفادة القصوى من نباتاتك.';

  @override
  String get onboardingStartBody =>
      'استمتع بفوائد النهج الحديث للحفاظ على نباتاتك حية ومزدهرة مع رعاية النبات.';

  @override
  String get onboardingStartCta => 'هل أنت مستعد لبدء رحلتك؟';

  @override
  String notifWaterTitle(String name) {
    return 'اسقِ $name';
  }

  @override
  String notifFeedTitle(String name) {
    return 'أطعِم $name';
  }

  @override
  String notifWaterBody(String name) {
    return '$name يحتاج إلى الماء الآن.';
  }

  @override
  String notifFeedBody(String name) {
    return '$name جاهز للحصول على الغذاء.';
  }

  @override
  String get notifActionMarkDone => 'تم الإنجاز';

  @override
  String get tourSettingsTitle => 'الإعدادات';

  @override
  String get tourSettingsDesc =>
      'اضغط هنا لفتح الإعدادات وتخصيص المظهر واللغة والمزيد.';

  @override
  String get tourBannerTitle => 'ملاذك الأخضر';

  @override
  String get tourBannerDesc => 'نظرة سريعة على الحالة العامة لحديقتك.';

  @override
  String get tourStatsTitle => 'إحصائيات حية';

  @override
  String get tourStatsDesc =>
      'تابع إجمالي نباتاتك وعدد الأصحاء واحتياجات الري والتغذية.';

  @override
  String get tourSectionTitle => 'نباتاتي';

  @override
  String get tourSectionDesc => 'استعرض القائمة الكاملة لجميع نباتاتك المسجلة.';

  @override
  String get tourEmptyTitle => 'الحديقة فارغة';

  @override
  String get tourEmptyDesc =>
      'لا نباتات بعد! أضف نباتك الأول لبدء جدول الرعاية.';

  @override
  String get tourFabTitle => 'إضافة نبات';

  @override
  String get tourFabDesc => 'اضغط هنا لتسجيل نبات جديد وإعداد تذكيرات رعايته.';

  @override
  String get settings => 'الإعدادات';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get privacyPolicyLastUpdated => 'آخر تحديث: ديسمبر 2026';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsAbout => 'حول';

  @override
  String get settingsVersion => 'الإصدار 1.1.1';

  @override
  String get settingsWidget => 'عنصر شاشة البداية';

  @override
  String get settingsWidgetDesc =>
      'أنشئ عنصراً على شاشة البداية لرؤية إحصائيات نباتاتك بسرعة';

  @override
  String get createWidget => 'إنشاء عنصر';

  @override
  String get widgetCreatedSuccess => 'أكّد على الشاشة الرئيسية لإضافة العنصر.';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get privacySection1Title => '1. المعلومات التي نجمعها';

  @override
  String get privacySection1Body =>
      'تطبيق Plant Care لا يجمع أو يخزن أو ينقل أي بيانات شخصية إلى خوادم خارجية. جميع المعلومات التي تقدمها — بما في ذلك أسماء النباتات وأنواعها وجداول الرعاية وتفضيلات التذكير وسجل الرعاية والصور — تُخزن على جهازك باستخدام التخزين المحلي (Hive).\n\nنحن لا نستخدم أدوات تحليلات أو تقارير الأعطال أو أي خدمات طرف ثالث تجمع معلومات تعريف شخصية.';

  @override
  String get privacySection2Title => '2. الإشعارات';

  @override
  String get privacySection2Body =>
      'إذا منحت الإذن، يستخدم Plant Care الإشعارات المحلية لتذكيرك بمواعيد الري والتغذية. لا يتم إرسال أي بيانات إشعارات إلى خوادم خارجية. جميع جداول الإشعارات تتم بالكامل على جهازك.\n\nيمكنك إلغاء إذن الإشعارات في أي وقت من إعدادات جهازك أو من داخل التطبيق.';

  @override
  String get privacySection3Title => '3. تخزين البيانات وأمنها';

  @override
  String get privacySection3Body =>
      'بياناتك مخزنة محلياً باستخدام Hive، وهي قاعدة بيانات محلية خفيفة، وتُحفظ الصور في مساحة التخزين الخاصة بالتطبيق. نحن لا نتلقى بياناتك أبداً. لا تغادر بياناتك جهازك إلا إذا شاركت بنفسك ملف نسخة احتياطية أو ورقة إجازة، أو عبر النسخ الاحتياطي الخاص بنظام Android: إذا كان النسخ الاحتياطي مفعّلاً في إعدادات هاتفك، فقد يضمّن Android بيانات هذا التطبيق في نسختك الاحتياطية على Google. يحتوي ملف النسخة الاحتياطية على نباتاتك وصورك وهو غير مشفر، لذا شاركه فقط مع جهات تثق بها. ولأننا لا نحتفظ بأي من بياناتك، فلا يوجد خطر اختراق للبيانات من جهتنا.\n\nإذا قمت بإلغاء تثبيت التطبيق، سيتم حذف البيانات المخزنة على جهازك.';

  @override
  String get privacySection4Title => '4. خدمات الطرف الثالث';

  @override
  String get privacySection4Body =>
      'هذا التطبيق لا يدمج أي خدمات تحليلات أو إعلانات أو تتبع من طرف ثالث. يستخدم التطبيق الحزم التالية فقط للوظائف المحلية:\n  • Hive — قاعدة بيانات محلية\n  • Awesome Notifications — جدولة الإشعارات المحلية\n  • Provider — إدارة حالة التطبيق\n  • Image Picker — إضافة الصور التي تختارها أو تلتقطها\n  • Share Plus — مشاركة الملفات والقوائم عندما تطلب ذلك\n  • File Picker — فتح ملف النسخة الاحتياطية الذي تختاره\n\nلا تقوم أي من هذه الحزم بنقل بياناتك خارجياً.';

  @override
  String get privacySection5Title => '5. خصوصية الأطفال';

  @override
  String get privacySection5Body =>
      'Plant Care آمن لجميع الأعمار. نحن لا نجمع أي معلومات شخصية من أي شخص، بما في ذلك الأطفال دون سن 13. جميع البيانات تُخزن على جهاز المستخدم.';

  @override
  String get privacySection6Title => '6. التغييرات على هذه السياسة';

  @override
  String get privacySection6Body =>
      'قد نقوم بتحديث سياسة الخصوصية هذه من وقت لآخر. ستنعكس أي تغييرات داخل التطبيق. الاستمرار في استخدام التطبيق بعد التغييرات يعني قبولك للسياسة المحدثة.';

  @override
  String get privacySection7Title => '7. الاتصال بنا';

  @override
  String get privacySection7Body =>
      'إذا كان لديك أي أسئلة حول سياسة الخصوصية هذه، يرجى الاتصال بنا على:\nmahamadbarznji712@gmail.com';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get todayDueNow => 'مستحق الآن';

  @override
  String get todayComingUp => 'قادم';

  @override
  String get todayAllDone => 'تم كل شيء لهذا اليوم';

  @override
  String get done => 'تم';

  @override
  String careLogged(String label) {
    return '$label';
  }

  @override
  String notifCareTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نبتة تحتاج',
      few: '$count نباتات تحتاج',
      two: 'نبتتان تحتاجان',
      one: 'نبتة تحتاج',
    );
    return '$_temp0 إلى رعاية اليوم';
  }

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabPhotos => 'الصور';

  @override
  String get historyWatered => 'مرات الري';

  @override
  String get historyFed => 'مرات التسميد';

  @override
  String get historyLate => 'متأخرة';

  @override
  String get historyNone => 'لا توجد رعاية مسجلة في هذا اليوم';

  @override
  String historyDue(String label) {
    return 'مستحق: $label';
  }

  @override
  String historyDaysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يومًا',
      few: '$n أيام',
      two: 'يومين',
      one: 'يومًا واحدًا',
    );
    return 'متأخر $_temp0';
  }

  @override
  String get historyStart => 'يبدأ سجلك مع أول رعاية تسجلها.';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get photosEmptyTitle => 'شاهدها تنمو';

  @override
  String get photosEmptyBody =>
      'أضف صورة الآن وأخرى بعد بضعة أسابيع، ثم اسحب للمقارنة بينهما.';

  @override
  String get photosCompare => 'مقارنة الصور';

  @override
  String get deletePhoto => 'حذف الصورة';

  @override
  String get deletePhotoConfirm =>
      'هل تريد حذف هذه الصورة؟ لا يمكن التراجع عن ذلك.';

  @override
  String get photoFailed =>
      'تعذرت إضافة الصورة. تحقق من إذن الكاميرا والصور في إعدادات هاتفك.';

  @override
  String get chooseFromLibrary => 'اختر نبتة شائعة';

  @override
  String get libraryHint => 'يملأ جدول الرعاية تلقائيًا';

  @override
  String get searchPlants => 'ابحث عن نبتة';

  @override
  String get libraryNoMatch =>
      'لا توجد نتائج. يمكنك كتابة أي اسم وضبط الجدول بنفسك.';

  @override
  String get lightLow => 'إضاءة خافتة إلى ساطعة';

  @override
  String get lightMedium => 'إضاءة متوسطة غير مباشرة';

  @override
  String get lightBright => 'إضاءة ساطعة غير مباشرة';

  @override
  String get lightSun => 'إضاءة ساطعة مع بعض الشمس';

  @override
  String get petsToxic => 'سام للقطط والكلاب';

  @override
  String get petsSafe => 'آمن للقطط والكلاب';

  @override
  String get careTasks => 'مهام رعاية إضافية';

  @override
  String get taskMist => 'رش الأوراق';

  @override
  String get taskRotate => 'تدوير الأصيص';

  @override
  String get taskWipe => 'مسح الأوراق';

  @override
  String get taskRepot => 'إعادة الزراعة في أصيص';

  @override
  String get taskAdd => 'أضف مهمتك الخاصة';

  @override
  String get taskNameLabel => 'اسم المهمة';

  @override
  String get taskEvery => 'التكرار كل';

  @override
  String get taskOff => 'متوقف';

  @override
  String scheduleEveryNMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شهرًا',
      few: '$n أشهر',
      two: 'شهرين',
      one: 'شهر',
    );
    return 'كل $_temp0';
  }

  @override
  String get plantDoctor => 'طبيب النباتات';

  @override
  String get doctorPickPlant => 'أي نبتة؟';

  @override
  String get doctorWhatSee => 'ماذا تلاحظ؟';

  @override
  String get doctorYellow => 'أوراق صفراء';

  @override
  String get doctorYellowCause => 'السبب المعتاد هو كثرة الماء';

  @override
  String get doctorYellowFix =>
      'اترك أعلى 3 سم من التربة تجف قبل الري مجددًا، وتأكد من تصريف الأصيص للماء. اصفرار ورقة سفلية قديمة أمر طبيعي.';

  @override
  String get doctorBrown => 'أطراف بنية';

  @override
  String get doctorBrownCause => 'غالبًا هواء جاف أو تراكم الأملاح';

  @override
  String get doctorBrownFix =>
      'أبعدها عن المدافئ والتكييف. اسكب ماءً عاديًا عبر التربة لغسلها، وقلل التسميد قليلًا.';

  @override
  String get doctorDroop => 'ذبول';

  @override
  String get doctorDroopCause => 'جافة جدًا أو رطبة جدًا';

  @override
  String get doctorDroopFix =>
      'تحسس التربة. إذا كانت جافة فاسقها جيدًا. وإذا كانت مشبعة بالماء فاتركها تجف وافحص الجذور البنية الطرية.';

  @override
  String get doctorFlies => 'ذباب صغير';

  @override
  String get doctorFliesCause => 'على الأرجح ذباب الفطريات';

  @override
  String get doctorFliesFix =>
      'تتكاثر في التربة الرطبة. اترك سطح التربة يجف تمامًا، واستخدم مصائد لاصقة للحشرات البالغة.';

  @override
  String get doctorLeggy => 'سيقان طويلة شاحبة';

  @override
  String get doctorLeggyCause => 'الإضاءة غير كافية';

  @override
  String get doctorLeggyFix =>
      'قرّبها من النافذة تدريجيًا خلال بضعة أيام، وأدر الأصيص كل أسبوع أو أسبوعين.';

  @override
  String get doctorPests => 'خيوط أو بقع لزجة';

  @override
  String get doctorPestsCause =>
      'غالبًا عناكب حمراء أو حشرات قشرية أو بق دقيقي';

  @override
  String get doctorPestsFix =>
      'أبعدها عن النباتات الأخرى. امسح الأوراق ثم استخدم صابونًا مبيدًا للحشرات كل أسبوع حتى تختفي.';

  @override
  String get doctorHistoryTitle => 'من سجل رعايتك';

  @override
  String doctorOverwatered(int count, int days, int suggested) {
    return 'تم الري $count مرات خلال آخر $days يومًا. تحتاج هذه النبتة عادةً إلى الماء كل $suggested أيام تقريبًا.';
  }

  @override
  String doctorChange(int n) {
    return 'التغيير إلى كل $n أيام';
  }

  @override
  String get doctorDisclaimer =>
      'إرشادات عامة. تختلف النباتات والمنازل والفصول.';

  @override
  String get holidaySheet => 'ورقة الإجازة';

  @override
  String get holidayDates => 'متى ستكون غائبًا؟';

  @override
  String holidayVisits(int n) {
    return 'الزيارات المطلوبة: $n';
  }

  @override
  String get holidayNone => 'لا حاجة لزيارات في هذه التواريخ';

  @override
  String get holidayAssume => 'إذا أنهيت كل الرعاية المستحقة قبل مغادرتك';

  @override
  String get holidayShare => 'مشاركة الورقة';

  @override
  String holidayMessage(String dates) {
    return '🌿 رعاية النباتات أثناء غيابي ($dates)';
  }

  @override
  String get backup => 'النسخ الاحتياطي';

  @override
  String get backupDesc =>
      'احفظ النباتات والسجل والصور في ملف واحد. افتحه على هاتف جديد لاستعادة كل شيء.';

  @override
  String get backupSave => 'حفظ نسخة احتياطية';

  @override
  String get backupRestore => 'استعادة من ملف';

  @override
  String backupLast(String date) {
    return 'آخر نسخة احتياطية: $date';
  }

  @override
  String get backupNever => 'لا توجد نسخة احتياطية بعد';

  @override
  String get backupConfirmTitle => 'استبدال حديقتك؟';

  @override
  String backupConfirmBody(String date, int count) {
    return 'النسخة الاحتياطية بتاريخ $date تحتوي على نباتات عددها $count. ستحل محل كل النباتات والسجل والصور الموجودة الآن في التطبيق.';
  }

  @override
  String get backupReplace => 'استبدال';

  @override
  String get backupRestored => 'عادت حديقتك';

  @override
  String get backupInvalid =>
      'هذا الملف ليس نسخة احتياطية من PlantCare أو أنه تالف. لم يتغير شيء.';

  @override
  String get backupFailed => 'لم تكتمل العملية. حاول مرة أخرى.';

  @override
  String get validatorTooLong => 'الحد الأقصى 3650 يومًا';

  @override
  String get notificationsBlocked =>
      'الإشعارات محظورة. اسمح بها من الإعدادات لتصلك التذكيرات.';

  @override
  String get widgetCreateFailed =>
      'تعذّرت إضافة العنصر. جرّب إضافته من قائمة العناصر في الشاشة الرئيسية.';

  @override
  String get settingsFooter =>
      '2026 - Apollo © - جميع الحقوق محفوظة\nصُنع بـ ❤️ في كوردستان';

  @override
  String get wasDue => 'كان مستحقًا';

  @override
  String get close => 'إغلاق';

  @override
  String get tabOther => 'أخرى';

  @override
  String get tileDueToday => 'مستحق اليوم';

  @override
  String tileDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يومًا متبقيًا',
      few: 'أيام متبقية',
      two: 'يومان متبقيان',
      one: 'يوم متبقٍ',
    );
    return '$_temp0';
  }

  @override
  String tileDaysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يوم تأخير',
      few: 'أيام تأخير',
      two: 'يوما تأخير',
      one: 'يوم تأخير',
    );
    return '$_temp0';
  }
}
