import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/presentation/widgets/details/delete_plant_dialog.dart';
import 'package:provider/provider.dart';

/// One plant as a countdown tile: how many days until [item] is due. A tile
/// that is due takes the colour of its job and offers to log it.
class PlantCard extends StatelessWidget {
  const PlantCard({
    super.key,
    required this.plant,
    required this.item,
    required this.onTap,
    this.wide = false,
  });

  final PlantModel plant;

  /// Null when the plant has no job of the kind the home screen is showing.
  final CareItem? item;
  final VoidCallback onTap;

  /// The first tile that is due spans the screen and spells its action out.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final CareItem? i = item;
    final DateTime now = DateTime.now();
    final bool due = i != null && i.isDueOn(now);
    final int days = i == null ? 0 : daysBetween(now, i.due);
    final Tone tone = i == null
        ? AppColors.fieldTone(theme.brightness)
        : due
        ? careTone(i.type)
        : AppColors.okTone(theme.brightness);
    final String caption = i == null
        ? loc.taskOff
        : days < 0
        ? loc.tileDaysLate(-days)
        : due
        ? loc.tileDueToday
        : loc.tileDaysLeft(days);
    final bool extra =
        i != null && i.type != CareType.water && i.type != CareType.feed;
    final String action = switch (i?.type) {
      CareType.water => loc.waterNow,
      CareType.feed => loc.feedNow,
      _ => loc.done,
    };
    final TextStyle? label = theme.textTheme.labelLarge?.copyWith(
      color: tone.fg,
    );

    return Tile(
      tone: tone,
      onTap: onTap,
      onLongPress: () => showDialog<bool>(
        context: context,
        builder: (_) =>
            DeletePlantDialog(plant: plant, vm: context.read<PlantViewModel>()),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  plant.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: tone.fg,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(i == null ? PlantIcons.task : careIcon(i.type), size: 20),
            ],
          ),
          if (extra)
            Text(
              taskName(loc, i.type, i.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(color: tone.fg),
            ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    BigNumber(
                      i == null ? '–' : '${days.abs()}',
                      size: wide ? 104 : 76,
                    ),
                    Text(caption, style: label),
                  ],
                ),
              ),
              if (due && wide)
                ConstrainedBox(
                  // Long labels wrap rather than push the number away.
                  constraints: const BoxConstraints(maxWidth: 190),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tone.fg,
                      foregroundColor: tone.bg,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => logCare(context, i),
                    child: Text(action, textAlign: TextAlign.center),
                  ),
                )
              else if (due)
                IconButton(
                  tooltip: action,
                  onPressed: () => logCare(context, i),
                  style: IconButton.styleFrom(
                    backgroundColor: tone.fg,
                    foregroundColor: tone.bg,
                    fixedSize: const Size(48, 48),
                  ),
                  icon: const Icon(PlantIcons.check, size: 24),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
