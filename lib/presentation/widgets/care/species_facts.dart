import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/plant_library.dart';

String lightLabel(AppLocalizations loc, LightNeed light) => switch (light) {
  LightNeed.low => loc.lightLow,
  LightNeed.medium => loc.lightMedium,
  LightNeed.bright => loc.lightBright,
  LightNeed.sun => loc.lightSun,
};

/// Light needs and pet safety from the plant library.
class SpeciesFacts extends StatelessWidget {
  const SpeciesFacts({super.key, required this.species});
  final PlantSpecies species;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _fact(
          context,
          Icons.wb_sunny_outlined,
          AppColors.pillLight,
          lightLabel(loc, species.light),
        ),
        const SizedBox(height: 8),
        species.toxicToPets
            ? _fact(
                context,
                Icons.warning_amber_rounded,
                AppColors.error,
                loc.petsToxic,
              )
            : _fact(context, Icons.pets, AppColors.success, loc.petsSafe),
      ],
    );
  }

  Widget _fact(BuildContext context, IconData icon, Color color, String text) =>
      Row(
        children: <Widget>[
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      );
}
