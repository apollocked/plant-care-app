import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'stat_card.dart';
import 'stat_card_data.dart';
import 'stats_details_overlay.dart';

class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.plantVm});
  final PlantViewModel plantVm;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final Brightness b = Theme.of(context).brightness;
    final Tone quiet = AppColors.fieldTone(b);
    final int total = plantVm.plants.length;
    final int needWater = plantVm.plants.where((p) => p.needsWaterNow).length;
    final int needFood = plantVm.plants.where((p) => p.needsFoodNow).length;
    final int happy =
        total -
        plantVm.plants.where((p) => p.needsWaterNow || p.needsFoodNow).length;
    String percentageOf(int count) =>
        total > 0 ? ((count / total) * 100).toStringAsFixed(0) : '0';

    // A chip takes its colour only while it has something to say.
    final List<StatCardData> cards = <StatCardData>[
      StatCardData(
        value: '$total',
        label: loc.statTotal,
        icon: PlantIcons.plant,
        tone: quiet,
        description: loc.statTotalDesc,
        details: <String>[
          loc.statTotalDetailHealthy(happy),
          loc.statTotalDetailWater(needWater),
          loc.statTotalDetailFood(needFood),
        ],
      ),
      StatCardData(
        value: '$happy',
        label: loc.statHealthy,
        icon: PlantIcons.heart,
        tone: happy > 0 ? AppColors.okTone(b) : quiet,
        description: loc.statHealthyDesc(percentageOf(happy)),
        details: <String>[loc.statHealthyDetail],
      ),
      StatCardData(
        value: '$needWater',
        label: loc.statWater,
        icon: PlantIcons.water,
        tone: needWater > 0 ? AppColors.waterTone : quiet,
        description: loc.statWaterDesc(percentageOf(needWater)),
        details: <String>[loc.statWaterDetailTap, loc.statWaterDetailConsider],
      ),
      StatCardData(
        value: '$needFood',
        label: loc.statFeed,
        icon: PlantIcons.feed,
        tone: needFood > 0 ? AppColors.foodTone : quiet,
        description: loc.statFeedDesc(percentageOf(needFood)),
        details: <String>[loc.statFeedDetailWeakened, loc.statFeedDetailFollow],
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < cards.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                value: cards[i].value,
                label: cards[i].label,
                icon: cards[i].icon,
                tone: cards[i].tone,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => StatsDetailsOverlay(card: cards[i]),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
