import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:plant_care_app/core/app_global.dart';
import 'package:plant_care_app/core/notifications/notification_helper.dart';
import 'package:plant_care_app/data/services/widget_installer_service.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/add_plant_page.dart';
import 'package:plant_care_app/presentation/pages/doctor_page.dart';
import 'package:plant_care_app/presentation/pages/plant_details_page.dart';
import 'package:plant_care_app/presentation/pages/today_page.dart';

/// Connects the home screen widgets to the running app. Call after the first
/// frame.
Future<void> connectWidgets(PlantViewModel vm) async {
  try {
    WidgetInstallerService.listen(() => applyWidgetDone(vm));
    HomeWidget.widgetClicked.listen(openWidgetLink, onError: (_) {});
    await HomeWidget.registerInteractivityCallback(onWidgetDone);
    openWidgetLink(await HomeWidget.initiallyLaunchedFromHomeWidget());
    await applyWidgetDone(vm);
  } catch (e) {
    debugPrint('Home screen widgets are not available: $e');
  }
}

/// Opens the page a widget was tapped for, such as plantcare://today.
void openWidgetLink(Uri? link) {
  final Widget? page = switch (link?.host) {
    'today' => const TodayPage(),
    'add' => const AddPlantPage(),
    'doctor' => const DoctorPage(),
    'plant' => PlantDetailsPage(plantId: link!.queryParameters['id'] ?? ''),
    _ => null,
  };
  final NavigatorState? navigator = navigatorKey.currentState;
  if (page == null || navigator == null) return;
  // A second tap on the same widget must not open its page twice.
  String? open;
  navigator.popUntil((Route<dynamic> route) {
    open = route.settings.name;
    return true;
  });
  if (open == '$link') return;
  navigator.push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: '$link'),
      builder: (_) => page,
    ),
  );
}

/// Logs the care ticked off on a widget since the last time.
///
/// Android keeps each tap until the running app has stored it. The background
/// isolate passes [forget] false: if the app was opened at the same moment, it
/// has loaded the plants without this care and must be able to add it itself.
Future<void> applyWidgetDone(PlantViewModel vm, {bool forget = true}) async {
  final String done =
      await HomeWidget.getWidgetData<String>('widget_done') ?? '';
  if (done.isEmpty) return;
  for (final String tap in done.split(',')) {
    if (tap.split('|') case [final String id, final String type, final at]) {
      await vm.markCareDone(
        id,
        type,
        at: DateTime.fromMillisecondsSinceEpoch(int.parse(at)),
        dismissShown: false,
      );
    }
  }
  await vm.synced;
  if (forget) await WidgetInstallerService.doneApplied(done);
}

/// A Done tap on a widget while the app is closed.
@pragma('vm:entry-point')
Future<void> onWidgetDone(Uri? _) =>
    whileClosed((PlantViewModel vm) => applyWidgetDone(vm, forget: false));
