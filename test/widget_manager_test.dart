import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/widget_manager_viewmodel.dart';

List<PlantModel> plants(int count) => <PlantModel>[
  for (int i = 0; i < count; i++)
    PlantModel(
      id: '$i',
      name: 'Plant $i',
      waterIntervalDays: 3,
      feedIntervalDays: 30,
      waterReminderHour: 9,
      waterReminderMinute: 0,
      feedReminderHour: 10,
      feedReminderMinute: 0,
    ),
];

void main() {
  final original = WidgetManager.draw;
  tearDown(() => WidgetManager.draw = original);

  // Runs that overlap would mix their pictures under the same keys.
  test(
    'widget updates run one at a time and the newest is the one kept',
    () async {
      final Completer<void> gate = Completer<void>();
      final List<int> kept = <int>[];
      int active = 0, mostAtOnce = 0;
      WidgetManager.draw =
          (List<PlantModel> list, bool Function() isNewest) async {
            mostAtOnce = max(mostAtOnce, ++active);
            if (list.length == 1) await gate.future;
            if (isNewest()) kept.add(list.length);
            active--;
            return true;
          };

      final Future<bool> first = WidgetManager.updateHomeScreenWidget(
        plants(1),
      );
      final Future<bool> second = WidgetManager.updateHomeScreenWidget(
        plants(2),
      );
      final Future<bool> third = WidgetManager.updateHomeScreenWidget(
        plants(3),
      );
      await pumpEventQueue();
      gate.complete();

      // Every caller hears how the newest run went.
      expect(
        await Future.wait(<Future<bool>>[first, second, third]),
        everyElement(isTrue),
      );
      expect(mostAtOnce, 1);
      expect(kept, <int>[3]);
    },
  );
}
