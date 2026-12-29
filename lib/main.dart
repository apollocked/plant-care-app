import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:plant_care_app/core/app_global.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/l10n.dart';
import 'package:plant_care_app/core/notifications/notification_helper.dart';
import 'package:plant_care_app/core/theme/app_theme.dart';
import 'package:plant_care_app/data/services/notification_service.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/language_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/home_page.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/logic/widget_manager_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/onboarding_page.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  final StorageService storageService = StorageService();
  final NotificationService notificationService = NotificationService();
  final PlantViewModel plantViewModel = PlantViewModel(
    storageService,
    notificationService,
  );
  final ThemeViewModel themeViewModel = ThemeViewModel(storageService);
  final LanguageService languageService = LanguageService(storageService);
  try {
    await storageService.init();
    try {
      await notificationService.initialize();
    } catch (e) {
      // The garden still works without reminders.
      debugPrint('Notifications could not be set up: $e');
    }
    // Language first: reminders are written in it.
    languageService.loadLocale();
    await themeViewModel.loadThemeMode();
    await plantViewModel.loadPlants();
  } finally {
    // Whatever happened, never leave the user looking at the splash screen.
    FlutterNativeSplash.remove();
  }
  final bool isFirstTime = storageService.getIsFirstTime();

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        ChangeNotifierProvider<PlantViewModel>.value(value: plantViewModel),
        ChangeNotifierProvider<ThemeViewModel>.value(value: themeViewModel),
        ChangeNotifierProvider<LanguageService>.value(value: languageService),
      ],
      child: AppWidget(
        isFirstTime: isFirstTime,
        storageService: storageService,
      ),
    ),
  );

  // The widget picture needs a running app, so the one loadPlants tried to
  // draw above did nothing.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    WidgetManager.updateHomeScreenWidget(plantViewModel.plants);
    openPendingNotification();
  });
  // What is due changes while the app sits in the background.
  AppLifecycleListener(
    onResume: () => plantViewModel.rescheduleAll(dismissShown: false),
  );
  // Reminders and the widget carry text and colours of their own.
  languageService.addListener(plantViewModel.rescheduleAll);
  themeViewModel.addListener(
    () => WidgetManager.updateHomeScreenWidget(plantViewModel.plants),
  );
}

class AppWidget extends StatelessWidget {
  const AppWidget({
    super.key,
    required this.isFirstTime,
    required this.storageService,
  });

  final bool isFirstTime;
  final StorageService storageService;

  @override
  Widget build(BuildContext context) {
    final ThemeViewModel themeVm = context.watch<ThemeViewModel>();
    final LanguageService langService = context.watch<LanguageService>();
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: snackbarKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeVm.themeMode,
      title: 'Plant Care',
      locale: langService.locale,
      localizationsDelegates: const [
        KurdishMaterialLocalizations.delegate,
        KurdishWidgetsLocalizations.delegate,
        KurdishCupertinoLocalizations.delegate,
        ...AppLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: isFirstTime
          ? const OnboardingPage()
          : HomePage(storageService: storageService),
    );
  }
}
