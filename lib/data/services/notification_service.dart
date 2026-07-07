import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/notifications/notification_helper.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/plant_model.dart';

class NotificationService {
  Future<void> initialize() async {
    await AwesomeNotifications()
        .initialize('resource://drawable/res_notification_app_icon', [
          NotificationChannel(
            channelKey: basicChannelKey,
            channelName: 'Basic notifications',
            channelDescription: 'General plant notifications',
            defaultColor: AppColors.primaryGreen,
            importance: NotificationImportance.Max,
            enableVibration: true,
            playSound: true,
            soundSource: 'resource://raw/res_custom_notification',
            channelShowBadge: true,
          ),
          NotificationChannel(
            channelKey: scheduledChannelKey,
            channelName: 'Scheduled notifications',
            channelDescription: 'Daily plant reminders',
            defaultColor: AppColors.primaryGreen,
            importance: NotificationImportance.Max,
            enableVibration: true,
            playSound: true,
            soundSource: 'resource://raw/res_custom_notification',
            channelShowBadge: true,
          ),
        ]);

    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
    );
  }

  Future<void> ensurePermission() async {
    final bool allowed = await AwesomeNotifications().isNotificationAllowed();
    if (!allowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  }

  Future<void> scheduleDailyWaterReminder(
    PlantModel plant,
    BuildContext context,
  ) async {
    await createPlantReminderNotification(
      id: notificationIdForPlant(plant.id, PlantReminderType.water),
      plantId: plant.id,
      plantName: plant.name,
      type: PlantReminderType.water,
      hour: plant.waterReminderHour,
      minute: plant.waterReminderMinute,
      context: context,
    );
  }

  Future<void> scheduleDailyFeedReminder(
    PlantModel plant,
    BuildContext context,
  ) async {
    await createPlantReminderNotification(
      context: context,
      id: notificationIdForPlant(plant.id, PlantReminderType.food),
      plantId: plant.id,
      plantName: plant.name,
      type: PlantReminderType.food,
      hour: plant.feedReminderHour,
      minute: plant.feedReminderMinute,
    );
  }

  Future<void> cancelPlantReminders(String plantId) async {
    await cancelPlantNotifications(plantId);
  }
}
