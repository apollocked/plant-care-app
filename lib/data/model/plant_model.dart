import 'package:flutter/material.dart';
import 'package:plant_care_app/data/model/care.dart';

class PlantModel {
  PlantModel({
    required this.id,
    required this.name,
    required this.waterIntervalDays,
    required this.feedIntervalDays,
    required this.waterReminderHour,
    required this.waterReminderMinute,
    required this.feedReminderHour,
    required this.feedReminderMinute,
    this.species,
    this.libraryId,
    DateTime? lastWateredAt,
    DateTime? lastFedAt,
    this.remindersEnabled = true,
    List<CareTask>? tasks,
    List<CareEntry>? log,
    List<PlantPhoto>? photos,
  }) : lastWateredAt = lastWateredAt ?? DateTime.now(),
       lastFedAt = lastFedAt ?? DateTime.now(),
       tasks = tasks ?? <CareTask>[],
       log = log ?? <CareEntry>[],
       photos = photos ?? <PlantPhoto>[];

  final String id;
  String name;
  String? species;

  /// Entry in the plant library this plant was created from, if any.
  String? libraryId;
  DateTime lastWateredAt;
  DateTime lastFedAt;
  int waterIntervalDays;
  int feedIntervalDays;
  int waterReminderHour;
  int waterReminderMinute;
  int feedReminderHour;
  int feedReminderMinute;
  bool remindersEnabled;
  final List<CareTask> tasks;
  final List<CareEntry> log;

  /// Oldest first.
  final List<PlantPhoto> photos;

  /// The newest photo stands in for the plant.
  String? get imagePath => photos.isEmpty ? null : photos.last.file;

  CareItem get waterItem => CareItem(
    plantId: id,
    plantName: name,
    type: CareType.water,
    last: lastWateredAt,
    intervalDays: waterIntervalDays,
    hour: waterReminderHour,
    minute: waterReminderMinute,
  );

  CareItem get feedItem => CareItem(
    plantId: id,
    plantName: name,
    type: CareType.feed,
    last: lastFedAt,
    intervalDays: feedIntervalDays,
    hour: feedReminderHour,
    minute: feedReminderMinute,
  );

  /// Everything this plant needs regularly. Extra tasks share the water time.
  List<CareItem> get careItems => <CareItem>[
    waterItem,
    feedItem,
    for (final CareTask t in tasks)
      CareItem(
        plantId: id,
        plantName: name,
        type: t.id,
        name: t.name,
        last: t.lastDoneAt,
        intervalDays: t.intervalDays,
        hour: waterReminderHour,
        minute: waterReminderMinute,
      ),
  ];

  void setLastDone(String type, DateTime at) {
    switch (type) {
      case CareType.water:
        lastWateredAt = at;
      case CareType.feed:
        lastFedAt = at;
      default:
        for (final CareTask t in tasks) {
          if (t.id == type) t.lastDoneAt = at;
        }
    }
  }

  bool get needsWaterNow => waterItem.isDueOn(DateTime.now());

  bool get needsFoodNow => feedItem.isDueOn(DateTime.now());

  DateTime get nextWaterDue => waterItem.due;

  DateTime get nextFoodDue => feedItem.due;

  TimeOfDay get waterReminderTime =>
      TimeOfDay(hour: waterReminderHour, minute: waterReminderMinute);

  set waterReminderTime(TimeOfDay time) {
    waterReminderHour = time.hour;
    waterReminderMinute = time.minute;
  }

  TimeOfDay get feedReminderTime =>
      TimeOfDay(hour: feedReminderHour, minute: feedReminderMinute);

  set feedReminderTime(TimeOfDay time) {
    feedReminderHour = time.hour;
    feedReminderMinute = time.minute;
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'species': species,
      'libraryId': libraryId,
      'lastWateredAt': lastWateredAt.toIso8601String(),
      'lastFedAt': lastFedAt.toIso8601String(),
      'waterIntervalDays': waterIntervalDays,
      'feedIntervalDays': feedIntervalDays,
      'waterReminderHour': waterReminderHour,
      'waterReminderMinute': waterReminderMinute,
      'feedReminderHour': feedReminderHour,
      'feedReminderMinute': feedReminderMinute,
      'remindersEnabled': remindersEnabled,
      'tasks': tasks.map((CareTask t) => t.toMap()).toList(),
      'log': log.map((CareEntry e) => e.toMap()).toList(),
      'photos': photos.map((PlantPhoto p) => p.toMap()).toList(),
    };
  }

  /// Plants saved before tasks, history and photos existed lack those keys.
  factory PlantModel.fromMap(Map<dynamic, dynamic> map) {
    List<T> list<T>(String key, T Function(Map<dynamic, dynamic>) from) =>
        ((map[key] as List<dynamic>?) ?? const <dynamic>[])
            .map((dynamic e) => from(e as Map<dynamic, dynamic>))
            .toList();

    return PlantModel(
      id: map['id'] as String,
      name: map['name'] as String,
      species: map['species'] as String?,
      libraryId: map['libraryId'] as String?,
      lastWateredAt: DateTime.parse(map['lastWateredAt'] as String),
      lastFedAt: DateTime.parse(map['lastFedAt'] as String),
      // Older versions accepted any number; a huge one broke every start.
      waterIntervalDays: (map['waterIntervalDays'] as int).clamp(
        1,
        maxIntervalDays,
      ),
      feedIntervalDays: (map['feedIntervalDays'] as int).clamp(
        1,
        maxIntervalDays,
      ),
      waterReminderHour: map['waterReminderHour'] as int,
      waterReminderMinute: map['waterReminderMinute'] as int,
      feedReminderHour: map['feedReminderHour'] as int,
      feedReminderMinute: map['feedReminderMinute'] as int,
      remindersEnabled: (map['remindersEnabled'] as bool?) ?? true,
      tasks: list('tasks', CareTask.fromMap),
      log: list('log', CareEntry.fromMap),
      photos: list('photos', PlantPhoto.fromMap),
    );
  }
}
