import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';

/// Watered and Fed, always within reach at the bottom of the plant page.
class DetailsActionBar extends StatelessWidget {
  const DetailsActionBar({
    super.key,
    required this.plant,
    required this.isDark,
  });
  final PlantModel plant;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: _button(context, loc.actionWatered, plant.waterItem)),
          const SizedBox(width: 10),
          Expanded(child: _button(context, loc.actionFed, plant.feedItem)),
        ],
      ),
    );
  }

  Widget _button(BuildContext context, String label, CareItem item) {
    final Tone tone = careTone(item.type);
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: tone.bg,
        foregroundColor: tone.fg,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      onPressed: () => logCare(context, item),
      icon: Icon(careIcon(item.type), size: 20),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}
