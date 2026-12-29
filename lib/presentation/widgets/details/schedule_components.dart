import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';

/// A job's icon, a label and its value, such as "Watering · Every 7 days".
class ScheduleRow extends StatelessWidget {
  const ScheduleRow({
    super.key,
    required this.type,
    required this.label,
    required this.value,
  });

  final String type;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          CareIconBox(type: type),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: text.bodyMedium)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: text.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class UpcomingDateRow extends StatelessWidget {
  const UpcomingDateRow({
    super.key,
    required this.type,
    required this.label,
    required this.date,
    required this.isOverdue,
  });

  final String type;
  final String label;
  final DateTime date;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final Color late = AppColors.readable(AppColors.error, theme.brightness);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          CareIconBox(type: type),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  // A date already passed is not "next" any more.
                  isOverdue ? loc.wasDue : label,
                  style: theme.textTheme.bodyMedium,
                ),
                if (isOverdue)
                  Text(
                    loc.overdue,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: late,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              dateTimeLabel(context, date),
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall?.copyWith(
                color: isOverdue ? late : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
