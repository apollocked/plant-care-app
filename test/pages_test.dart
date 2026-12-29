import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/l10n.dart';
import 'package:plant_care_app/core/theme/app_theme.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/plant_library.dart';
import 'package:plant_care_app/data/services/notification_service.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/language_viewmodel.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/add_plant_page.dart';
import 'package:plant_care_app/presentation/pages/doctor_page.dart';
import 'package:plant_care_app/presentation/pages/holiday_page.dart';
import 'package:plant_care_app/presentation/pages/plant_details_page.dart';
import 'package:plant_care_app/presentation/pages/settings_page.dart';
import 'package:plant_care_app/presentation/widgets/home/home_shortcuts.dart';
import 'package:provider/provider.dart';

/// Opens every new screen in every language on a small phone. Any overflow or
/// missing text fails the test.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final StorageService storage = StorageService();
  late Directory dir;
  late PlantViewModel vm;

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
    dir = await Directory.systemTemp.createTemp('plant_care_pages');
    await storage.init(directory: dir);
    vm = PlantViewModel(storage, NotificationService());
    final DateTime now = DateTime.now();
    final PlantModel plant = PlantModel(
      id: '1',
      name: 'Snake plant by the kitchen window',
      libraryId: 'snake',
      waterIntervalDays: 5,
      feedIntervalDays: 30,
      waterReminderHour: 9,
      waterReminderMinute: 0,
      feedReminderHour: 10,
      feedReminderMinute: 0,
      lastWateredAt: now.subtract(const Duration(days: 6)),
      tasks: [
        CareTask(id: CareType.repot, intervalDays: 540),
        CareTask(id: 'c1', name: 'Prune', intervalDays: 2),
      ],
      log: [
        for (final int d in [6, 11, 16])
          CareEntry(
            type: CareType.water,
            at: now.subtract(Duration(days: d)),
            daysLate: 1,
          ),
      ],
    );
    await vm.addPlant(plant);
    final File pixel = await File('${dir.path}/p.png').writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
      ),
    );
    await vm.addPhoto('1', pixel.path);
    await vm.addPhoto('1', pixel.path);
    await vm.synced;
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<AppLocalizations> open(
    WidgetTester tester,
    Widget page,
    Locale locale,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        key: UniqueKey(),
        providers: [
          ChangeNotifierProvider<PlantViewModel>.value(value: vm),
          ChangeNotifierProvider(create: (_) => ThemeViewModel(storage)),
          ChangeNotifierProvider(create: (_) => LanguageService(storage)),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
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
    );
    await tester.pumpAndSettle();
    return lookupAppLocalizations(locale);
  }

  for (final Locale locale in L10n.all) {
    group(locale.languageCode, () {
      testWidgets('home shortcuts and today', (tester) async {
        final loc = await open(
          tester,
          const Scaffold(body: HomeShortcuts()),
          locale,
        );
        await tester.tap(find.text(loc.today));
        await tester.pumpAndSettle();
        expect(find.text(loc.done), findsOneWidget);
        expect(find.text(loc.historyDaysLate(1)), findsOneWidget);
      });

      testWidgets('plant page tabs', (tester) async {
        final loc = await open(
          tester,
          const PlantDetailsPage(plantId: '1'),
          locale,
        );
        expect(find.text(loc.petsToxic), findsOneWidget);

        await tester.tap(find.text(loc.tabSchedule));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(loc.taskAdd),
          200,
          scrollable: find
              .descendant(
                of: find.byType(TabBarView),
                matching: find.byWidgetPredicate(
                  (Widget w) =>
                      w is Scrollable && w.axisDirection == AxisDirection.down,
                ),
              )
              .first,
        );
        expect(find.text('Prune'), findsOneWidget);
        await tester.tap(find.text(loc.taskAdd));
        await tester.pumpAndSettle();
        await tester.tap(find.text(loc.saveChanges));
        await tester.pumpAndSettle();
        expect(find.text(loc.validatorEnterName), findsOneWidget);
        await tester.tap(find.text(loc.cancel));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text(loc.tabHistory));
        await tester.tap(find.text(loc.tabHistory));
        await tester.pumpAndSettle();
        expect(find.text(loc.historyWatered), findsOneWidget);

        await tester.ensureVisible(find.text(loc.tabPhotos));
        await tester.tap(find.text(loc.tabPhotos));
        await tester.pumpAndSettle();
        expect(find.byType(Slider), findsOneWidget);
      });

      testWidgets('doctor finds overwatering in the history', (tester) async {
        final loc = await open(tester, const DoctorPage(plantId: '1'), locale);
        for (final String symptom in [
          loc.doctorBrown,
          loc.doctorDroop,
          loc.doctorFlies,
          loc.doctorLeggy,
          loc.doctorPests,
          loc.doctorYellow,
        ]) {
          await tester.tap(find.text(symptom));
          await tester.pumpAndSettle();
        }
        expect(find.text(loc.doctorOverwatered(3, 21, 14)), findsOneWidget);
        expect(find.text(loc.doctorChange(14)), findsOneWidget);
      });

      testWidgets('holiday sheet', (tester) async {
        final loc = await open(tester, const HolidayPage(), locale);
        expect(find.text(loc.holidayDates), findsOneWidget);
        await tester.scrollUntilVisible(find.text(loc.holidayShare), 200);
      });

      testWidgets('library fills the form', (tester) async {
        final loc = await open(tester, const AddPlantPage(), locale);
        await tester.tap(find.text(loc.chooseFromLibrary));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, 'aloe');
        await tester.pumpAndSettle();
        final String name = speciesById('aloe')!.nameIn(locale.languageCode);
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        expect(find.text('60'), findsOneWidget);
        expect(find.text(loc.petsToxic), findsOneWidget);
      });

      testWidgets('settings backup section', (tester) async {
        final loc = await open(tester, const SettingsPage(), locale);
        await tester.scrollUntilVisible(find.text(loc.backupRestore), 200);
        expect(find.text(loc.backupNever), findsOneWidget);
      });
    });
  }
}
