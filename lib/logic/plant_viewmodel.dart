import 'dart:math';

import 'package:flutter/material.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/notification_service.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/widget_manager_viewmodel.dart';

class PlantViewModel extends ChangeNotifier {
  PlantViewModel(this._storageService, this._notificationService);
  final StorageService _storageService;
  final NotificationService _notificationService;
  final List<PlantModel> _plants = <PlantModel>[];
  Future<void> _synced = Future<void>.value();

  StorageService get storageService => _storageService;
  NotificationService get notificationService => _notificationService;
  List<PlantModel> get plants => List<PlantModel>.unmodifiable(_plants);

  /// Completes when reminders and the home screen widget match the plants.
  Future<void> get synced => _synced;

  Future<void> loadPlants({bool dismissShown = true}) async {
    _plants
      ..clear()
      ..addAll(_storageService.getPlants());
    _changed(dismissShown: dismissShown);
  }

  PlantModel? getPlantById(String id) {
    for (final PlantModel p in _plants) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> addPlant(PlantModel plant) async {
    await _storageService.savePlant(plant);
    _plants.add(plant);
    _changed();
  }

  Future<void> updatePlant(PlantModel plant) async {
    final int index = _plants.indexWhere((PlantModel p) => p.id == plant.id);
    if (index == -1) {
      return;
    }
    _plants[index] = plant;
    await _storageService.savePlant(plant);
    _changed();
  }

  Future<void> deletePlant(String plantId) async {
    final PlantModel? removed = await deletePlantWithUndo(plantId);
    if (removed != null) await confirmDeletePlant(removed);
  }

  /// Removes the plant but keeps its photo files, so callers can put the
  /// returned plant back with [undoDeletePlant] or finish with
  /// [confirmDeletePlant].
  Future<PlantModel?> deletePlantWithUndo(String plantId) async {
    final PlantModel? removed = getPlantById(plantId);
    if (removed == null) return null;
    _plants.remove(removed);
    await _storageService.deletePlant(plantId);
    _changed();
    return removed;
  }

  /// Reloading puts the plant back where it was: storage keeps plants in the
  /// order they were created.
  Future<void> undoDeletePlant(PlantModel plant) async {
    await _storageService.savePlant(plant);
    await loadPlants();
  }

  Future<void> confirmDeletePlant(PlantModel plant) =>
      _storageService.deletePhotos(plant.photos);

  /// Logs care done now, or [at] an earlier moment for a tap on a widget.
  /// Returns a function that takes it back, or null if the plant or task no
  /// longer exists or newer care is already logged.
  Future<Future<void> Function()?> markCareDone(
    String plantId,
    String type, {
    bool dismissShown = true,
    DateTime? at,
  }) async {
    final PlantModel? plant = getPlantById(plantId);
    final CareItem? item = plant?.careItems
        .where((CareItem i) => i.type == type)
        .firstOrNull;
    if (plant == null || item == null) return null;
    if (at != null && !at.isAfter(item.last)) return null;

    final DateTime now = at ?? DateTime.now();
    CareEntry? entry;
    // A second tap on the same day is the same care, not a new one.
    if (!plant.log.any(
      (CareEntry e) => e.type == type && isSameDay(e.at, now),
    )) {
      entry = CareEntry(
        type: type,
        at: now,
        name: item.name,
        daysLate: max(0, daysBetween(item.due, now)),
      );
      plant.log.add(entry);
    }
    plant.setLastDone(type, now);
    await _storageService.savePlant(plant);
    _changed(dismissShown: dismissShown);

    return () async {
      final PlantModel? current = getPlantById(plantId);
      if (current == null) return;
      current.log.remove(entry);
      current.setLastDone(type, item.last);
      await updatePlant(current);
    };
  }

  Future<void> addPhoto(String plantId, String sourcePath) async {
    final String file = await _storageService.importPhoto(sourcePath);
    final PlantModel? plant = getPlantById(plantId);
    if (plant == null) return;
    plant.photos.add(PlantPhoto(file: file, takenAt: DateTime.now()));
    await updatePlant(plant);
  }

  Future<void> deletePhoto(String plantId, PlantPhoto photo) async {
    final PlantModel? plant = getPlantById(plantId);
    if (plant == null) return;
    plant.photos.remove(photo);
    await updatePlant(plant);
    await _storageService.deletePhotos(<PlantPhoto>[photo]);
  }

  /// Shows the change, then brings reminders and the widget up to date.
  void _changed({bool dismissShown = true}) {
    notifyListeners();
    _synced = Future.wait(<Future<void>>[
      _notificationService.reschedule(
        _plants,
        _storageService.getLanguage() ?? 'en',
        dismissShown: dismissShown,
      ),
      WidgetManager.updateHomeScreenWidget(_plants),
    ]);
  }

  /// Plans every reminder again and redraws the widget, for example after a
  /// language change or when the app comes back to the front.
  void rescheduleAll({bool dismissShown = true}) =>
      _changed(dismissShown: dismissShown);
}
