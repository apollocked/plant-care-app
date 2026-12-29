import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';

class PlantDetailsAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const PlantDetailsAppBar({
    super.key,
    required this.plant,
    required this.vm,
    required this.isDark,
    required this.onSurface,
    required this.onDelete,
  });
  final PlantModel plant;
  final PlantViewModel vm;
  final bool isDark;
  final Color onSurface;
  final VoidCallback onDelete;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: onSurface),
      title: Text(plant.name, style: Theme.of(context).textTheme.titleLarge),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: IconButton(
            tooltip: AppLocalizations.of(context)!.removePlant,
            padding: EdgeInsets.zero,
            onPressed: onDelete,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.error.withValues(alpha: isDark ? 0.15 : 0.08),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: AppColors.error,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
