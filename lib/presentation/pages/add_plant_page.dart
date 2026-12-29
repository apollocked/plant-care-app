import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/presentation/widgets/add/identity_section.dart';
import 'package:plant_care_app/presentation/widgets/add/library_section.dart';
import 'package:plant_care_app/presentation/widgets/add/schedule_section.dart';
import 'package:plant_care_app/presentation/widgets/add/reminder_section.dart';
import 'package:plant_care_app/presentation/widgets/add/add_plant_button.dart';
import 'package:plant_care_app/logic/add_plant_viewmodel.dart';
import 'package:provider/provider.dart';

class AddPlantPage extends StatelessWidget {
  const AddPlantPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return ChangeNotifierProvider(
      create: (_) => AddPlantViewModel(),
      child: Scaffold(
        appBar: AppBar(title: Text(loc.addNewPlant)),
        body: const _BuilderContent(),
      ),
    );
  }
}

class _BuilderContent extends StatelessWidget {
  const _BuilderContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<AddPlantViewModel>(
      builder: (ctx, vm, _) => SafeArea(
        child: Form(
          key: vm.formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              children: [
                LibrarySection(vm: vm),
                const SizedBox(height: 24),
                PlantIdentitySection(
                  nameCtrl: vm.nameCtrl,
                  speciesCtrl: vm.speciesCtrl,
                ),
                const SizedBox(height: 28),
                CareScheduleSection(
                  waterDaysCtrl: vm.waterDaysCtrl,
                  feedDaysCtrl: vm.feedDaysCtrl,
                  waterUnitIsWeeks: vm.waterUnitIsWeeks,
                  feedUnitIsWeeks: vm.feedUnitIsWeeks,
                  onWaterUnitChanged: vm.setWaterUnit,
                  onFeedUnitChanged: vm.setFeedUnit,
                ),
                const SizedBox(height: 28),
                ReminderSection(
                  remindersEnabled: vm.remindersEnabled,
                  waterTime: vm.waterTime,
                  feedTime: vm.feedTime,
                  onToggleReminders: vm.toggleReminders,
                  onPickWaterTime: () => _pickTime(context, vm, true),
                  onPickFeedTime: () => _pickTime(context, vm, false),
                ),
                const SizedBox(height: 28),
                AddPlantButton(vm: vm),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    AddPlantViewModel vm,
    bool isWater,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isWater ? vm.waterTime : vm.feedTime,
    );
    if (picked != null) {
      isWater ? vm.updateWaterTime(picked) : vm.updateFeedTime(picked);
    }
  }
}
