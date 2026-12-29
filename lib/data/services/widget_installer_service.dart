import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A widget people can add, with its name and description in the app language.
typedef HomeScreenWidget = ({String name, String label, String description});

class WidgetInstallerService {
  static const MethodChannel _channel = MethodChannel(
    'com.apollo.plant_care/widget',
  );

  /// Every widget the app offers; none on platforms without them.
  static Future<List<HomeScreenWidget>> widgets(String language) async {
    try {
      final List<Map<dynamic, dynamic>> all =
          await _channel.invokeListMethod<Map<dynamic, dynamic>>(
            'widgets',
            language,
          ) ??
          const <Map<dynamic, dynamic>>[];
      return <HomeScreenWidget>[
        for (final Map<dynamic, dynamic> w in all)
          (
            name: w['name'] as String,
            label: w['label'] as String,
            description: w['description'] as String,
          ),
      ];
    } catch (e) {
      debugPrint('No home screen widgets here: $e');
      return const <HomeScreenWidget>[];
    }
  }

  /// True only when the launcher is now asking the user where to put it.
  static Future<bool> addWidgetToHomeScreen(String name) async {
    try {
      return await _channel.invokeMethod<bool>('addWidgetToHomeScreen', name) ??
          false;
    } catch (e) {
      debugPrint('The widget could not be added: $e');
      return false;
    }
  }

  /// Calls [onDone] when Done is tapped on a widget while the app is running.
  static void listen(Future<void> Function() onDone) =>
      _channel.setMethodCallHandler((MethodCall call) async {
        if (call.method == 'widgetDone') await onDone();
      });

  /// Lets Android forget the taps in [done], which are now in the storage.
  static Future<void> doneApplied(String done) =>
      _channel.invokeMethod<void>('widgetDoneApplied', done);
}
