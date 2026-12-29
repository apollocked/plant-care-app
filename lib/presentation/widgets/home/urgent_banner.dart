import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

/// Says how many plants are waiting; tapping it jumps to them.
class UrgentBanner extends StatelessWidget {
  const UrgentBanner({super.key, required this.urgentCount, this.onTap});
  final int urgentCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final Tone tone = AppColors.alertTone(Theme.of(context).brightness);
    final TextTheme text = Theme.of(context).textTheme;
    return Tile(
      tone: tone,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          const Icon(PlantIcons.warning, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  loc.urgentBannerTitle(urgentCount),
                  style: text.titleMedium?.copyWith(color: tone.fg),
                ),
                Text(
                  loc.urgentBannerSubtitle,
                  style: text.bodySmall?.copyWith(color: tone.fg),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(PlantIcons.next, size: 20),
        ],
      ),
    );
  }
}
