import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/care_plan.dart';

class WidgetManager {
  /// The widget classes in android/.../CareWidgets.kt.
  static const List<String> _widgets = <String>[
    'MyWidgetProvider',
    'NextWidget',
    'TodayWidget',
    'DoneWidget',
    'PlantWidget',
    'WeekWidget',
    'StreakWidget',
    'PhotoWidget',
    'ShortcutWidget',
  ];

  /// Hands the plants to the home screen widgets, which draw themselves.
  /// Works without a screen too, for care logged while the app is closed.
  static Future<bool> updateHomeScreenWidget(List<PlantModel> plants) async {
    try {
      final StorageService storage = StorageService();
      await HomeWidget.saveWidgetData<String>(
        'care_data',
        jsonEncode(
          widgetData(
            plants,
            DateTime.now(),
            language: storage.getLanguage() ?? 'en',
            theme: storage.getThemeMode(),
            photoPath: (String file) => storage.photoFile(file).path,
          ),
        ),
      );
      for (final String name in _widgets) {
        await HomeWidget.updateWidget(
          qualifiedAndroidName: 'com.apollo.plant_care.$name',
        );
      }
      return true;
    } catch (e) {
      debugPrint('Home screen widgets were not updated: $e');
      return false;
    }
  }
}
