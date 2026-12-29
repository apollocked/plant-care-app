import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/presentation/widgets/care/plant_avatar.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

/// The plant page's heading: the name in the largest type, the species, how
/// the plant is doing, and its picture.
class PlantHeroCard extends StatelessWidget {
  const PlantHeroCard({super.key, required this.plant});
  final PlantModel plant;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final Brightness b = theme.brightness;
    final int waiting =
        (plant.needsWaterNow ? 1 : 0) + (plant.needsFoodNow ? 1 : 0);
    final (String health, Tone healthTone) = switch (waiting) {
      0 => (loc.healthThriving2, AppColors.okTone(b)),
      1 => (loc.healthNeedsCare2, AppColors.foodTone),
      _ => (loc.healthUrgent2, AppColors.alertTone(b)),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                plant.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineLarge,
              ),
              const SizedBox(height: 2),
              Text(
                plant.species?.isNotEmpty == true
                    ? plant.species!
                    : loc.unknownSpecies,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  Pill(label: health, tone: healthTone),
                  Pill(
                    label: plant.remindersEnabled
                        ? loc.remindersOn
                        : loc.remindersOff,
                    icon: plant.remindersEnabled
                        ? PlantIcons.bell
                        : PlantIcons.bellOff,
                    tone: AppColors.fieldTone(b),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        PlantAvatar(plant: plant, size: 84),
      ],
    );
  }
}
