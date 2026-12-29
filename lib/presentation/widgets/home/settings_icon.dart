import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

class SettingsIcon extends StatelessWidget {
  const SettingsIcon({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => BarIconButton(
    icon: PlantIcons.settings,
    tooltip: AppLocalizations.of(context)!.settings,
    onPressed: onTap,
  );
}
