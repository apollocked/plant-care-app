import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/plant_library.dart';
import 'package:plant_care_app/logic/care_plan.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';
import 'package:plant_care_app/presentation/widgets/settings/gradient_scaffold.dart';
import 'package:provider/provider.dart';

class DoctorPage extends StatefulWidget {
  const DoctorPage({super.key, this.plantId});

  /// Selected at first; none if the page is opened from the home screen.
  final String? plantId;

  @override
  State<DoctorPage> createState() => _DoctorPageState();
}

class _DoctorPageState extends State<DoctorPage> {
  late String? _plantId = widget.plantId;
  int? _symptom;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final PlantViewModel vm = context.watch<PlantViewModel>();
    final PlantModel? plant = _plantId == null
        ? null
        : vm.getPlantById(_plantId!);
    // Watering history can explain only the first and third symptoms.
    final List<({String name, String cause, String fix, bool water})> symptoms =
        <({String name, String cause, String fix, bool water})>[
          (
            name: loc.doctorYellow,
            cause: loc.doctorYellowCause,
            fix: loc.doctorYellowFix,
            water: true,
          ),
          (
            name: loc.doctorBrown,
            cause: loc.doctorBrownCause,
            fix: loc.doctorBrownFix,
            water: false,
          ),
          (
            name: loc.doctorDroop,
            cause: loc.doctorDroopCause,
            fix: loc.doctorDroopFix,
            water: true,
          ),
          (
            name: loc.doctorFlies,
            cause: loc.doctorFliesCause,
            fix: loc.doctorFliesFix,
            water: true,
          ),
          (
            name: loc.doctorLeggy,
            cause: loc.doctorLeggyCause,
            fix: loc.doctorLeggyFix,
            water: false,
          ),
          (
            name: loc.doctorPests,
            cause: loc.doctorPestsCause,
            fix: loc.doctorPestsFix,
            water: false,
          ),
        ];
    final ({String name, String cause, String fix, bool water})? found =
        _symptom == null ? null : symptoms[_symptom!];

    return Scaffold(
      appBar: AppBar(title: Text(loc.plantDoctor, style: text.titleLarge)),
      body: GradientScaffold(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              if (vm.plants.isNotEmpty) ...<Widget>[
                Text(loc.doctorPickPlant, style: text.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    for (final PlantModel p in vm.plants)
                      ChoiceChip(
                        label: Text(p.name),
                        selected: p.id == _plantId,
                        onSelected: (bool on) =>
                            setState(() => _plantId = on ? p.id : null),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
              Text(loc.doctorWhatSee, style: text.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  for (int i = 0; i < symptoms.length; i++)
                    ChoiceChip(
                      label: Text(symptoms[i].name),
                      selected: i == _symptom,
                      onSelected: (bool on) =>
                          setState(() => _symptom = on ? i : null),
                    ),
                ],
              ),
              if (found != null) ...<Widget>[
                const SizedBox(height: 20),
                GlassContainer(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(found.cause, style: text.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        found.fix,
                        style: text.bodyMedium?.copyWith(height: 1.5),
                      ),
                    ],
                  ),
                ),
                if (found.water && plant != null)
                  _WateringHint(plant: plant, vm: vm),
                const SizedBox(height: 16),
                Text(loc.doctorDisclaimer, style: text.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Points out watering more often than the plant needs, if the log shows it.
class _WateringHint extends StatelessWidget {
  const _WateringHint({required this.plant, required this.vm});
  final PlantModel plant;
  final PlantViewModel vm;

  @override
  Widget build(BuildContext context) {
    final int suggested =
        speciesById(plant.libraryId)?.waterDays ?? plant.waterIntervalDays;
    final int? count = overwateredCount(plant, suggested, DateTime.now());
    if (count == null) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GlassContainer(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(loc.doctorHistoryTitle, style: text.titleMedium),
            const SizedBox(height: 8),
            Text(
              loc.doctorOverwatered(count, overwaterWindow, suggested),
              style: text.bodyMedium?.copyWith(height: 1.5),
            ),
            if (plant.waterIntervalDays < suggested) ...<Widget>[
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                ),
                onPressed: () {
                  plant.waterIntervalDays = suggested;
                  vm.updatePlant(plant);
                },
                child: Text(loc.doctorChange(suggested)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
