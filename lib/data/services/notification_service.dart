import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/notifications/notification_helper.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/care_plan.dart';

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
            channelDescription: 'Reminders on the days a plant needs care',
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

  /// Asks for permission if needed. False means reminders are still blocked.
  Future<bool> ensurePermission() async {
    final AwesomeNotifications notifications = AwesomeNotifications();
    return await notifications.isNotificationAllowed() ||
        await notifications.requestPermissionToSendNotifications();
  }

  Future<void> _queue = Future<void>.value();

  /// Replaces every pending reminder with a fresh plan for [plants]. Calls run
  /// one after another so two quick changes cannot mix their reminders.
  Future<void> reschedule(
    List<PlantModel> plants,
    String languageCode, {
    bool dismissShown = true,
  }) => _queue = _queue.then((_) async {
    try {
      final AwesomeNotifications notifications = AwesomeNotifications();
      // Also clears the daily repeating reminders of older app versions.
      await notifications.cancelAllSchedules();
      if (dismissShown) await notifications.dismissAllNotifications();
      final String timeZone = await notifications.getLocalTimeZoneIdentifier();
      final AppLocalizations l10n = lookupAppLocalizations(
        Locale(languageCode),
      );
      for (final ReminderSlot slot in planReminders(plants, DateTime.now())) {
        await createCareReminder(slot, l10n, timeZone);
      }
    } catch (e) {
      debugPrint('Failed to reschedule plant reminders: $e');
    }
  });
}
