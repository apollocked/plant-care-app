// Temporary: renders screens to PNG files for a visual check. Not a real test.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/l10n.dart';
import 'package:plant_care_app/core/theme/app_theme.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/notification_service.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/language_viewmodel.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/add_plant_page.dart';
import 'package:plant_care_app/presentation/pages/doctor_page.dart';
import 'package:plant_care_app/presentation/pages/holiday_page.dart';
import 'package:plant_care_app/presentation/pages/home_page.dart';
import 'package:plant_care_app/presentation/pages/onboarding_page.dart';
import 'package:plant_care_app/presentation/pages/plant_details_page.dart';
import 'package:plant_care_app/presentation/pages/privacy_policy_page.dart';
import 'package:plant_care_app/presentation/pages/settings_page.dart';
import 'package:plant_care_app/presentation/pages/today_page.dart';
import 'package:plant_care_app/presentation/widgets/home_screen_widget/plant_widget_canvas.dart';
import 'package:plant_care_app/presentation/widgets/permission/notfication_handler.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final String out = Platform.environment['SHOTS_DIR']!;
  final StorageService storage = StorageService();
  final GlobalKey root = GlobalKey();
  late Directory dir;
  late PlantViewModel vm;
  late PlantViewModel noPlants;

  setUpAll(() async {
    final FontLoader font = FontLoader('Estedad');
    for (final int w in <int>[400, 500, 700, 900]) {
      font.addFont(
        File('assets/fonts/Estedad-$w.ttf').readAsBytes().then(
          ByteData.sublistView,
        ),
      );
    }
    await font.load();
    await (FontLoader('PlantIconsLine')..addFont(
          File(
            'assets/fonts/PlantIconsLine.ttf',
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
    dir = await Directory.systemTemp.createTemp('plant_care_shots');
    await storage.init(directory: dir);
    storage.setSeenHomeTour();
    noPlants = PlantViewModel(storage, NotificationService());
    vm = PlantViewModel(storage, NotificationService());
    final DateTime now = DateTime.now();
    PlantModel p(
      String id,
      String name, {
      String? lib,
      int water = 7,
      int feed = 30,
      int watered = 0,
      int fed = 0,
      List<CareTask>? tasks,
      List<CareEntry>? log,
    }) => PlantModel(
      id: id,
      name: name,
      libraryId: lib,
      species: lib == null ? null : 'Dracaena trifasciata',
      waterIntervalDays: water,
      feedIntervalDays: feed,
      waterReminderHour: 9,
      waterReminderMinute: 0,
      feedReminderHour: 10,
      feedReminderMinute: 0,
      lastWateredAt: now.subtract(Duration(days: watered)),
      lastFedAt: now.subtract(Duration(days: fed)),
      tasks: tasks,
      log: log,
    );
    await vm.addPlant(
      p(
        '1',
        'Snake plant',
        lib: 'snake',
        water: 5,
        watered: 7,
        fed: 12,
        tasks: <CareTask>[
          CareTask(id: CareType.mist, intervalDays: 3),
          CareTask(id: 'c1', name: 'Prune', intervalDays: 20),
        ],
        log: <CareEntry>[
          for (final int d in <int>[7, 12, 17, 22])
            CareEntry(
              type: CareType.water,
              at: now.subtract(Duration(days: d)),
              daysLate: d == 12 ? 1 : 0,
            ),
          CareEntry(type: CareType.feed, at: now.subtract(const Duration(days: 12))),
        ],
      ),
    );
    await vm.addPlant(p('2', 'Monstera', water: 7, watered: 7, fed: 31));
    await vm.addPlant(p('3', 'Basil', water: 3, watered: 1, fed: 3));
    await vm.addPlant(p('4', 'Fiddle leaf fig', water: 10, watered: 4, fed: 20));
    await vm.addPlant(p('5', 'Aloe', water: 21, watered: 9, fed: 2));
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
    bool dark = false,
    PlantViewModel? plants,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: root,
        child: MultiProvider(
          key: UniqueKey(),
          providers: [
            ChangeNotifierProvider<PlantViewModel>.value(value: plants ?? vm),
            ChangeNotifierProvider(create: (_) => ThemeViewModel(storage)),
            ChangeNotifierProvider(create: (_) => LanguageService(storage)),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            locale: locale,
            localizationsDelegates: const [
              KurdishMaterialLocalizations.delegate,
              KurdishWidgetsLocalizations.delegate,
              KurdishCupertinoLocalizations.delegate,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
    return lookupAppLocalizations(locale);
  }

  Future<void> shot(WidgetTester tester, String name) async {
    final RenderRepaintBoundary boundary =
        root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final ui.Image image = await boundary.toImage(pixelRatio: 2);
      final ByteData? png = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> loadAnimations(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 1500));
  }

  testWidgets('home', (tester) async {
    final loc = await open(tester, HomePage(storageService: storage));
    await shot(tester, '01_home');
    await tester.tap(find.text(loc.scheduleFeeding));
    await tester.pumpAndSettle();
    await shot(tester, '02_home_feed');
    await tester.tap(find.text(loc.tabOther));
    await tester.pumpAndSettle();
    await shot(tester, '03_home_other');
    await tester.tap(find.text(loc.statWater));
    await tester.pumpAndSettle();
    await shot(tester, '04_stat');
  });

  testWidgets('home dark, rtl, empty', (tester) async {
    await open(tester, HomePage(storageService: storage), dark: true);
    await shot(tester, '05_home_dark');
    await open(
      tester,
      HomePage(storageService: storage),
      locale: const Locale('ku'),
    );
    await shot(tester, '06_home_ku');
    await open(
      tester,
      HomePage(storageService: storage),
      plants: noPlants,
      settle: false,
    );
    await loadAnimations(tester);
    await shot(tester, '07_home_empty');
  });

  testWidgets('plant page', (tester) async {
    final loc = await open(tester, const PlantDetailsPage(plantId: '1'));
    await shot(tester, '08_plant');
    await tester.tap(find.text(loc.tabSchedule));
    await tester.pumpAndSettle();
    await shot(tester, '09_plant_schedule');
    await tester.tap(find.text(loc.tabHistory));
    await tester.pumpAndSettle();
    await shot(tester, '10_plant_history');
    await tester.tap(find.text(loc.tabPhotos));
    await tester.pumpAndSettle();
    await shot(tester, '11_plant_photos');
    await open(tester, const PlantDetailsPage(plantId: '1'), dark: true);
    await shot(tester, '12_plant_dark');
  });

  testWidgets('add, today, doctor, holiday, settings, privacy', (tester) async {
    AppLocalizations loc = await open(tester, const AddPlantPage());
    await shot(tester, '13_add');
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await shot(tester, '14_add_bottom');
    await open(tester, const TodayPage());
    await shot(tester, '15_today');
    loc = await open(tester, const DoctorPage(plantId: '1'));
    await tester.tap(find.text(loc.doctorYellow));
    await tester.pumpAndSettle();
    await shot(tester, '16_doctor');
    await open(tester, const HolidayPage());
    await shot(tester, '17_holiday');
    await open(tester, const SettingsPage());
    await shot(tester, '18_settings');
    await open(tester, const PrivacyPolicyPage());
    await shot(tester, '19_privacy');
  });

  testWidgets('welcome and reminder prompt', (tester) async {
    final loc = await open(tester, const OnboardingPage(), settle: false);
    await loadAnimations(tester);
    await shot(tester, '20_welcome');
    await tester.tap(find.text(loc.next));
    await tester.pump();
    await loadAnimations(tester);
    await shot(tester, '21_welcome2');
    await tester.tap(find.text(loc.next));
    await tester.pump();
    await loadAnimations(tester);
    await shot(tester, '22_welcome3');
    await tester.pumpWidget(const SizedBox());

    await open(
      tester,
      Builder(
        builder: (BuildContext context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () =>
                  NotificationPermissionHandler.showPermissionDialog(context),
              child: const Text('ask'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ask'));
    await tester.pump();
    await loadAnimations(tester);
    await shot(tester, '23_prompt');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('dialogs, sheets, done, widget', (tester) async {
    AppLocalizations loc = await open(
      tester,
      Builder(
        builder: (BuildContext context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const PlantDetailsPage(plantId: '1'),
              ),
            ),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await shot(tester, '30_plant_back');
    await tester.tap(find.byTooltip(loc.removePlant));
    await tester.pumpAndSettle();
    await shot(tester, '31_remove');
    await tester.tap(find.text(loc.cancel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tabSchedule));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(loc.editCareSchedule).first);
    await tester.pumpAndSettle();
    await shot(tester, '32_edit');
    await tester.tap(find.text(loc.labelWateringTime));
    await tester.pumpAndSettle();
    await shot(tester, '33_time');
    loc = await open(tester, const AddPlantPage());
    await tester.tap(find.text(loc.chooseFromLibrary));
    await tester.pumpAndSettle();
    await shot(tester, '34_library');
    await tester.tap(find.byType(ListTile).at(1));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(2), '');
    await tester.enterText(find.byType(TextFormField).at(0), '');
    await tester.ensureVisible(find.text(loc.savePlant));
    await tester.tap(find.text(loc.savePlant));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 900));
    await tester.pumpAndSettle();
    await shot(tester, '35_add_errors');
    loc = await open(tester, HomePage(storageService: storage));
    await tester.tap(find.text(loc.waterNow));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 650));
    await shot(tester, '36_done');
    await tester.pumpAndSettle();
    await shot(tester, '37_after_done');
    await open(
      tester,
      const Scaffold(
        backgroundColor: Colors.grey,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            PlantWidgetCanvas(
              total: 5,
              happy: 3,
              needWater: 2,
              needFood: 0,
              locale: Locale('en'),
              textMyPlants: 'My Plants',
              textTotal: 'Total',
              textHealthy: 'Healthy',
              textWater: 'Water',
              textFeed: 'Feed',
            ),
          ],
        ),
      ),
    );
    await shot(tester, '38_widget');
  });
}
