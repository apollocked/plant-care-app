// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Plant Care';

  @override
  String get appSubtitle => 'Your green dashboard';

  @override
  String get addNewPlant => 'Add New Plant';

  @override
  String get savePlant => 'Save Plant';

  @override
  String failedToSavePlant(String error) {
    return 'Failed to save plant: $error';
  }

  @override
  String get welcome => 'Welcome';

  @override
  String get plantDetails => 'Plant Details';

  @override
  String get plantNotFound => 'Plant not found';

  @override
  String get tabCareInfo => 'Care Info';

  @override
  String get tabSchedule => 'Schedule';

  @override
  String get removePlant => 'Remove Plant';

  @override
  String removePlantConfirm(String name) {
    return 'Remove \"$name\" from your garden?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get remove => 'Remove';

  @override
  String get undo => 'Undo';

  @override
  String get getStarted => 'Get Started';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get myPlants => 'My Plants';

  @override
  String get plantCare => 'PlantCare';

  @override
  String heroBannerUrgent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plants need',
      one: 'plant needs',
    );
    return '$count $_temp0 attention';
  }

  @override
  String get heroBannerAllGood => 'All plants are happy';

  @override
  String get heroBannerHeading => 'Your Green\nSanctuary';

  @override
  String urgentBannerTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants need care',
      one: '$count plant needs care',
    );
    return '$_temp0';
  }

  @override
  String get urgentBannerSubtitle => 'Tap a plant card to take action';

  @override
  String get statTotal => 'Total';

  @override
  String get statHealthy => 'Healthy';

  @override
  String get statWater => 'Water';

  @override
  String get statFeed => 'Feed';

  @override
  String get statTotalDesc => 'Your plant collection';

  @override
  String statTotalDetailHealthy(int count) {
    return '$count healthy plants';
  }

  @override
  String statTotalDetailWater(int count) {
    return '$count need water';
  }

  @override
  String statTotalDetailFood(int count) {
    return '$count need food';
  }

  @override
  String statHealthyDesc(String p) {
    return '$p% of your plants are thriving';
  }

  @override
  String get statHealthyDetail => 'Great job! Keep up the care!';

  @override
  String statWaterDesc(String p) {
    return '$p% of plants need water';
  }

  @override
  String get statWaterDetailTap => 'Tap on plants to water them';

  @override
  String get statWaterDetailConsider => 'Consider watering now';

  @override
  String statFeedDesc(String p) {
    return '$p% of plants need fertilizer';
  }

  @override
  String get statFeedDetailWeakened => 'Feed plants that are weakened';

  @override
  String get statFeedDetailFollow => 'Follow feeding instructions per plant';

  @override
  String get noPlantsYet => 'No Plants Yet';

  @override
  String get noPlantsDesc =>
      'Add your first plant and start tracking its care schedule, with reminders on the days care is due.';

  @override
  String get noPlantsHint => 'Tap \"Add Plant\" to get started';

  @override
  String get addPlant => 'Add Plant';

  @override
  String get unknownSpecies => 'Unknown species';

  @override
  String get healthThriving => 'Thriving';

  @override
  String get healthNeedsCare => 'Needs care';

  @override
  String get healthUrgent => 'Urgent!';

  @override
  String get waterNow => 'Water Now';

  @override
  String get waterOk => 'Water ok';

  @override
  String get feedNow => 'Feed Now';

  @override
  String get feedOk => 'Food ok';

  @override
  String get sectionPlantIdentity => 'Plant Identity';

  @override
  String get labelPlantName => 'Plant Name';

  @override
  String get hintPlantName => 'e.g. My Fiddle Leaf';

  @override
  String get labelSpecies => 'Species (Optional)';

  @override
  String get hintSpecies => 'e.g. Monstera Deliciosa';

  @override
  String get validatorEnterName => 'Please enter a name';

  @override
  String get sectionCareSchedule => 'Care Schedule';

  @override
  String get labelWaterEvery => 'Water every';

  @override
  String get labelFeedEvery => 'Feed every';

  @override
  String get suffixDays => 'days';

  @override
  String get suffixWeeks => 'weeks';

  @override
  String get switchToDays => 'Days';

  @override
  String get switchToWeeks => 'Weeks';

  @override
  String get commonCareTips => 'Common Care Tips';

  @override
  String get tipWater =>
      'Water: every 2-3 weeks for succulents, every 5-7 days for tropicals.';

  @override
  String get tipFeed =>
      'Feed: 7-14 days during growing season, rare in winter.';

  @override
  String get validatorRequired => 'Required';

  @override
  String get validatorMustBePositive => 'Must be > 0';

  @override
  String get sectionReminders => 'Reminders';

  @override
  String get labelWateringReminder => 'Watering Reminder';

  @override
  String get labelFeedingReminder => 'Feeding Reminder';

  @override
  String get remindersDisabled => 'Reminders are disabled for this plant.';

  @override
  String get careCardWatering => 'Watering';

  @override
  String get careCardFeeding => 'Feeding';

  @override
  String get careCardWatered => 'Watered';

  @override
  String get careCardFed => 'Fed';

  @override
  String get careCardWaterNow => 'Water Now!';

  @override
  String get careCardFeedNow => 'Feed Now!';

  @override
  String lastWatered(String time) {
    return 'Last watered $time';
  }

  @override
  String lastFed(String time) {
    return 'Last fed $time';
  }

  @override
  String everyNDays(int n) {
    return 'Every ${n}d';
  }

  @override
  String everyNWeeks(int n) {
    return 'Every ${n}w';
  }

  @override
  String scheduleEveryNWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'weeks',
      one: 'week',
    );
    return 'Every $n $_temp0';
  }

  @override
  String get justNow => 'just now';

  @override
  String hoursAgo(int h) {
    return '${h}h ago';
  }

  @override
  String daysAgo(int d) {
    return '${d}d ago';
  }

  @override
  String get careTipsHeading => 'Care Tips';

  @override
  String get tipSunlight => 'Ensure adequate indirect sunlight every day.';

  @override
  String get tipTemperature =>
      'Keep temperature stable — avoid cold drafts and direct heat.';

  @override
  String get tipPests =>
      'Check for pests regularly and wipe leaves for better photosynthesis.';

  @override
  String tipWaterInterval(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Water every $n $_temp0 for best results.';
  }

  @override
  String tipFeedInterval(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Feed every $n $_temp0 to keep it growing strong.';
  }

  @override
  String get scheduleCardIntervals => 'Care Intervals';

  @override
  String get scheduleCardReminders => 'Reminder Times';

  @override
  String get scheduleCardUpcoming => 'Upcoming Dates';

  @override
  String get scheduleWatering => 'Watering';

  @override
  String get scheduleFeeding => 'Feeding';

  @override
  String get scheduleWaterReminder => 'Water Reminder';

  @override
  String get scheduleFeedReminder => 'Feed Reminder';

  @override
  String get scheduleNextWatering => 'Next watering';

  @override
  String get scheduleNextFeeding => 'Next feeding';

  @override
  String scheduleEveryNDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Every $n $_temp0';
  }

  @override
  String get overdue => 'Overdue!';

  @override
  String get healthThriving2 => 'Thriving';

  @override
  String get healthNeedsCare2 => 'Needs Care';

  @override
  String get healthUrgent2 => 'Urgent!';

  @override
  String get remindersOn => 'Reminders on';

  @override
  String get remindersOff => 'Off';

  @override
  String get actionWatered => 'Watered!';

  @override
  String get actionFed => 'Fed!';

  @override
  String snackWatered(String name) {
    return '$name has been watered!';
  }

  @override
  String snackFed(String name) {
    return '$name has been fed!';
  }

  @override
  String get pushReminders => 'Push Reminders';

  @override
  String get notificationsActive => 'Reminders come only on days care is due';

  @override
  String get tapToEnableNotifications => 'Tap to enable notifications';

  @override
  String snackRemindersOn(String name) {
    return 'Reminders turned ON for $name';
  }

  @override
  String snackRemindersOff(String name) {
    return 'Reminders turned OFF for $name';
  }

  @override
  String get editCareSchedule => 'Edit Care Schedule';

  @override
  String get labelWateringInterval => 'Watering Interval';

  @override
  String get labelFeedingInterval => 'Feeding Interval';

  @override
  String get labelWateringTime => 'Watering Time';

  @override
  String get labelFeedingTime => 'Feeding Time';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get notifDialogTitle => 'Stay on top of\nyour plant care!';

  @override
  String get notifDialogBody =>
      'Enable notifications so we can remind you when your plants need watering or fertilizing.';

  @override
  String get allowNotifications => 'Allow Notifications';

  @override
  String get maybeLater => 'Maybe Later';

  @override
  String get pillWater => 'Water';

  @override
  String get pillFeed => 'Feed';

  @override
  String get pillLight => 'Light';

  @override
  String get onboardingWelcomeTitle => 'Grow Your\nUrban Jungle';

  @override
  String get onboardingWelcomeBody =>
      'A modern approach to keeping your plants alive and thriving.';

  @override
  String get onboardingInfoTitle1 => 'Never Miss a Drop';

  @override
  String get onboardingInfoBody1 =>
      'Set custom reminders for watering, fertilizing, and repotting. Your plants will thank you.';

  @override
  String get onboardingInfoTitle2 => 'Data Privacy';

  @override
  String get onboardingInfoBody2 =>
      'Your data is stored on your device.\nHigh performance tracking allows you to get the most out of your plant.';

  @override
  String get onboardingStartBody =>
      'Enjoy the benefits of a modern approach to keeping your plants alive and thriving with Plant Care.';

  @override
  String get onboardingStartCta => 'Ready to start your journey?';

  @override
  String notifWaterTitle(String name) {
    return 'Water $name';
  }

  @override
  String notifFeedTitle(String name) {
    return 'Feed $name';
  }

  @override
  String notifWaterBody(String name) {
    return '$name needs water now.';
  }

  @override
  String notifFeedBody(String name) {
    return '$name is ready for plant food.';
  }

  @override
  String get notifActionMarkDone => 'Mark Done';

  @override
  String get tourSettingsTitle => 'Settings';

  @override
  String get tourSettingsDesc =>
      'Tap here to open Settings and customize theme, language, and more.';

  @override
  String get tourBannerTitle => 'Your Green Sanctuary';

  @override
  String get tourBannerDesc =>
      'A quick overview of your garden\'s current status at a glance.';

  @override
  String get tourStatsTitle => 'Live Statistics';

  @override
  String get tourStatsDesc =>
      'Track your total plants, healthy count, and upcoming watering and feeding needs.';

  @override
  String get tourSectionTitle => 'My Plants';

  @override
  String get tourSectionDesc =>
      'Browse the full list of all your registered plants right here.';

  @override
  String get tourEmptyTitle => 'Empty Garden';

  @override
  String get tourEmptyDesc =>
      'No plants yet! Add your first plant to start your care schedule.';

  @override
  String get tourFabTitle => 'Add a Plant';

  @override
  String get tourFabDesc =>
      'Tap here to register a new plant and set up its care reminders.';

  @override
  String get settings => 'Settings';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get privacyPolicyLastUpdated => 'Last updated: December 2026';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsVersion => 'Version 1.1.1';

  @override
  String get settingsWidget => 'Home Screen Widget';

  @override
  String get settingsWidgetDesc =>
      'Create a widget on your home screen to see your plant stats at a glance';

  @override
  String get createWidget => 'Create Widget';

  @override
  String get widgetCreatedSuccess =>
      'Confirm on your home screen to add the widget.';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get privacySection1Title => '1. Information We Collect';

  @override
  String get privacySection1Body =>
      'Plant Care does not collect, store, or transmit any personal data to external servers. All information you provide — including plant names, species, care schedules, reminder preferences, care history and photos — is stored on your device using local storage (Hive).\n\nWe do not use analytics SDKs, crash reporting tools, or any third-party services that collect personally identifiable information.';

  @override
  String get privacySection2Title => '2. Notifications';

  @override
  String get privacySection2Body =>
      'If you grant permission, Plant Care uses local push notifications to remind you about watering and feeding schedules. No notification data is sent to external servers. All notification scheduling happens entirely on your device.\n\nYou can revoke notification permission at any time through your device settings or within the app.';

  @override
  String get privacySection3Title => '3. Data Storage & Security';

  @override
  String get privacySection3Body =>
      'Your data is stored locally using Hive, a lightweight local database, and photos are kept in the app\'s private storage. We never receive your data. It leaves your device only if you share a backup file or a holiday sheet yourself, or through Android\'s own backup: if backup is turned on in your phone\'s settings, Android may include this app\'s data in your own Google backup. A backup file contains your plants and photos and is not encrypted, so share it only with places you trust. Because we hold none of your data, there is no risk of data breach from our side.\n\nIf you uninstall the app, the data stored on your device is deleted.';

  @override
  String get privacySection4Title => '4. Third-Party Services';

  @override
  String get privacySection4Body =>
      'This app does not integrate any third-party analytics, advertising, or tracking services. The app uses the following packages solely for local functionality:\n  • Hive — local database\n  • Awesome Notifications — local notification scheduling\n  • Provider — in-app state management\n  • Image Picker — adding photos you choose or take\n  • Share Plus — sharing files and lists when you ask\n  • File Picker — opening a backup file you choose\n\nNone of these packages transmit your data externally.';

  @override
  String get privacySection5Title => '5. Children\'s Privacy';

  @override
  String get privacySection5Body =>
      'Plant Care is safe for all ages. We do not collect any personal information from anyone, including children under 13. All data is stored on the user\'s device.';

  @override
  String get privacySection6Title => '6. Changes to This Policy';

  @override
  String get privacySection6Body =>
      'We may update this privacy policy from time to time. Any changes will be reflected within the app. Continued use of the app after changes constitutes acceptance of the updated policy.';

  @override
  String get privacySection7Title => '7. Contact';

  @override
  String get privacySection7Body =>
      'If you have any questions about this privacy policy, please contact us at:\nmahamadbarznji712@gmail.com';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get todayDueNow => 'Due now';

  @override
  String get todayComingUp => 'Coming up';

  @override
  String get todayAllDone => 'All done for today';

  @override
  String get done => 'Done';

  @override
  String careLogged(String label) {
    return '$label';
  }

  @override
  String notifCareTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants need',
      one: 'A plant needs',
    );
    return '$_temp0 care today';
  }

  @override
  String get tabHistory => 'History';

  @override
  String get tabPhotos => 'Photos';

  @override
  String get historyWatered => 'Watered';

  @override
  String get historyFed => 'Fed';

  @override
  String get historyLate => 'Late';

  @override
  String get historyNone => 'No care logged on this day';

  @override
  String historyDue(String label) {
    return 'Due: $label';
  }

  @override
  String historyDaysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$n $_temp0 late';
  }

  @override
  String get historyStart => 'Your history starts with the next care you log.';

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get photosEmptyTitle => 'Watch it grow';

  @override
  String get photosEmptyBody =>
      'Add a photo now and another in a few weeks, then slide to compare them.';

  @override
  String get photosCompare => 'Compare photos';

  @override
  String get deletePhoto => 'Delete photo';

  @override
  String get deletePhotoConfirm => 'Delete this photo? This cannot be undone.';

  @override
  String get photoFailed =>
      'The photo could not be added. Check camera and photo access in your phone settings.';

  @override
  String get chooseFromLibrary => 'Choose a common plant';

  @override
  String get libraryHint => 'Fills in the care schedule for you';

  @override
  String get searchPlants => 'Search plants';

  @override
  String get libraryNoMatch =>
      'No match. You can still type any name and set the schedule yourself.';

  @override
  String get lightLow => 'Low to bright light';

  @override
  String get lightMedium => 'Medium, indirect light';

  @override
  String get lightBright => 'Bright, indirect light';

  @override
  String get lightSun => 'Bright light with some sun';

  @override
  String get petsToxic => 'Toxic to cats and dogs';

  @override
  String get petsSafe => 'Safe for cats and dogs';

  @override
  String get careTasks => 'More care tasks';

  @override
  String get taskMist => 'Mist leaves';

  @override
  String get taskRotate => 'Rotate the pot';

  @override
  String get taskWipe => 'Wipe leaves';

  @override
  String get taskRepot => 'Repot';

  @override
  String get taskAdd => 'Add your own task';

  @override
  String get taskNameLabel => 'Task name';

  @override
  String get taskEvery => 'Repeat every';

  @override
  String get taskOff => 'Off';

  @override
  String scheduleEveryNMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'months',
      one: 'month',
    );
    return 'Every $n $_temp0';
  }

  @override
  String get plantDoctor => 'Plant doctor';

  @override
  String get doctorPickPlant => 'Which plant?';

  @override
  String get doctorWhatSee => 'What do you see?';

  @override
  String get doctorYellow => 'Yellow leaves';

  @override
  String get doctorYellowCause => 'Too much water is the usual cause';

  @override
  String get doctorYellowFix =>
      'Let the top 3 cm of soil dry out before you water again, and make sure the pot can drain. One old lower leaf turning yellow is normal.';

  @override
  String get doctorBrown => 'Brown tips';

  @override
  String get doctorBrownCause => 'Often dry air or a build-up of salts';

  @override
  String get doctorBrownFix =>
      'Keep it away from heaters and air conditioning. Pour plain water through the soil to rinse it, and feed a little less.';

  @override
  String get doctorDroop => 'Drooping';

  @override
  String get doctorDroopCause => 'Too dry or too wet';

  @override
  String get doctorDroopFix =>
      'Feel the soil. If it is dry, water well. If it is soggy, let it dry and check for soft, brown roots.';

  @override
  String get doctorFlies => 'Tiny flies';

  @override
  String get doctorFliesCause => 'Probably fungus gnats';

  @override
  String get doctorFliesFix =>
      'They breed in wet soil. Let the top of the soil dry fully, and use sticky traps for the adults.';

  @override
  String get doctorLeggy => 'Long, pale stems';

  @override
  String get doctorLeggyCause => 'Not enough light';

  @override
  String get doctorLeggyFix =>
      'Move it closer to a window over a few days, and turn the pot every week or two.';

  @override
  String get doctorPests => 'Webs or sticky spots';

  @override
  String get doctorPestsCause => 'Likely spider mites, scale or mealybugs';

  @override
  String get doctorPestsFix =>
      'Keep it away from other plants. Wipe the leaves, then use insecticidal soap every week until the pests are gone.';

  @override
  String get doctorHistoryTitle => 'From your care history';

  @override
  String doctorOverwatered(int count, int days, int suggested) {
    return 'Watered $count times in the last $days days. This plant usually needs water about every $suggested days.';
  }

  @override
  String doctorChange(int n) {
    return 'Change to every $n days';
  }

  @override
  String get doctorDisclaimer =>
      'General guidance. Plants, homes and seasons differ.';

  @override
  String get holidaySheet => 'Holiday sheet';

  @override
  String get holidayDates => 'When are you away?';

  @override
  String holidayVisits(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n visits',
      one: '1 visit',
    );
    return '$_temp0 needed';
  }

  @override
  String get holidayNone => 'No visits needed on these dates';

  @override
  String get holidayAssume =>
      'If you finish all care that is due before you leave';

  @override
  String get holidayShare => 'Share the sheet';

  @override
  String holidayMessage(String dates) {
    return '🌿 Plant care while I am away ($dates)';
  }

  @override
  String get backup => 'Backup';

  @override
  String get backupDesc =>
      'Save plants, history and photos to one file. Open it on a new phone to bring everything back.';

  @override
  String get backupSave => 'Save a backup';

  @override
  String get backupRestore => 'Restore from a file';

  @override
  String backupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupNever => 'No backup yet';

  @override
  String get backupConfirmTitle => 'Replace your garden?';

  @override
  String backupConfirmBody(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plants',
      one: 'plant',
    );
    return 'The backup from $date has $count $_temp0. It replaces all plants, history and photos in the app now.';
  }

  @override
  String get backupReplace => 'Replace';

  @override
  String get backupRestored => 'Your garden is back';

  @override
  String get backupInvalid =>
      'This file is not a PlantCare backup, or it is damaged. Nothing was changed.';

  @override
  String get backupFailed => 'The backup did not finish. Please try again.';

  @override
  String get validatorTooLong => 'At most 3650 days';

  @override
  String get notificationsBlocked =>
      'Notifications are blocked. Allow them in settings to get reminders.';

  @override
  String get widgetCreateFailed =>
      'Couldn\'t add the widget. Try adding it from your home screen\'s widget list.';

  @override
  String get settingsFooter =>
      '2026 - Apollo © - All rights reserved\nMade with ❤️ in Kurdistan';

  @override
  String get wasDue => 'Was due';

  @override
  String get close => 'Close';

  @override
  String get tabOther => 'Other';

  @override
  String get tileDueToday => 'Due today';

  @override
  String tileDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days left',
      one: 'day left',
    );
    return '$_temp0';
  }

  @override
  String tileDaysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days late',
      one: 'day late',
    );
    return '$_temp0';
  }
}
