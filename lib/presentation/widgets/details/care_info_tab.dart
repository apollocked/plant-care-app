import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/plant_library.dart';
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
    final Color onSurface = Theme.of(context).colorScheme.onSurface;

    final PlantSpecies? species = speciesById(plant.libraryId);

    final List<Map<String, String>> tips = <Map<String, String>>[
      {'icon': '💧', 'text': loc.tipWaterInterval(plant.waterIntervalDays)},
      {'icon': '🌿', 'text': loc.tipFeedInterval(plant.feedIntervalDays)},
      {'icon': '☀️', 'text': loc.tipSunlight},
      {'icon': '🌡️', 'text': loc.tipTemperature},
      {'icon': '🪴', 'text': loc.tipPests},
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CareStatusCard(
            icon: Icons.water_drop_outlined,
            color: AppColors.water,
            title: loc.careCardWatering,
            okLabel: loc.careCardWatered,
            urgentLabel: loc.careCardWaterNow,
            isUrgent: plant.needsWaterNow,
            lastActionLabel: loc.lastWatered(
              _timeAgo(plant.lastWateredAt, loc),
            ),
            lastActionAt: plant.lastWateredAt,
            nextDueAt: plant.nextWaterDue,
            nextDueLabel: _dueLabel(
              context,
              loc.scheduleNextWatering,
              plant.nextWaterDue,
              plant.needsWaterNow,
            ),
            intervalLabel: plant.waterIntervalDays % 7 == 0
                ? loc.everyNWeeks(plant.waterIntervalDays ~/ 7)
                : loc.everyNDays(plant.waterIntervalDays),
            onSurface: onSurface,
          ),
          const SizedBox(height: 12),
          CareStatusCard(
            icon: Icons.grass_outlined,
            color: AppColors.warning,
            title: loc.careCardFeeding,
            okLabel: loc.careCardFed,
            urgentLabel: loc.careCardFeedNow,
            isUrgent: plant.needsFoodNow,
            lastActionLabel: loc.lastFed(_timeAgo(plant.lastFedAt, loc)),
            lastActionAt: plant.lastFedAt,
            nextDueAt: plant.nextFoodDue,
            nextDueLabel: _dueLabel(
              context,
              loc.scheduleNextFeeding,
              plant.nextFoodDue,
              plant.needsFoodNow,
            ),
            intervalLabel: plant.feedIntervalDays % 7 == 0
                ? loc.everyNWeeks(plant.feedIntervalDays ~/ 7)
                : loc.everyNDays(plant.feedIntervalDays),
            onSurface: onSurface,
          ),
          const SizedBox(height: 12),
          if (species != null) ...[
            GlassContainer(
              borderRadius: 18,
              padding: const EdgeInsets.all(16),
              child: SpeciesFacts(species: species),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => DoctorPage(plantId: plant.id),
              ),
            ),
            icon: const Icon(Icons.medical_services_outlined, size: 18),
            label: Text(loc.plantDoctor),
          ),
          const SizedBox(height: 20),
          Text(
            loc.careTipsHeading,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ...tips.map(
            (Map<String, String> t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassContainer(
                borderRadius: 14,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Text(t['icon']!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t['text']!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
