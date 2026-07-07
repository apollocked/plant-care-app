import 'dart:io';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/app_global.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/home_page.dart';
import 'package:plant_care_app/presentation/pages/plant_details_page.dart';
import 'package:provider/provider.dart';

const String basicChannelKey = 'basic_channel';
const String scheduledChannelKey = 'scheduled_channel';

enum PlantReminderType { water, food }

int notificationIdForPlant(String plantId, PlantReminderType type) {
  final int hash = plantId.hashCode.abs().remainder(99999);
  if (type == PlantReminderType.water) {
    return hash * 10 + 1;
  }
  return hash * 10 + 2;
}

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
  final String? plantId = receivedAction.payload?['plantId'];
  if (plantId == null || plantId.isEmpty) {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => HomePage(storageService: StorageService()),
      ),
      (route) => route.isFirst,
    );
    return;
  }
  navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => PlantDetailsPage(plantId: plantId)),
  );
}

Future<void> _markDone(ReceivedAction receivedAction) async {
  final ctx = navigatorKey.currentContext;
  if (ctx == null) return;
  final vm = ctx.read<PlantViewModel>();
  final String? plantId = receivedAction.payload?['plantId'];
  final String? reminderType = receivedAction.payload?['reminderType'];
  if (plantId == null || reminderType == null) return;
  final plant = vm.getPlantById(plantId);
  if (plant == null) return;
  if (reminderType == 'water') {
    plant.lastWateredAt = DateTime.now();
  } else {
    plant.lastFedAt = DateTime.now();
  }
  await vm.updatePlant(plant, ctx);
}

Future<void> createPlantReminderNotification({
  required BuildContext context,
  required int id,
  required String plantId,
  required String plantName,
  required PlantReminderType type,
  required int hour,
  required int minute,
}) async {
  final bool isWater = type == PlantReminderType.water;
  final l10n = AppLocalizations.of(context)!;
  final String title = isWater
      ? '${Emojis.icon_sweat_droplets} ${l10n.notifWaterTitle(plantName)}'
      : '${Emojis.plant_cactus} ${l10n.notifFeedTitle(plantName)}';

  final String body = isWater
      ? l10n.notifWaterBody(plantName)
      : l10n.notifFeedBody(plantName);

  await AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: id,
      channelKey: scheduledChannelKey,
      title: title,
      body: body,
      notificationLayout: NotificationLayout.Default,
      payload: <String, String>{'plantId': plantId, 'reminderType': type.name},
    ),
    actionButtons: [
      NotificationActionButton(
        key: 'MARK_DONE',
        label: l10n.notifActionMarkDone,
        actionType: ActionType.SilentAction,
      ),
    ],
    schedule: NotificationCalendar(
      hour: hour,
      minute: minute,
      second: 0,
      millisecond: 0,
      repeats: true,
      timeZone: await AwesomeNotifications().getLocalTimeZoneIdentifier(),
    ),
  );
}

Future<void> cancelPlantNotifications(String plantId) async {
  await AwesomeNotifications().cancel(
    notificationIdForPlant(plantId, PlantReminderType.water),
  );
  await AwesomeNotifications().cancel(
    notificationIdForPlant(plantId, PlantReminderType.food),
  );
}
