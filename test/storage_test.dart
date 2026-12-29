import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/backup_service.dart';
import 'package:plant_care_app/data/services/notification_service.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';

PlantModel plant(String id, {DateTime? watered}) => PlantModel(
  id: id,
  name: 'Plant $id',
  waterIntervalDays: 3,
  feedIntervalDays: 7,
  waterReminderHour: 9,
  waterReminderMinute: 0,
  feedReminderHour: 10,
  feedReminderMinute: 0,
  lastWateredAt: watered,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final StorageService storage = StorageService();
  late Directory dir;
  late PlantViewModel vm;

  Future<File> picture(String name, List<int> bytes) =>
      File('${dir.path}/$name').writeAsBytes(bytes);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('plant_care_test');
    await storage.init(directory: dir);
    vm = PlantViewModel(storage, NotificationService());
    await vm.loadPlants();
  });

  tearDown(() async {
    await vm.synced;
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('loads plants saved by version 1.1.1', () async {
    await Hive.box<Map>(StorageService.plantsBoxName).put('1', {
      'id': '1',
      'name': 'Old',
      'species': null,
      'imagePath': null,
      'lastWateredAt': '2026-05-28T12:00:00.000',
      'lastFedAt': '2026-05-28T12:00:00.000',
      'waterIntervalDays': 2,
      'feedIntervalDays': 7,
      'waterReminderHour': 9,
      'waterReminderMinute': 0,
      'feedReminderHour': 10,
      'feedReminderMinute': 0,
      'remindersEnabled': true,
    });
    final PlantModel old = storage.getPlants().single;
    expect(old.name, 'Old');
    expect(old.log, isEmpty);
    expect(old.careItems, hasLength(2));
  });

  test('logs care once a day with how late it was, and undoes it', () async {
    final DateTime before = DateTime.now().subtract(const Duration(days: 5));
    await vm.addPlant(plant('1', watered: before));

    final undo = await vm.markCareDone('1', CareType.water);
    await vm.markCareDone('1', CareType.water);
    // Read back from disk, not from memory.
    PlantModel saved = storage.getPlants().single;
    expect(saved.log.single.daysLate, 2);
    expect(saved.needsWaterNow, isFalse);

    await undo!();
    saved = storage.getPlants().single;
    expect(saved.log, isEmpty);
    expect(saved.lastWateredAt, before);
    expect(await vm.markCareDone('1', 'gone'), isNull);
  });

  test('deleting a plant keeps photos until it cannot be undone', () async {
    await vm.addPlant(plant('1'));
    await vm.addPhoto('1', (await picture('a.png', [1, 2])).path);
    final File photo = storage.photoFile(vm.plants.single.imagePath!);

    final PlantModel removed = (await vm.deletePlantWithUndo('1'))!;
    expect(photo.existsSync(), isTrue);
    await vm.undoDeletePlant(removed);
    expect(vm.plants.single.photos, hasLength(1));

    await vm.deletePlant('1');
    expect(photo.existsSync(), isFalse);
    expect(storage.getPlants(), isEmpty);
  });

  test('a backup brings back plants, history, tasks and photos', () async {
    await vm.addPlant(plant('1'));
    vm.plants.single.tasks.add(
      CareTask(id: 'c1', name: 'Prune', intervalDays: 9),
    );
    await vm.markCareDone('1', 'c1');
    await vm.addPhoto('1', (await picture('a.png', [1, 2, 3])).path);
    final String kept = vm.plants.single.imagePath!;
    final BackupService service = BackupService(storage);
    final String text = await (await service.create(
      vm.plants,
      DateTime.now(),
    )).readAsString();

    await vm.deletePlant('1');
    await vm.addPlant(plant('2'));
    await vm.addPhoto('2', (await picture('b.png', [9])).path);
    final String dropped = vm.plants.single.imagePath!;

    await service.restore(BackupService.parse(text));
    await vm.loadPlants();
    final PlantModel back = vm.plants.single;
    expect(back.id, '1');
    expect(back.tasks.single.name, 'Prune');
    expect(back.log.single.name, 'Prune');
    expect(storage.photoFile(kept).readAsBytesSync(), [1, 2, 3]);
    expect(storage.photoFile(dropped).existsSync(), isFalse);
  });

  test('refuses files that are not a valid backup', () {
    String file({int interval = 3, String app = 'plant_care', int v = 1}) =>
        jsonEncode({
          'app': app,
          'version': v,
          'createdAt': '2026-12-29T10:00:00.000',
          'plants': [
            plant('1').toMap()..['waterIntervalDays'] = interval,
          ],
          'photos': {
            '../evil.jpg': base64Encode([1]),
          },
        });
    // Names that point outside the photo folder are ignored.
    expect(BackupService.parse(file()).photos, isEmpty);
    // An impossible interval is repaired, as it is for plants already saved.
    expect(
      BackupService.parse(file(interval: 0)).plants.single.waterIntervalDays,
      1,
    );
    for (final String bad in [
      '',
      'hello',
      '[]',
      '{}',
      file(app: 'other'),
      file(v: 2),
    ]) {
      expect(() => BackupService.parse(bad), throwsFormatException);
    }
  });
}
