import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/plant_library.dart';
import 'package:plant_care_app/logic/care_plan.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';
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
    // water: whether watering too often could explain the symptom.
    final List<
      ({IconData icon, String name, String cause, String fix, bool water})
    >
    symptoms =
        <({IconData icon, String name, String cause, String fix, bool water})>[
          (
            icon: PlantIcons.signYellow,
            name: loc.doctorYellow,
            cause: loc.doctorYellowCause,
            fix: loc.doctorYellowFix,
            water: true,
          ),
          (
            icon: PlantIcons.signBrown,
            name: loc.doctorBrown,
            cause: loc.doctorBrownCause,
            fix: loc.doctorBrownFix,
            water: false,
          ),
          (
            icon: PlantIcons.signDroop,
            name: loc.doctorDroop,
            cause: loc.doctorDroopCause,
            fix: loc.doctorDroopFix,
            water: true,
          ),
          (
            icon: PlantIcons.signFlies,
            name: loc.doctorFlies,
            cause: loc.doctorFliesCause,
            fix: loc.doctorFliesFix,
            water: true,
          ),
          (
            icon: PlantIcons.signLeggy,
            name: loc.doctorLeggy,
            cause: loc.doctorLeggyCause,
            fix: loc.doctorLeggyFix,
            water: false,
          ),
          (
            icon: PlantIcons.signPests,
            name: loc.doctorPests,
            cause: loc.doctorPestsCause,
            fix: loc.doctorPestsFix,
            water: false,
          ),
        ];
    final ({IconData icon, String name, String cause, String fix, bool water})?
    found = _symptom == null ? null : symptoms[_symptom!];

    final Brightness b = Theme.of(context).brightness;

    Widget symptom(int i) => Expanded(
      child: Semantics(
        button: true,
        selected: i == _symptom,
        child: Tile(
          tone: i == _symptom ? AppColors.inkTone(b) : AppColors.fieldTone(b),
          radius: 18,
          padding: const EdgeInsets.all(14),
          onTap: () => setState(() => _symptom = i == _symptom ? null : i),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(symptoms[i].icon, size: 30),
              const SizedBox(height: 10),
              Text(
                symptoms[i].name,
                style: text.titleSmall?.copyWith(
                  color:
                      (i == _symptom
                              ? AppColors.inkTone(b)
                              : AppColors.fieldTone(b))
                          .fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(loc.plantDoctor)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            if (vm.plants.isNotEmpty) ...<Widget>[
              Text(loc.doctorPickPlant, style: text.titleLarge),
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
              const SizedBox(height: 24),
            ],
            Text(loc.doctorWhatSee, style: text.titleLarge),
            const SizedBox(height: 10),
            for (int i = 0; i < symptoms.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      symptom(i),
                      const SizedBox(width: 8),
                      symptom(i + 1),
                    ],
                  ),
                ),
              ),
            if (found != null) ...<Widget>[
              const SizedBox(height: 12),
              Tile(
                tone: AppColors.foodTone,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      found.cause,
                      style: text.titleLarge?.copyWith(
                        color: AppColors.foodTone.fg,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      found.fix,
                      style: text.bodyMedium?.copyWith(
                        height: 1.5,
                        color: AppColors.foodTone.fg,
                      ),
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
            Text(
              loc.doctorHistoryTitle,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              loc.doctorOverwatered(count, overwaterWindow, suggested),
              style: text.bodyMedium?.copyWith(height: 1.5),
            ),
            if (plant.waterIntervalDays < suggested) ...<Widget>[
              const SizedBox(height: 12),
              ElevatedButton(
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
