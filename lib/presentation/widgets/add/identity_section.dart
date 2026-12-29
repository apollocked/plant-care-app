import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'form_helpers.dart';

class PlantIdentitySection extends StatelessWidget {
  const PlantIdentitySection({
    super.key,
    required this.nameCtrl,
    required this.speciesCtrl,
  });
  final TextEditingController nameCtrl;
  final TextEditingController speciesCtrl;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FormSectionHeader(label: loc.sectionPlantIdentity),
        const SizedBox(height: 12),
        TextFormField(
          controller: nameCtrl,
          decoration: InputDecoration(
            labelText: loc.labelPlantName,
            hintText: loc.hintPlantName,
            prefixIcon: const Icon(PlantIcons.nameTag, size: 22),
          ),
          validator: (String? v) =>
              (v == null || v.trim().isEmpty) ? loc.validatorEnterName : null,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: speciesCtrl,
          decoration: InputDecoration(
            labelText: loc.labelSpecies,
            hintText: loc.hintSpecies,
            prefixIcon: const Icon(PlantIcons.leaf, size: 22),
          ),
        ),
      ],
    );
  }
}
