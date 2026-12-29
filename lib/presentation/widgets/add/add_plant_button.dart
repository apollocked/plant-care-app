// ignore_for_file: use_build_context_synchronously

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/logic/add_plant_viewmodel.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/permission/notfication_handler.dart';
import 'package:provider/provider.dart';

class AddPlantButton extends StatefulWidget {
  const AddPlantButton({super.key, required this.vm});
  final AddPlantViewModel vm;

  @override
  State<AddPlantButton> createState() => _AddPlantButtonState();
}

class _AddPlantButtonState extends State<AddPlantButton> {
  bool _isSaving = false;

  Future<void> _savePlant(BuildContext context) async {
    if (!widget.vm.formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final plant = await widget.vm.createPlant();
      if (mounted) {
        final PlantViewModel plantVm = context.read<PlantViewModel>();
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        final AppLocalizations loc = AppLocalizations.of(context)!;

        bool blocked = false;
        if (plant.remindersEnabled &&
            !await AwesomeNotifications().isNotificationAllowed()) {
          // The first plant gets the explanation and the system's question.
          // Later plants only get a hint: asking on every save would nag.
          blocked =
              !(plantVm.plants.isEmpty &&
                  mounted &&
                  await NotificationPermissionHandler.showPermissionDialog(
                    context,
                  ) &&
                  await plantVm.notificationService.ensurePermission());
        }

        await plantVm.addPlant(plant);
        if (mounted) {
          Navigator.of(context).pop();
        }
        if (blocked) NotificationPermissionHandler.showBlocked(messenger, loc);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.failedToSavePlant(e.toString()),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isSaving ? null : () => _savePlant(context),
        icon: _isSaving
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : const Icon(PlantIcons.addPlant, size: 22),
        label: Text(loc.savePlant),
      ),
    );
  }
}
