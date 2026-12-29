import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/plant_library.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/presentation/pages/doctor_page.dart';
import 'package:plant_care_app/presentation/widgets/care/species_facts.dart';
import 'package:plant_care_app/presentation/widgets/details/care_status_card.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';

class CareInfoTab extends StatelessWidget {
  const CareInfoTab({super.key, required this.plant});
  final PlantModel plant;

  String _timeAgo(DateTime dt, AppLocalizations loc) {
    final Duration d = DateTime.now().difference(dt);
    if (d.inDays > 0) return loc.daysAgo(d.inDays);
    if (d.inHours > 0) return loc.hoursAgo(d.inHours);
    return loc.justNow;
  }

  /// A date already passed is not "next" any more.
  String _dueLabel(
    BuildContext context,
    String label,
    DateTime dueAt,
    bool overdue,
  ) {
    final String name = overdue ? AppLocalizations.of(context)!.wasDue : label;
    return '$name: ${dateTimeLabel(context, dueAt)}';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final PlantSpecies? species = speciesById(plant.libraryId);
    final List<(IconData, String)> tips = <(IconData, String)>[
      (PlantIcons.water, loc.tipWaterInterval(plant.waterIntervalDays)),
      (PlantIcons.feed, loc.tipFeedInterval(plant.feedIntervalDays)),
      (PlantIcons.sun, loc.tipSunlight),
      (PlantIcons.thermometer, loc.tipTemperature),
      (PlantIcons.bug, loc.tipPests),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: CareStatusCard(
                    item: plant.waterItem,
                    title: loc.careCardWatering,
                    lastActionLabel: loc.lastWatered(
                      _timeAgo(plant.lastWateredAt, loc),
                    ),
                    nextDueLabel: _dueLabel(
                      context,
                      loc.scheduleNextWatering,
                      plant.nextWaterDue,
                      plant.needsWaterNow,
                    ),
                    intervalLabel: intervalLabel(loc, plant.waterIntervalDays),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CareStatusCard(
                    item: plant.feedItem,
                    title: loc.careCardFeeding,
                    lastActionLabel: loc.lastFed(
                      _timeAgo(plant.lastFedAt, loc),
                    ),
                    nextDueLabel: _dueLabel(
                      context,
                      loc.scheduleNextFeeding,
                      plant.nextFoodDue,
                      plant.needsFoodNow,
                    ),
                    intervalLabel: intervalLabel(loc, plant.feedIntervalDays),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (species != null) ...<Widget>[
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: SpeciesFacts(species: species),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => DoctorPage(plantId: plant.id),
              ),
            ),
            icon: const Icon(PlantIcons.doctor, size: 20),
            label: Text(loc.plantDoctor),
          ),
          const SizedBox(height: 24),
          Text(loc.careTipsHeading, style: text.titleLarge),
          const SizedBox(height: 10),
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                for (final (IconData icon, String tip) in tips)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(icon, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tip,
                            style: text.bodyMedium?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
