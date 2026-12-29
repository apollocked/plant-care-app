import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/pages/add_plant_page.dart';
import 'package:plant_care_app/presentation/widgets/motion/reveal_route.dart';

/// The square black button that adds a plant.
class AddPlantFAB extends StatelessWidget {
  const AddPlantFAB({super.key, required this.animation});
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final Tone tone = AppColors.inkTone(Theme.of(context).brightness);
    return ScaleTransition(
      scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
      child: Tooltip(
        message: AppLocalizations.of(context)!.addPlant,
        child: Material(
          color: tone.bg,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              revealRoute<void>(
                context,
                page: (_) => const AddPlantPage(),
                color: tone.bg,
                circle: true,
              ),
            ),
            child: SizedBox.square(
              dimension: 64,
              child: Icon(PlantIcons.addPlant, size: 30, color: tone.fg),
            ),
          ),
        ),
      ),
    );
  }
}
