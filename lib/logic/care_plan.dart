import 'dart:math';

import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';

/// One notification: everything due at the same day and time.
class ReminderSlot {
  const ReminderSlot(this.at, this.items);
  final DateTime at;
  final List<CareItem> items;
}

/// The next reminders, only for days when something is due. Care that stays
/// undone is due again every following day.
///
/// shortcut: plans [limit] reminders ahead because iOS keeps at most 64. They
/// are planned again on every launch and care action; if people stay away long
/// enough to run out, add a background refresh.
List<ReminderSlot> planReminders(
  Iterable<PlantModel> plants,
  DateTime now, {
  int limit = 60,
}) {
  final List<CareItem> items = <CareItem>[
    for (final PlantModel p in plants)
      if (p.remindersEnabled) ...p.careItems,
  ];
  final List<ReminderSlot> slots = <ReminderSlot>[];
  for (int d = 0; d <= 366 && slots.length < limit; d++) {
    final DateTime day = DateTime(now.year, now.month, now.day + d);
    final Map<int, List<CareItem>> byMinute = <int, List<CareItem>>{};
    for (final CareItem i in items) {
      if (i.isDueOn(day)) {
        (byMinute[i.hour * 60 + i.minute] ??= <CareItem>[]).add(i);
      }
    }
    for (final int m in byMinute.keys.toList()..sort()) {
      final DateTime at = DateTime(day.year, day.month, day.day, 0, m);
      if (at.isAfter(now)) slots.add(ReminderSlot(at, byMinute[m]!));
    }
  }
  return slots.take(limit).toList();
}

/// Jobs a plant sitter should not be asked to do.
const Set<String> _notForSitters = <String>{
  CareType.rotate,
  CareType.wipe,
  CareType.repot,
};

/// Care needed from [start] to [end] inclusive, by day. Assumes everything due
/// before [start] is done on the day it is due, or today if it is overdue.
Map<DateTime, List<CareItem>> holidayVisits(
  Iterable<PlantModel> plants,
  DateTime start,
  DateTime end,
  DateTime today,
) {
  final Map<DateTime, List<CareItem>> visits = <DateTime, List<CareItem>>{};
  for (final PlantModel p in plants) {
    for (final CareItem i in p.careItems) {
      if (_notForSitters.contains(i.type)) continue;
      DateTime day = dayOf(i.due);
      if (day.isBefore(dayOf(today))) day = dayOf(today);
      while (!day.isAfter(dayOf(end))) {
        if (!day.isBefore(dayOf(start))) {
          (visits[day] ??= <CareItem>[]).add(i);
        }
        day = DateTime(day.year, day.month, day.day + max(1, i.intervalDays));
      }
    }
  }
  return <DateTime, List<CareItem>>{
    for (final DateTime d in visits.keys.toList()..sort()) d: visits[d]!,
  };
}

/// How many times a plant was watered in the last [overwaterWindow] days, if
/// that is more often than [suggestedDays] allows; otherwise null.
const int overwaterWindow = 21;

int? overwateredCount(PlantModel plant, int suggestedDays, DateTime now) {
  final int count = plant.log
      .where(
        (CareEntry e) =>
            e.type == CareType.water &&
            daysBetween(e.at, now) < overwaterWindow,
      )
      .length;
  return count > (overwaterWindow / max(1, suggestedDays)).ceil()
      ? count
      : null;
}
