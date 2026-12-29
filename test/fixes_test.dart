import 'dart:io';

import 'package:awesome_notifications/awesome_notifications_method_channel.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/l10n/l10n.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/notification_service.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/add_plant_viewmodel.dart';
import 'package:plant_care_app/logic/language_viewmodel.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/add/form_helpers.dart';
import 'package:plant_care_app/presentation/widgets/details/edit_schedule_dialog.dart';

PlantModel plant(
  String id, {
  int water = 3,
  int feed = 30,
  DateTime? watered,
}) => PlantModel(
  id: id,
  name: 'Plant $id',
  waterIntervalDays: water,
  feedIntervalDays: feed,
  waterReminderHour: 9,
  waterReminderMinute: 0,
  feedReminderHour: 10,
  feedReminderMinute: 0,
  lastWateredAt: watered,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final StorageService storage = StorageService();
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final List<MethodCall> calls = <MethodCall>[];
  bool allowed = true;
  late Directory dir;
  late PlantViewModel vm;

  /// Reminders created since they were last all cancelled.
  List<Map<dynamic, dynamic>> pending() {
    final int from = calls.lastIndexWhere(
      (MethodCall c) => c.method == 'cancelAllSchedules',
    );
    return <Map<dynamic, dynamic>>[
      for (final MethodCall c in calls.skip(from + 1))
        if (c.method == 'createNewNotification')
          c.arguments as Map<dynamic, dynamic>,
    ];
  }

  setUp(() async {
    // On desktop the plugin is an empty stub, so talk to a fake phone instead.
    AwesomeNotificationsPlatform.instance = MethodChannelAwesomeNotifications();
    calls.clear();
    allowed = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('awesome_notifications'), (
          MethodCall call,
        ) async {
          calls.add(call);
          return switch (call.method) {
            'createNewNotification' => true,
            'getLocalTimeZoneIdentifier' => 'UTC',
            'isNotificationAllowed' => allowed,
            'requestNotifications' => allowed ? <Object?>[] : <Object?>['Alert'],
            _ => null,
          };
        });
    dir = await Directory.systemTemp.createTemp('plant_care_fixes');
    await storage.init(directory: dir);
    vm = PlantViewModel(storage, NotificationService());
    await vm.loadPlants();
  });

  tearDown(() async {
    await vm.synced;
    await Hive.close();
    await dir.delete(recursive: true);
  });

  group('reminders', () {
    test('a 14-day plant gets one reminder on its due day, not a daily '
        'one', () async {
      final DateTime now = DateTime.now();
      await vm.addPlant(plant('1', water: 14, watered: now));
      await vm.synced;

      final Map<dynamic, dynamic> schedule =
          pending().first['schedule'] as Map<dynamic, dynamic>;
      final DateTime due = DateTime(now.year, now.month, now.day + 14, 9);
      expect(
        DateTime(
          schedule['year'] as int,
          schedule['month'] as int,
          schedule['day'] as int,
          schedule['hour'] as int,
          schedule['minute'] as int,
        ),
        due,
      );
      expect(schedule['repeats'], isFalse);
      expect(schedule['allowWhileIdle'], isTrue);
    });

    test('stop when a plant is swiped away and come back on undo, in the '
        'old position', () async {
      for (final String id in <String>['1', '2', '3']) {
        await vm.addPlant(plant(id));
      }
      bool mentions2(Map<dynamic, dynamic> n) =>
          ((n['content'] as Map<dynamic, dynamic>)['payload']
                  as Map<dynamic, dynamic>)['items']
              .toString()
              .contains('2|');
      await vm.synced;
      expect(pending().any(mentions2), isTrue);

      final PlantModel? removed = await vm.deletePlantWithUndo('2');
      await vm.synced;
      expect(pending(), isNotEmpty);
      expect(pending().any(mentions2), isFalse);

      await vm.undoDeletePlant(removed!);
      await vm.synced;
      expect(pending().any(mentions2), isTrue);
      expect(vm.plants.map((PlantModel p) => p.id), <String>['1', '2', '3']);
    });

    test('permission check reports a block', () async {
      expect(await NotificationService().ensurePermission(), isTrue);
      allowed = false;
      expect(await NotificationService().ensurePermission(), isFalse);
    });
  });

  group('intervals', () {
    test('stop at 3650 days, also when given in weeks', () {
      expect(validatePositiveInt('3650', en), isNull);
      expect(validatePositiveInt('3651', en), isNotNull);
      expect(validatePositiveInt('521', en, weeks: true), isNull);
      expect(validatePositiveInt('522', en, weeks: true), isNotNull);
      expect(validatePositiveInt('0', en), isNotNull);
      expect(validatePositiveInt('', en), isNotNull);
    });

    test('saved outside 1..3650 are repaired on load', () {
      final Map<String, dynamic> map = plant('1').toMap()
        ..['waterIntervalDays'] = 106000000
        ..['feedIntervalDays'] = 0;
      final PlantModel loaded = PlantModel.fromMap(map);
      expect(loaded.waterIntervalDays, 3650);
      expect(loaded.feedIntervalDays, 1);
      expect(loaded.nextWaterDue.isAfter(DateTime.now()), isTrue);
    });
  });

  test('an unreadable plant record is skipped but kept', () async {
    await vm.addPlant(plant('1'));
    await Hive.box<Map>(
      StorageService.plantsBoxName,
    ).put('broken', <String, dynamic>{'id': 'broken'});

    expect(storage.getPlants().map((PlantModel p) => p.id), <String>['1']);
    expect(Hive.box<Map>(StorageService.plantsBoxName).containsKey('broken'),
        isTrue);
  });

  group('edit schedule dialog', () {
    Future<PlantModel> open(WidgetTester tester, {int water = 10}) async {
      final PlantModel p = plant('1', water: water);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: EditScheduleDialog(plant: p, vm: vm)),
        ),
      );
      return p;
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text(en.saveChanges));
      await tester.pump();
    }

    testWidgets('saves days as typed', (WidgetTester tester) async {
      final PlantModel p = await open(tester);
      await tester.enterText(find.byType(TextFormField).first, '12');
      await save(tester);
      expect(p.waterIntervalDays, 12);
    });

    testWidgets('saves weeks as seven days each', (WidgetTester tester) async {
      final PlantModel p = await open(tester);
      await tester.tap(find.text(en.switchToWeeks).first);
      await tester.pump();
      await tester.enterText(find.byType(TextFormField).first, '2');
      await save(tester);
      expect(p.waterIntervalDays, 14);
    });

    testWidgets('does not save an emptied, zero or huge interval', (
      WidgetTester tester,
    ) async {
      final PlantModel p = await open(tester);
      // 10 days is not a whole number of weeks, so the field empties.
      await tester.tap(find.text(en.switchToWeeks).first);
      await tester.pump();
      await save(tester);
      expect(find.text(en.validatorRequired), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '0');
      await save(tester);
      expect(find.text(en.validatorMustBePositive), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '522');
      await save(tester);
      expect(find.text(en.validatorTooLong), findsOneWidget);
      expect(p.waterIntervalDays, 10);
    });

    testWidgets('labels do not say days when weeks are chosen', (
      WidgetTester tester,
    ) async {
      await open(tester);
      expect(find.textContaining('(Days)'), findsNothing);
    });
  });

  group('language', () {
    void phoneSpeaks(String code) {
      final TestPlatformDispatcher phone =
          TestWidgetsFlutterBinding.instance.platformDispatcher;
      phone.localeTestValue = Locale(code);
      addTearDown(phone.clearLocaleTestValue);
    }

    Locale started() => (LanguageService(storage)..loadLocale()).locale;

    test('a first start follows the phone and remembers it', () {
      phoneSpeaks('es');
      expect(started(), const Locale('es'));
      // Reminders are written from the saved language.
      expect(storage.getLanguage(), 'es');
    });

    test('a first start on an unsupported phone language is English', () {
      phoneSpeaks('fr');
      expect(started(), const Locale('en'));
    });

    test('people already using the app in English keep it', () async {
      await storage.setNotFirstTime();
      phoneSpeaks('es');
      expect(started(), const Locale('en'));
    });

    test('a chosen language beats the phone', () async {
      await storage.saveLanguage('ar');
      phoneSpeaks('es');
      expect(started(), const Locale('ar'));
    });

    testWidgets('dates follow the language and the 24-hour setting', (
      WidgetTester tester,
    ) async {
      final DateTime at = DateTime(2027, 1, 5, 14, 30);
      Future<String> label(String code) async {
        late String text;
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey<String>(code),
            locale: Locale(code),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              KurdishMaterialLocalizations.delegate,
              KurdishWidgetsLocalizations.delegate,
              KurdishCupertinoLocalizations.delegate,
              ...AppLocalizations.localizationsDelegates,
            ],
            home: MediaQuery(
              data: const MediaQueryData(alwaysUse24HourFormat: true),
              child: Builder(
                builder: (BuildContext context) {
                  text = dateTimeLabel(context, at);
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
        // Translations load a moment after the first frame.
        await tester.pumpAndSettle();
        return text;
      }

      expect(await label('en'), 'Jan 5, 14:30');
      final String spanish = await label('es');
      expect(spanish, contains('14:30'));
      expect(spanish, isNot(contains('Jan')));
      // Flutter has no Kurdish dates, so this falls back instead of failing.
      expect(await label('ku'), contains('14:30'));
    });
  });

  group('texts', () {
    AppLocalizations l(String code) => lookupAppLocalizations(Locale(code));

    test('one plant needs care, several need care', () {
      expect(l('en').urgentBannerTitle(1), '1 plant needs care');
      expect(l('en').urgentBannerTitle(3), '3 plants need care');
      expect(l('es').urgentBannerTitle(1), '1 planta necesita cuidado');
      expect(l('pt').urgentBannerTitle(1), '1 planta precisa de cuidados');
      expect(l('pt').urgentBannerTitle(2), '2 plantas precisam de cuidados');
    });

    test('the succulent tip says weeks and a new plant starts at 7 days', () {
      expect(l('en').tipWater, contains('2-3 weeks'));
      for (final String code in <String>['ar', 'ku', 'es', 'pt']) {
        expect(l(code).tipWater, isNot(l('en').tipWater));
      }
      expect(
        AddPlantViewModel().waterDaysCtrl.text,
        '7',
      );
    });

    test('the version shown matches pubspec.yaml', () {
      final String version = RegExp(r'^version: ([0-9.]+)', multiLine: true)
          .firstMatch(File('pubspec.yaml').readAsStringSync())!
          .group(1)!;
      for (final Locale locale in L10n.all) {
        expect(lookupAppLocalizations(locale).settingsVersion, endsWith(version));
      }
    });
  });
}
