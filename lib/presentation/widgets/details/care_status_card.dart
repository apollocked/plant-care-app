import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

/// A tank for one job: the days left as a heavy number, over a level that
/// drains as the due day comes closer. Once due, the whole tank takes the
/// job's colour.
class CareStatusCard extends StatelessWidget {
  const CareStatusCard({
    super.key,
    required this.item,
    required this.title,
    required this.lastActionLabel,
    required this.nextDueLabel,
    required this.intervalLabel,
  });

  final CareItem item;
  final String title;
  final String lastActionLabel;
  final String nextDueLabel;
  final String intervalLabel;

  /// How much of the interval is still left, from 1 (just done) to 0 (due).
  double _level(DateTime now) {
    final int total = item.due.difference(item.last).inMilliseconds;
    if (total <= 0) return 0;
    final int elapsed = now.difference(item.last).inMilliseconds;
    return (1 - elapsed / total).clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final DateTime now = DateTime.now();
    final bool due = item.isDueOn(now);
    final int days = daysBetween(now, item.due);
    final Tone job = careTone(item.type);
    final Tone tone = due ? job : AppColors.fieldTone(theme.brightness);
    // One colour for every line: the level behind them changes shade.
    TextStyle? on(TextStyle? s) => s?.copyWith(color: tone.fg);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: ColoredBox(color: tone.bg)),
          if (!due)
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.bottomCenter,
                heightFactor: _level(now),
                child: ColoredBox(
                  color: job.bg.withValues(
                    alpha: item.type == CareType.water ? 0.2 : 0.4,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(careIcon(item.type), size: 20, color: tone.fg),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(title, style: on(theme.textTheme.titleSmall)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                BigNumber('${days.abs()}', size: 76, color: tone.fg),
                Text(
                  days < 0
                      ? loc.tileDaysLate(-days)
                      : due
                      ? loc.tileDueToday
                      : loc.tileDaysLeft(days),
                  style: on(theme.textTheme.labelLarge),
                ),
                const SizedBox(height: 12),
                Text(lastActionLabel, style: on(theme.textTheme.bodySmall)),
                Text(nextDueLabel, style: on(theme.textTheme.bodySmall)),
                const SizedBox(height: 4),
                Text(
                  intervalLabel,
                  style: on(
                    theme.textTheme.labelMedium,
                  )?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
