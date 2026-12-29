import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'stat_card_data.dart';

/// What one home-screen count means, opened by tapping its chip.
class StatsDetailsOverlay extends StatelessWidget {
  const StatsDetailsOverlay({super.key, required this.card});
  final StatCardData card;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Tile(
              tone: card.tone,
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(child: BigNumber(card.value, size: 104)),
                  Icon(card.icon, size: 40),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(card.label, style: text.headlineSmall),
            const SizedBox(height: 4),
            Text(card.description, style: text.bodyMedium),
            const SizedBox(height: 14),
            for (final String detail in card.details)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(PlantIcons.check, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(detail, style: text.bodyMedium)),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context)!.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
