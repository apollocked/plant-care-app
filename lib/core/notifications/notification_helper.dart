import 'dart:io';
import 'dart:ui';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_care_app/core/app_global.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/services/notification_service.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/care_plan.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/home_page.dart';
import 'package:plant_care_app/presentation/pages/plant_details_page.dart';
import 'package:provider/provider.dart';

const String basicChannelKey = 'basic_channel';
const String scheduledChannelKey = 'scheduled_channel';

@pragma('vm:entry-point')
Future<void> onActionReceivedMethod(ReceivedAction receivedAction) async {
  if (receivedAction.buttonKeyPressed == 'MARK_DONE') {
    await _markDone(receivedAction);
    return;
  }
  if (receivedAction.channelKey == basicChannelKey && Platform.isIOS) {
    final int badgeCount = await AwesomeNotifications().getGlobalBadgeCounter();
    await AwesomeNotifications().setGlobalBadgeCounter(badgeCount - 1);
  }
  _open(
    _itemsIn(
      receivedAction,
    ).map((({String plantId, String type}) i) => i.plantId).toSet(),
  );
}

Set<String>? _pendingPlantIds;

/// Shows the plant a reminder is about, or Home when it covers several.
void _open(Set<String> plantIds) {
  final NavigatorState? navigator = navigatorKey.currentState;
  if (navigator == null) {
    // A tap that started the app arrives before there is a screen.
    _pendingPlantIds = plantIds;
    return;
  }
  if (plantIds.length != 1) {
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => HomePage(storageService: StorageService()),
      ),
      (route) => route.isFirst,
    );
    return;
  }
  navigator.push(
    MaterialPageRoute(
      builder: (_) => PlantDetailsPage(plantId: plantIds.first),
    ),
  );
}

/// Call after the first frame, for a reminder tap that started the app.
void openPendingNotification() {
  final Set<String>? plantIds = _pendingPlantIds;
  _pendingPlantIds = null;
  if (plantIds != null) _open(plantIds);
}

/// The care a reminder is about, as written by [createCareReminder].
List<({String plantId, String type})> _itemsIn(ReceivedAction action) =>
    <({String plantId, String type})>[
      for (final String item in (action.payload?['items'] ?? '').split(','))
        if (item.split('|') case [final String plantId, final String type])
          (plantId: plantId, type: type),
    ];

Future<void> _markDone(ReceivedAction receivedAction) async {
  Future<void> log(PlantViewModel vm) async {
    for (final ({String plantId, String type}) i in _itemsIn(receivedAction)) {
      // Other reminders still on screen may not be done yet, so leave them.
      await vm.markCareDone(i.plantId, i.type, dismissShown: false);
    }
    await vm.synced;
  }

  final BuildContext? ctx = navigatorKey.currentContext;
  await (ctx != null ? log(ctx.read<PlantViewModel>()) : whileClosed(log));
}

Future<void> _closedQueue = Future<void>.value();

/// Runs [action] on the saved plants while the app is closed: in an isolate of
/// its own, with nothing set up. One at a time, because each closes the
/// storage it opened.
Future<void> whileClosed(Future<void> Function(PlantViewModel vm) action) =>
    _closedQueue = _closedQueue.then((_) async {
      DartPluginRegistrant.ensureInitialized();
      final bool closeStorage = !Hive.isBoxOpen(StorageService.plantsBoxName);
      final StorageService storage = StorageService();
      try {
        if (closeStorage) await storage.init();
        final PlantViewModel vm = PlantViewModel(
          storage,
          NotificationService(),
        );
        await vm.loadPlants(dismissShown: false);
        await action(vm);
        await vm.synced;
      } catch (e) {
        debugPrint('Care could not be logged while the app is closed: $e');
      } finally {
        if (closeStorage) await Hive.close();
      }
    });

Future<void> createCareReminder(
  ReminderSlot slot,
  AppLocalizations l10n,
  String timeZone,
) async {
  final CareItem first = slot.items.first;
  final int plantCount = slot.items
      .map((CareItem i) => i.plantId)
      .toSet()
      .length;
  final String title;
  final String body;
  if (slot.items.length > 1) {
    title = '${Emojis.plant_potted_plant} ${l10n.notifCareTitle(plantCount)}';
    body = slot.items.map((CareItem i) => careLabel(l10n, i)).join('\n');
  } else {
    final String emoji = switch (first.type) {
      CareType.water => Emojis.icon_sweat_droplets,
      CareType.feed => Emojis.plant_cactus,
      _ => Emojis.plant_potted_plant,
    };
    title = '$emoji ${careLabel(l10n, first)}';
    body = switch (first.type) {
      CareType.water => l10n.notifWaterBody(first.plantName),
      CareType.feed => l10n.notifFeedBody(first.plantName),
      _ => l10n.notifCareTitle(1),
    };
  }

  final DateTime at = slot.at;
  await AwesomeNotifications().createNotification(
    content: NotificationContent(
      // Minutes since 1970: unique per slot and small enough for an int32.
      id: at.millisecondsSinceEpoch ~/ Duration.millisecondsPerMinute,
      channelKey: scheduledChannelKey,
      title: title,
      body: body,
      notificationLayout: slot.items.length > 1
          ? NotificationLayout.BigText
          : NotificationLayout.Default,
      payload: <String, String>{
        'items': slot.items
            .map((CareItem i) => '${i.plantId}|${i.type}')
            .join(','),
      },
    ),
    actionButtons: [
      NotificationActionButton(
        key: 'MARK_DONE',
        label: l10n.notifActionMarkDone,
        actionType: ActionType.SilentAction,
      ),
    ],
    schedule: NotificationCalendar(
      year: at.year,
      month: at.month,
      day: at.day,
      hour: at.hour,
      minute: at.minute,
      second: 0,
      millisecond: 0,
      timeZone: timeZone,
      // Without this, battery saving can hold a reminder back for hours.
      allowWhileIdle: true,
    ),
  );
}
