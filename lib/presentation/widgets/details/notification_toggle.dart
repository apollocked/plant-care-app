import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/permission/notfication_handler.dart';

class NotificationToggleCard extends StatelessWidget {
  const NotificationToggleCard({
    super.key,
    required this.plant,
    required this.vm,
  });

  final PlantModel plant;
  final PlantViewModel vm;

  Future<void> _toggle(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final loc = AppLocalizations.of(context)!;
    plant.remindersEnabled = !plant.remindersEnabled;
    await vm.updatePlant(plant);
    if (plant.remindersEnabled &&
        !await vm.notificationService.ensurePermission()) {
      NotificationPermissionHandler.showBlocked(messenger, loc);
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          plant.remindersEnabled
              ? loc.snackRemindersOn(plant.name)
              : loc.snackRemindersOff(plant.name),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final bool on = plant.remindersEnabled;
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(on ? PlantIcons.bell : PlantIcons.bellOff, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.pushReminders,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
                // Asked on every build, so it is right again after a visit to
                // the system settings.
                FutureBuilder<bool>(
                  future: AwesomeNotifications().isNotificationAllowed(),
                  builder:
                      (BuildContext context, AsyncSnapshot<bool> allowed) =>
                          Text(
                            !on
                                ? loc.tapToEnableNotifications
                                : allowed.data == false
                                ? loc.notificationsBlocked
                                : loc.notificationsActive,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                ),
              ],
            ),
          ),
          Switch(value: on, onChanged: (_) => _toggle(context)),
        ],
      ),
    );
  }
}
