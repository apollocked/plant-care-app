import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'form_helpers.dart';
import 'time_tile.dart';

class ReminderSection extends StatelessWidget {
  const ReminderSection({
    super.key,
    required this.remindersEnabled,
    required this.waterTime,
    required this.feedTime,
    required this.onToggleReminders,
    required this.onPickWaterTime,
    required this.onPickFeedTime,
  });

  final bool remindersEnabled;
  final TimeOfDay waterTime;
  final TimeOfDay feedTime;
  final ValueChanged<bool> onToggleReminders;
  final VoidCallback onPickWaterTime;
  final VoidCallback onPickFeedTime;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: FormSectionHeader(label: loc.sectionReminders)),
            Semantics(
              label: loc.sectionReminders,
              child: Switch(
                value: remindersEnabled,
                onChanged: onToggleReminders,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (remindersEnabled) ...<Widget>[
          TimeTile(
            type: CareType.water,
            label: loc.labelWateringReminder,
            time: waterTime,
            onTap: onPickWaterTime,
          ),
          const SizedBox(height: 8),
          TimeTile(
            type: CareType.feed,
            label: loc.labelFeedingReminder,
            time: feedTime,
            onTap: onPickFeedTime,
          ),
        ] else
          Text(
            loc.remindersDisabled,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
      ],
    );
  }
}
