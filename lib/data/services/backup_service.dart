import 'dart:convert';
import 'dart:io';

import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/storage_service.dart';

class Backup {
  const Backup(this.createdAt, this.plants, this.photos);
  final DateTime createdAt;
  final List<PlantModel> plants;

  /// Photo bytes by file name.
  final Map<String, List<int>> photos;
}

class BackupService {
  const BackupService(this._storage);
  final StorageService _storage;

  static const String _app = 'plant_care';
  static const int _version = 1;

  /// Only names this app creates, so a file can never be written elsewhere.
  static final RegExp _photoName = RegExp(r'^\d+\.jpg$');

  /// Writes plants, history and photos to one file in the temporary folder.
  ///
  /// shortcut: photos are held in memory as text, fine for a few hundred;
  /// switch to a zip file if gardens grow past that.
  Future<File> create(List<PlantModel> plants, DateTime now) async {
    final Map<String, String> photos = <String, String>{};
    for (final PlantModel p in plants) {
      for (final PlantPhoto photo in p.photos) {
        final File file = _storage.photoFile(photo.file);
        if (await file.exists()) {
          photos[photo.file] = base64Encode(await file.readAsBytes());
        }
      }
    }
    final String day = now.toIso8601String().substring(0, 10);
    return File(
      '${Directory.systemTemp.path}/plantcare-backup-$day.json',
    ).writeAsString(
      jsonEncode(<String, dynamic>{
        'app': _app,
        'version': _version,
        'createdAt': now.toIso8601String(),
        'plants': plants.map((PlantModel p) => p.toMap()).toList(),
        'photos': photos,
      }),
    );
  }

  /// Checks the whole file before anything is changed. Throws a
  /// [FormatException] if it is not a backup this app can read.
  static Backup parse(String text) {
    try {
      final Map<String, dynamic> map = jsonDecode(text) as Map<String, dynamic>;
      if (map['app'] != _app || (map['version'] as int) > _version) {
        throw const FormatException('Not a readable backup');
      }
      final Map<String, List<int>> photos = <String, List<int>>{
        for (final MapEntry<String, dynamic> e
            in (map['photos'] as Map<String, dynamic>).entries)
          if (_photoName.hasMatch(e.key)) e.key: base64Decode(e.value as String),
      };
      final List<PlantModel> plants = <PlantModel>[
        for (final dynamic raw in map['plants'] as List<dynamic>)
          PlantModel.fromMap(raw as Map<dynamic, dynamic>)
            ..photos.removeWhere((PlantPhoto p) => !photos.containsKey(p.file)),
      ];
      final Set<String> ids = plants.map((PlantModel p) => p.id).toSet();
      final bool valid =
          ids.length == plants.length &&
          plants.every(
            (PlantModel p) => p.careItems.every(
              (CareItem i) =>
                  i.intervalDays > 0 &&
                  i.hour >= 0 &&
                  i.hour < 24 &&
                  i.minute >= 0 &&
                  i.minute < 60,
            ),
          );
      if (!valid) throw const FormatException('Damaged backup');
      return Backup(DateTime.parse(map['createdAt'] as String), plants, photos);
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('Damaged backup: $e');
    }
  }

  /// Replaces the garden with [backup]. Photos go first and old ones are
  /// removed last, so a failure part way loses nothing.
  Future<void> restore(Backup backup) async {
    final List<PlantPhoto> old = <PlantPhoto>[
      for (final PlantModel p in _storage.getPlants()) ...p.photos,
    ];
    for (final MapEntry<String, List<int>> e in backup.photos.entries) {
      await _storage.photoFile(e.key).writeAsBytes(e.value);
    }
    await _storage.replacePlants(backup.plants);
    await _storage.deletePhotos(
      old.where((PlantPhoto p) => !backup.photos.containsKey(p.file)),
    );
  }
}
