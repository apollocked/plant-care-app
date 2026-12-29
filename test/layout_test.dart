import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/l10n.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/app_theme.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/notification_service.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/language_viewmodel.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/add_plant_page.dart';
import 'package:plant_care_app/presentation/pages/home_page.dart';
import 'package:plant_care_app/presentation/pages/onboarding_page.dart';
import 'package:plant_care_app/presentation/pages/plant_details_page.dart';
import 'package:plant_care_app/presentation/pages/settings_page.dart';
import 'package:plant_care_app/presentation/widgets/details/action_bar.dart';
import 'package:plant_care_app/presentation/widgets/details/schedule_tab.dart';
import 'package:plant_care_app/presentation/widgets/home/add_plant_fab.dart';
import 'package:plant_care_app/presentation/widgets/home/plant_card.dart';
import 'package:plant_care_app/presentation/widgets/permission/notfication_handler.dart';
import 'package:plant_care_app/presentation/widgets/settings/settings_section_header.dart';
import 'package:provider/provider.dart';

/// Small phones, large text and screen readers. An overflow anywhere fails
/// the test it happens in.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final StorageService storage = StorageService();
  const Size phone = Size(360, 740);
  const Size sideways = Size(740, 360);
  late Directory dir;
  late PlantViewModel vm;
  late PlantViewModel noPlants;

  PlantModel plant(String id, String name, {int wateredDaysAgo = 0}) =>
      PlantModel(
        id: id,
        name: name,
        waterIntervalDays: 3,
        feedIntervalDays: 30,
        waterReminderHour: 9,
        waterReminderMinute: 0,
        feedReminderHour: 10,
        feedReminderMinute: 0,
        lastWateredAt: DateTime.now().subtract(Duration(days: wateredDaysAgo)),
      );

  setUpAll(() async {
    // The real font: the default test font is far wider and overflows.
    final FontLoader font = FontLoader('Estedad');
    for (final int weight in <int>[400, 500, 700, 900]) {
      font.addFont(
        File(
          'assets/fonts/Estedad-$weight.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await font.load();
    dir = await Directory.systemTemp.createTemp('plant_care_layout');
    await storage.init(directory: dir);
    storage.setSeenHomeTour();
    noPlants = PlantViewModel(storage, NotificationService());
    vm = PlantViewModel(storage, NotificationService());
    await vm.addPlant(plant('1', 'Fern'));
    await vm.addPlant(plant('2', 'Calathea'));
    await vm.addPlant(plant('3', 'Thirsty basil', wateredDaysAgo: 9));
    await vm.synced;
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<AppLocalizations> open(
    WidgetTester tester,
    Widget page, {
    Locale locale = const Locale('en'),
    Size size = phone,
    double textScale = 1,
    PlantViewModel? plants,
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        key: UniqueKey(),
        providers: [
          ChangeNotifierProvider<PlantViewModel>.value(value: plants ?? vm),
          ChangeNotifierProvider(create: (_) => ThemeViewModel(storage)),
          ChangeNotifierProvider(create: (_) => LanguageService(storage)),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          locale: locale,
          localizationsDelegates: const [
            KurdishMaterialLocalizations.delegate,
            KurdishWidgetsLocalizations.delegate,
            KurdishCupertinoLocalizations.delegate,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: page,
        ),
      ),
    );
    // Pages with endless animations never settle; they pump by hand.
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
    return lookupAppLocalizations(locale);
  }

  /// Lets animation files load, then plays past the entrance animation.
  Future<void> showOnboarding(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(seconds: 5));
  }

  Future<void> close(WidgetTester tester) async {
    // Stops timers and animations the page left running.
    await tester.pumpWidget(const SizedBox());
  }

  test('theme follows the phone until the user chooses', () async {
    final TestPlatformDispatcher phoneSettings =
        TestWidgetsFlutterBinding.instance.platformDispatcher;
    addTearDown(phoneSettings.clearPlatformBrightnessTestValue);
    final ThemeViewModel theme = ThemeViewModel(storage);
    await theme.loadThemeMode();
    expect(theme.themeMode, ThemeMode.system);
    phoneSettings.platformBrightnessTestValue = Brightness.dark;
    expect(theme.isDarkMode, isTrue);

    await theme.toggleTheme();
    expect(theme.themeMode, ThemeMode.light);
    final ThemeViewModel again = ThemeViewModel(storage);
    await again.loadThemeMode();
    expect(again.themeMode, ThemeMode.light);
  });

  test('semantic colours are readable as text on the light theme', () {
    double contrast(Color a, Color b) {
      final double la = a.computeLuminance();
      final double lb = b.computeLuminance();
      return (la > lb ? la + 0.05 : lb + 0.05) /
          (la > lb ? lb + 0.05 : la + 0.05);
    }

    for (final Color color in <Color>[
      AppColors.warning,
      AppColors.success,
      AppColors.water,
      AppColors.error,
      AppColors.primaryGreen,
    ]) {
      final Color text = AppColors.readable(color, Brightness.light);
      // The palest places such text sits on: the page, and a 15% tint of
      // its own colour over it.
      for (final Color background in <Color>[
        AppColors.lightBg,
        Color.alphaBlend(color.withValues(alpha: 0.15), AppColors.lightBg),
      ]) {
        expect(contrast(text, background), greaterThanOrEqualTo(4.5));
      }
      expect(AppColors.readable(color, Brightness.dark), color);
    }
  });

  for (final String code in <String>['en', 'es', 'pt']) {
    testWidgets('onboarding fits a small phone in $code', (tester) async {
      final loc = await open(
        tester,
        const OnboardingPage(),
        locale: Locale(code),
        settle: false,
      );
      await showOnboarding(tester);
      expect(find.text(loc.welcome), findsOneWidget);

      await tester.tap(find.text(loc.next));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(loc.onboardingInfoTitle1), findsOneWidget);
      // The heading belongs to the first page only.
      expect(find.text(loc.welcome), findsNothing);

      // Once touched, the pages no longer turn by themselves.
      await tester.pump(const Duration(seconds: 20));
      expect(find.text(loc.onboardingInfoTitle1), findsOneWidget);

      await tester.tap(find.text(loc.next));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(loc.getStarted), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('onboarding fits a phone held sideways', (tester) async {
    final loc = await open(
      tester,
      const OnboardingPage(),
      size: sideways,
      settle: false,
    );
    await showOnboarding(tester);
    await tester.tap(find.text(loc.skip));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(loc.onboardingStartCta), findsOneWidget);
    await close(tester);
  });

  Future<void> permissionDialog(
    WidgetTester tester, {
    Size size = phone,
    double textScale = 1,
  }) async {
    final loc = await open(
      tester,
      Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () =>
              NotificationPermissionHandler.showPermissionDialog(context),
          child: const Text('ask'),
        ),
      ),
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.text(loc.allowNotifications), findsOneWidget);
  }

  testWidgets('permission dialog fits a phone held sideways', (tester) async {
    await permissionDialog(tester, size: sideways);
  });

  testWidgets('permission dialog fits larger text', (tester) async {
    await permissionDialog(tester, textScale: 1.3);
    await close(tester);
    await permissionDialog(tester, textScale: 2);
  });

  for (final Locale locale in L10n.all) {
    testWidgets('home fits larger text in ${locale.languageCode}', (
      tester,
    ) async {
      await open(
        tester,
        HomePage(storageService: storage),
        locale: locale,
        textScale: 1.3,
      );
    });

    testWidgets('details parts fit double-size text in '
        '${locale.languageCode}', (tester) async {
      final loc = await open(
        tester,
        Scaffold(
          body: ScheduleTab(plant: vm.plants.last, vm: vm),
          bottomNavigationBar: DetailsActionBar(
            plant: vm.plants.last,
            isDark: false,
          ),
        ),
        locale: locale,
        textScale: 2,
      );
      expect(find.text(loc.actionWatered), findsOneWidget);

      await open(
        tester,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final String label in <String>[
                  loc.settingsAppearance,
                  loc.settingsLanguage,
                  loc.settingsWidget,
                  loc.settingsAbout,
                ])
                  SettingsSectionHeader(
                    label: label,
                    icon: Icons.widgets_outlined,
                    scheme: AppTheme.lightTheme.colorScheme,
                  ),
              ],
            ),
          ),
        ),
        locale: locale,
        textScale: 2,
      );
    });
  }

  testWidgets('home lists plants that need care first and jumps to them', (
    tester,
  ) async {
    final loc = await open(tester, HomePage(storageService: storage));
    final List<String> names = tester
        .widgetList<PlantCard>(find.byType(PlantCard, skipOffstage: false))
        .map((PlantCard c) => c.plant.name)
        .toList();
    expect(names.first, 'Thirsty basil');

    await tester.tap(find.text(loc.urgentBannerTitle(1)));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    // The first plant card is on screen, just under the list heading.
    expect(
      tester.getTopLeft(find.text('Thirsty basil')).dy,
      lessThan(phone.height / 2),
    );
  });

  testWidgets('a stat card opens on tap and closes with Close', (tester) async {
    final loc = await open(tester, HomePage(storageService: storage));
    await tester.tap(find.text(loc.statWater));
    await tester.pumpAndSettle();
    expect(find.text(loc.statWaterDetailTap), findsOneWidget);
    await tester.tap(find.text(loc.close));
    await tester.pumpAndSettle();
    expect(find.text(loc.statWaterDetailTap), findsNothing);
  });

  testWidgets('the add button does not cover the empty-garden hint', (
    tester,
  ) async {
    final loc = await open(
      tester,
      HomePage(storageService: storage),
      plants: noPlants,
    );
    // The page scrolls; at its end the hint is clear of the button.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text(loc.noPlantsHint)).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(AddPlantFAB)).top),
    );
  });

  group('screen readers and touch', () {
    Future<void> check(WidgetTester tester) async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    testWidgets('home has named, finger-sized controls and readable text', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final loc = await open(tester, HomePage(storageService: storage));
      expect(find.byTooltip(loc.settings), findsOneWidget);
      await check(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('onboarding names the theme and language buttons', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final loc = await open(tester, const OnboardingPage(), settle: false);
      await showOnboarding(tester);
      expect(find.byTooltip(loc.darkMode), findsOneWidget);
      expect(find.byTooltip(loc.settingsLanguage), findsOneWidget);
      await check(tester);
      handle.dispose();
      await close(tester);
    });

    testWidgets('plant page names delete and has finger-sized controls', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final loc = await open(tester, const PlantDetailsPage(plantId: '3'));
      expect(find.byTooltip(loc.removePlant), findsOneWidget);
      await check(tester);
      await tester.tap(find.text(loc.tabSchedule));
      await tester.pumpAndSettle();
      await check(tester);
      handle.dispose();
    });

    testWidgets('add page names the reminders switch', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final loc = await open(tester, const AddPlantPage());
      await tester.scrollUntilVisible(
        find.byType(Switch),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.getSemantics(find.byType(Switch)).label,
        contains(loc.sectionReminders),
      );
      await check(tester);
      handle.dispose();
    });

    testWidgets('settings names the add-widget button', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final loc = await open(tester, const SettingsPage());
      await tester.scrollUntilVisible(
        find.text(loc.createWidget),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.bySemanticsLabel(loc.createWidget), findsWidgets);
      await check(tester);
      handle.dispose();
    });
  });
}
