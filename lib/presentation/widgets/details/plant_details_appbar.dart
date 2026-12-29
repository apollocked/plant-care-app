import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

/// Back on one side, remove on the other. The plant's name is the page's
/// heading, below the bar.
class PlantDetailsAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const PlantDetailsAppBar({super.key, required this.onDelete});
  final VoidCallback onDelete;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      actions: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: BarIconButton(
            icon: PlantIcons.delete,
            tooltip: AppLocalizations.of(context)!.removePlant,
            tone: AppColors.alertTone(Theme.of(context).brightness),
            onPressed: onDelete,
          ),
        ),
      ],
    );
  }
}
