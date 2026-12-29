import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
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
        _fact(context, PlantIcons.sun, null, lightLabel(loc, species.light)),
        const SizedBox(height: 8),
        species.toxicToPets
            ? _fact(context, PlantIcons.warning, AppColors.error, loc.petsToxic)
            : _fact(context, PlantIcons.paw, AppColors.success, loc.petsSafe),
      ],
    );
  }

  Widget _fact(
    BuildContext context,
    IconData icon,
    Color? color,
    String text,
  ) => Row(
    children: <Widget>[
      Icon(
        icon,
        size: 20,
        color: color == null
            ? null
            : AppColors.readable(color, Theme.of(context).brightness),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ),
    ],
  );
}
