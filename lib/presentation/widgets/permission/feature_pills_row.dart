import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'feature_pill.dart';

class FeaturePillsRow extends StatelessWidget {
  const FeaturePillsRow({super.key, required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        FeaturePill(
          icon: Icons.water_drop_outlined,
          label: loc.pillWater,
          color: AppColors.pillWater,
          isDark: isDark,
        ),
        FeaturePill(
          icon: Icons.grass_outlined,
          label: loc.pillFeed,
          color: AppColors.pillFeed,
          isDark: isDark,
        ),
        FeaturePill(
          icon: Icons.wb_sunny_outlined,
          label: loc.pillLight,
          color: AppColors.pillLight,
          isDark: isDark,
        ),
      ],
    );
  }
}
