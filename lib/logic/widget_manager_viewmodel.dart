import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/core/theme/app_theme.dart';
import 'package:plant_care_app/logic/care_plan.dart';
import 'package:plant_care_app/logic/language_viewmodel.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/core/app_global.dart';
import 'package:plant_care_app/presentation/widgets/home_screen_widget/plant_widget_canvas.dart';
import 'package:provider/provider.dart';

class WidgetManager {
  static const String _androidWidgetName = 'MyWidgetProvider';
  static const String _iosWidgetName = 'MyWidgetExtension';
  static const String _widgetKey = 'widget_image_path';
  static const String _scheduleKey = 'widget_schedule';

  /// Draws the pictures; tests replace it.
  @visibleForTesting
  static Future<bool> Function(
    List<PlantModel> plants,
    bool Function() isNewest,
  )
  draw = _draw;

  static Future<bool>? _running;
  static List<PlantModel> _plants = const <PlantModel>[];
  static int _run = 0;

  /// One run at a time, and the newest plants are drawn last: runs that
  /// overlap would mix their pictures under the same keys. Every caller gets
  /// the result of that last run.
  static Future<bool> updateHomeScreenWidget(List<PlantModel> plants) {
    _plants = plants;
    _run++;
    return _running ??= _drawNewest();
  }

  static Future<bool> _drawNewest() async {
    try {
      bool ok;
      int run;
      do {
        run = _run;
        ok = await draw(_plants, () => run == _run);
      } while (run != _run);
      return ok;
    } finally {
      _running = null;
    }
  }

  static Future<bool> _draw(
    List<PlantModel> plants,
    bool Function() isNewest,
  ) async {
    try {
      debugPrint('🎨 Widget: Starting widget creation...');
      final context = navigatorKey.currentContext;
      if (context == null) {
        debugPrint('❌ Widget: No context available');
        return false;
      }

      // Read the settings themselves: right after a language or theme change
      // the widget tree still holds the old ones.
      final locale = context.read<LanguageService>().locale;
      final l10n = lookupAppLocalizations(locale);
      final ThemeData theme = context.read<ThemeViewModel>().isDarkMode
          ? AppTheme.darkTheme
          : AppTheme.lightTheme;
      debugPrint('🎨 Widget: Using locale: ${locale.languageCode}');

      // The widget is a saved picture and cannot count by itself. So that it
      // stays right while the app is closed, one picture is drawn for today
      // and one for each coming day on which the numbers change; the Android
      // side shows the newest one whose day has started.
      final List<String> schedule = <String>[];
      for (final day in widgetDays(plants, DateTime.now())) {
        if (!isNewest()) return false; // a newer run draws everything again
        final String key = schedule.isEmpty
            ? _widgetKey
            : '${_widgetKey}_${schedule.length}';
        await HomeWidget.renderFlutterWidget(
          Theme(
            data: theme,
            child: PlantWidgetCanvas(
              total: plants.length,
              happy: day.happy,
              needWater: day.needWater,
              needFood: day.needFood,
              locale: locale,
              textMyPlants: l10n.myPlants,
              textTotal: l10n.statTotal,
              textHealthy: l10n.statHealthy,
              textWater: l10n.statWater,
              textFeed: l10n.statFeed,
            ),
          ),
          key: key,
          logicalSize: const Size(360, 180),
          pixelRatio: 3.0,
        );
        schedule.add('${day.from.millisecondsSinceEpoch}:$key');
      }
      await HomeWidget.saveWidgetData<String>(_scheduleKey, schedule.join(','));

      debugPrint('✅ Widget: Rendered ${schedule.length} day(s)');

      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
        iOSName: _iosWidgetName,
      );

      debugPrint('✅ Widget: Updated successfully on phone');
      return true;
    } catch (e) {
      debugPrint('❌ Widget Error: Failed to sync widget: $e');
      debugPrint('❌ Stack trace: ${StackTrace.current}');
      return false;
    }
  }
}
