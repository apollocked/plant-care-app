import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

/// The home screen before the first plant: a sprout that grows once, and what
/// to do next.
class EmptyPlantState extends StatelessWidget {
  const EmptyPlantState({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    return Padding(
      // The bottom keeps the hint clear of the floating add button.
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox.square(
            dimension: 120,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                theme.colorScheme.secondary,
                BlendMode.srcIn,
              ),
              child: Lottie.asset(
                'assets/animations/icon_grow.json',
                repeat: false,
                animate: !MediaQuery.disableAnimationsOf(context),
                errorBuilder: (_, _, _) =>
                    const Icon(PlantIcons.sprout, size: 96),
              ),
            ),
          ),
          const SizedBox(height: 8),
          BigNumber('0', size: 104, color: theme.colorScheme.onSurface),
          Text(loc.noPlantsYet, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            loc.noPlantsDesc,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              const Icon(PlantIcons.addPlant, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  loc.noPlantsHint,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
