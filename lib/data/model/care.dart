import 'dart:math';

/// Care types with their own schedule fields on the plant. Every other type is
/// a [CareTask]: a built-in id below, or a custom one that carries a name.
abstract final class CareType {
  static const String water = 'water';
  static const String feed = 'feed';
  static const String mist = 'mist';
  static const String rotate = 'rotate';
  static const String wipe = 'wipe';
  static const String repot = 'repot';

  /// Optional built-in tasks and their default interval in days.
  static const Map<String, int> optional = <String, int>{
    mist: 3,
    rotate: 14,
    wipe: 30,
    repot: 540,
  };
}

/// Longest interval the app accepts. Far larger ones overflow date maths.
const int maxIntervalDays = 3650;

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) => dayOf(a) == dayOf(b);

/// Whole calendar days from [a] to [b]. UTC keeps clock changes out of it.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// An extra recurring task, such as misting or repotting.
class CareTask {
  CareTask({
    required this.id,
    required this.intervalDays,
    this.name,
    DateTime? lastDoneAt,
  }) : lastDoneAt = lastDoneAt ?? DateTime.now();

  final String id;
  String? name;
  int intervalDays;
  DateTime lastDoneAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'name': name,
    'intervalDays': intervalDays,
    'lastDoneAt': lastDoneAt.toIso8601String(),
  };

  factory CareTask.fromMap(Map<dynamic, dynamic> map) => CareTask(
    id: map['id'] as String,
    name: map['name'] as String?,
    intervalDays: (map['intervalDays'] as int).clamp(1, maxIntervalDays),
    lastDoneAt: DateTime.parse(map['lastDoneAt'] as String),
  );
}

/// One logged care action.
class CareEntry {
  const CareEntry({
    required this.type,
    required this.at,
    this.name,
    this.daysLate = 0,
  });

  final String type;
  final DateTime at;

  /// Kept for custom tasks so the entry still reads well once they are deleted.
  final String? name;
  final int daysLate;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'type': type,
    'at': at.toIso8601String(),
    'name': name,
    'daysLate': daysLate,
  };

  factory CareEntry.fromMap(Map<dynamic, dynamic> map) => CareEntry(
    type: map['type'] as String,
    at: DateTime.parse(map['at'] as String),
    name: map['name'] as String?,
    daysLate: map['daysLate'] as int,
  );
}

class PlantPhoto {
  const PlantPhoto({required this.file, required this.takenAt});

  /// File name only: the app folder's full path can change on iOS.
  final String file;
  final DateTime takenAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'file': file,
    'takenAt': takenAt.toIso8601String(),
  };

  factory PlantPhoto.fromMap(Map<dynamic, dynamic> map) => PlantPhoto(
    file: map['file'] as String,
    takenAt: DateTime.parse(map['takenAt'] as String),
  );
}

/// One recurring job on one plant, whatever its type.
class CareItem {
  const CareItem({
    required this.plantId,
    required this.plantName,
    required this.type,
    required this.last,
    required this.intervalDays,
    required this.hour,
    required this.minute,
    this.name,
  });

  final String plantId;
  final String plantName;
  final String type;
  final String? name;
  final DateTime last;
  final int intervalDays;
  final int hour;
  final int minute;

  /// The due day, at the plant's reminder time.
  DateTime get due => DateTime(
    last.year,
    last.month,
    last.day + max(1, intervalDays),
    hour,
    minute,
  );

  /// Due counts from the start of the day, so the app and the reminder agree.
  bool isDueOn(DateTime day) => !dayOf(due).isAfter(dayOf(day));
}
