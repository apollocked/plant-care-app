import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();

  factory StorageService() => _instance;

  StorageService._internal();

  static const String plantsBoxName = 'plants_box';
  static const String settingsBoxName = 'settings_box';
  static const String themeKey = 'theme_mode';
  static const String firstTimeKey = 'isFirstTime';
  static const int _compactThreshold = 15;
  int _operationCount = 0;
  late Directory _photosDir;

  /// [directory] replaces the app's documents folder in tests.
  Future<void> init({Directory? directory}) async {
    if (directory == null) {
      await Hive.initFlutter();
    } else {
      Hive.init(directory.path);
    }
    await Hive.openBox<Map>(plantsBoxName);
    await Hive.openBox(settingsBoxName);
    final Directory base =
        directory ?? await getApplicationDocumentsDirectory();
    _photosDir = await Directory(
      '${base.path}/plant_photos',
    ).create(recursive: true);
  }

  Box<Map> get _plantsBox => Hive.box<Map>(plantsBoxName);
  Box get _settingsBox => Hive.box(settingsBoxName);

  bool getIsFirstTime() {
    return _settingsBox.get('is_first_time', defaultValue: true);
  }

  Future<void> setNotFirstTime() async {
    await _settingsBox.put('is_first_time', false);
  }

  bool hasSeenHomeTour() {
    return _settingsBox.get('seen_home_tour', defaultValue: false);
  }

  void setSeenHomeTour() {
    _settingsBox.put('seen_home_tour', true);
  }

  /// A record that cannot be read is left out, not deleted: one bad record
  /// must not stop the app from starting, and a later version may read it.
  List<PlantModel> getPlants() {
    final List<PlantModel> plants = <PlantModel>[];
    for (final Map raw in _plantsBox.values) {
      try {
        plants.add(PlantModel.fromMap(raw));
      } catch (e) {
        debugPrint('Skipped an unreadable plant record: $e');
      }
    }
    return plants;
  }

  Future<void> savePlant(PlantModel plant) async {
    await _plantsBox.put(plant.id, plant.toMap());
    await _compactIfNeeded();
  }

  Future<void> deletePlant(String plantId) async {
    await _plantsBox.delete(plantId);
    await _compactIfNeeded();
  }

  /// Makes [plants] the whole collection. New data is written before old data
  /// is removed, so a failure cannot leave the garden empty.
  Future<void> replacePlants(List<PlantModel> plants) async {
    final Set<String> keep = plants.map((PlantModel p) => p.id).toSet();
    await _plantsBox.putAll(<String, Map>{
      for (final PlantModel p in plants) p.id: p.toMap(),
    });
    await _plantsBox.deleteAll(
      _plantsBox.keys.where((dynamic k) => !keep.contains(k)).toList(),
    );
  }

  Future<void> _compactIfNeeded() async {
    _operationCount++;
    if (_operationCount >= _compactThreshold) {
      await _plantsBox.compact();
      _operationCount = 0;
    }
  }

  File photoFile(String name) => File('${_photosDir.path}/$name');

  /// Copies a picked image into the app and returns its new file name.
  Future<String> importPhoto(String sourcePath) async {
    final String name = '${DateTime.now().microsecondsSinceEpoch}.jpg';
    await File(sourcePath).copy(photoFile(name).path);
    return name;
  }

  Future<void> deletePhotos(Iterable<PlantPhoto> photos) async {
    for (final PlantPhoto p in photos) {
      final File file = photoFile(p.file);
      if (await file.exists()) await file.delete();
    }
  }

  DateTime? getLastBackup() {
    final String? at = _settingsBox.get('last_backup') as String?;
    return at == null ? null : DateTime.parse(at);
  }

  Future<void> saveLastBackup(DateTime at) =>
      _settingsBox.put('last_backup', at.toIso8601String());

  String? getThemeMode() => _settingsBox.get(themeKey) as String?;

  Future<void> saveThemeMode(String modeName) async {
    await _settingsBox.put(themeKey, modeName);
  }

  String? getLanguage() => _settingsBox.get('language_code') as String?;

  Future<void> saveLanguage(String languageCode) async {
    await _settingsBox.put('language_code', languageCode);
  }

  Future<void> setIsFirstTime(bool value) async {
    await _settingsBox.put(firstTimeKey, value);
  }
}
