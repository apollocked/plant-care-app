import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/details/edit_schedule_dialog.dart';
import 'package:plant_care_app/presentation/widgets/details/notification_toggle.dart';
import 'package:plant_care_app/presentation/widgets/details/schedule_components.dart';
import 'package:plant_care_app/presentation/widgets/details/tasks_card.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';

class ScheduleTab extends StatelessWidget {
  const ScheduleTab({super.key, required this.plant, required this.vm});
  final PlantModel plant;
  final PlantViewModel vm;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    void edit() => showDialog<void>(
      context: context,
      builder: (_) => EditScheduleDialog(plant: plant, vm: vm),
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        children: <Widget>[
          _ScheduleCard(
            title: loc.scheduleCardIntervals,
            onEdit: edit,
            children: <Widget>[
              ScheduleRow(
                type: CareType.water,
                label: loc.scheduleWatering,
                value: intervalLabel(loc, plant.waterIntervalDays),
              ),
              ScheduleRow(
                type: CareType.feed,
                label: loc.scheduleFeeding,
                value: intervalLabel(loc, plant.feedIntervalDays),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ScheduleCard(
            title: loc.scheduleCardReminders,
            onEdit: edit,
            children: <Widget>[
              ScheduleRow(
                type: CareType.water,
                label: loc.scheduleWaterReminder,
                value: plant.waterReminderTime.format(context),
              ),
              ScheduleRow(
                type: CareType.feed,
                label: loc.scheduleFeedReminder,
                value: plant.feedReminderTime.format(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ScheduleCard(
            title: loc.scheduleCardUpcoming,
            children: <Widget>[
              UpcomingDateRow(
                type: CareType.water,
                label: loc.scheduleNextWatering,
                date: plant.nextWaterDue,
                isOverdue: plant.needsWaterNow,
              ),
              UpcomingDateRow(
                type: CareType.feed,
                label: loc.scheduleNextFeeding,
                date: plant.nextFoodDue,
                isOverdue: plant.needsFoodNow,
              ),
            ],
          ),
          const SizedBox(height: 10),
          TasksCard(plant: plant, vm: vm),
          const SizedBox(height: 10),
          NotificationToggleCard(plant: plant, vm: vm),
        ],
      ),
    );
  }
}

/// A titled block of schedule rows, with a pencil when it can be edited.
class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.title,
    required this.children,
    this.onEdit,
  });
  final String title;
  final List<Widget> children;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (onEdit != null)
                IconButton(
                  tooltip: AppLocalizations.of(context)!.editCareSchedule,
                  onPressed: onEdit,
                  icon: const Icon(PlantIcons.edit, size: 20),
                )
              else
                const SizedBox(height: 48),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
