import 'package:flutter_test/flutter_test.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/care_plan.dart';

final DateTime now = DateTime(2026, 12, 29, 8);

PlantModel plant({
  String id = '1',
  int water = 14,
  int feed = 30,
  DateTime? watered,
  DateTime? fed,
  int feedHour = 10,
  bool reminders = true,
  List<CareTask>? tasks,
  List<CareEntry>? log,
}) => PlantModel(
  id: id,
  name: 'Plant $id',
  waterIntervalDays: water,
  feedIntervalDays: feed,
  waterReminderHour: 9,
  waterReminderMinute: 0,
  feedReminderHour: feedHour,
  feedReminderMinute: 0,
  lastWateredAt: watered ?? now,
  lastFedAt: fed ?? now,
  remindersEnabled: reminders,
  tasks: tasks,
  log: log,
);

void main() {
  group('CareItem', () {
    test('watered in the evening is due from the start of the due day', () {
      final item = plant(
        water: 7,
        watered: DateTime(2026, 12, 22, 21),
      ).waterItem;
      expect(item.due, DateTime(2026, 12, 29, 9));
      expect(item.isDueOn(DateTime(2026, 12, 28, 23, 59)), isFalse);
      expect(item.isDueOn(DateTime(2026, 12, 29)), isTrue);
    });
  });

  group('planReminders', () {
    test('is silent until the due day, then daily until done', () {
      final slots = planReminders([plant()], now, limit: 3);
      expect(slots.map((s) => s.at), [
        DateTime(2027, 1, 12, 9),
        DateTime(2027, 1, 13, 9),
        DateTime(2027, 1, 14, 9),
      ]);
    });

    test('groups care that shares a day and time, across plants', () {
      final old = DateTime(2026, 11, 1);
      final slots = planReminders([
        plant(watered: old),
        plant(id: '2', watered: old, fed: old, feedHour: 9),
      ], now);
      expect(slots.first.at, DateTime(2026, 12, 29, 9));
      expect(slots.first.items, hasLength(3));
    });

    test('skips times already past today and plants with reminders off', () {
      final old = DateTime(2026, 11, 1);
      final late = DateTime(2026, 12, 29, 9, 30);
      expect(
        planReminders([plant(watered: old)], late).first.at,
        DateTime(2026, 12, 30, 9),
      );
      expect(
        planReminders([plant(watered: old, reminders: false)], now),
        isEmpty,
      );
    });

    test('stays under the iOS limit with unique, ordered times', () {
      final old = DateTime(2026, 11, 1);
      final slots = planReminders([
        for (int i = 0; i < 9; i++)
          plant(id: '$i', watered: old, fed: old, feedHour: 10 + i),
      ], now);
      expect(slots, hasLength(60));
      for (int i = 1; i < slots.length; i++) {
        expect(slots[i].at.isAfter(slots[i - 1].at), isTrue);
      }
    });
  });

  group('holidayVisits', () {
    test('counts on from care done before leaving', () {
      final visits = holidayVisits(
        [plant(water: 7, watered: DateTime(2026, 12, 20))],
        DateTime(2027, 1, 2),
        DateTime(2027, 1, 12),
        now,
      );
      // Overdue, so done today (29 Dec), then every 7 days.
      expect(visits.keys, [DateTime(2027, 1, 5), DateTime(2027, 1, 12)]);
    });

    test('leaves out jobs a sitter should not do, and survives a zero '
        'interval', () {
      final visits = holidayVisits(
        [
          plant(
            water: 0,
            tasks: [
              CareTask(id: CareType.repot, intervalDays: 1, lastDoneAt: now),
              CareTask(id: CareType.mist, intervalDays: 1, lastDoneAt: now),
            ],
          ),
        ],
        DateTime(2027, 1, 2),
        DateTime(2027, 1, 2),
        now,
      );
      expect(visits.values.single.map((i) => i.type), [
        CareType.water,
        CareType.mist,
      ]);
    });
  });

  test('overwateredCount flags only watering beyond the schedule', () {
    List<CareEntry> every(int days) => [
      for (int d = 0; d < 60; d += days)
        CareEntry(
          type: CareType.water,
          at: DateTime(now.year, now.month, now.day - d, 9),
        ),
    ];
    expect(overwateredCount(plant(log: every(7)), 7, now), isNull);
    expect(overwateredCount(plant(log: every(14)), 14, now), isNull);
    expect(overwateredCount(plant(log: every(7)), 14, now), 3);
  });

  group('widgetDays', () {
    test('has today, then only the days on which the numbers change', () {
      final DateTime now = DateTime(2027, 1, 10, 15);
      final days = widgetDays(
        [
          // Watered today, every 3 days: due from the 13th.
          plant(id: 'a', watered: now, fed: now, water: 3),
          // Overdue since the 9th.
          plant(id: 'b', watered: DateTime(2027, 1, 2), fed: now, water: 7),
        ],
        now,
      );
      expect(days.map((d) => d.from), [
        DateTime(2027, 1, 10),
        DateTime(2027, 1, 13),
      ]);
      expect(days.first.needWater, 1);
      expect(days.first.happy, 1);
      expect(days.last.needWater, 2);
      expect(days.last.happy, 0);
    });

    test('an empty garden still has a picture for today', () {
      expect(widgetDays(const [], DateTime(2027, 1, 10)).single.happy, 0);
    });
  });
}
