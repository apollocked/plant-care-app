import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';

class ScheduleTips extends StatelessWidget {
  const ScheduleTips({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    Widget tip(IconData icon, String body) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(body, style: text.bodySmall)),
        ],
      ),
    );
    return GlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(PlantIcons.tip, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(loc.commonCareTips, style: text.titleSmall)),
            ],
          ),
          tip(PlantIcons.water, loc.tipWater),
          tip(PlantIcons.feed, loc.tipFeed),
        ],
      ),
    );
  }
}
