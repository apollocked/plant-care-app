import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/plant_library.dart';
import 'package:plant_care_app/logic/add_plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/care/species_facts.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

class LibrarySection extends StatelessWidget {
  const LibrarySection({super.key, required this.vm});
  final AddPlantViewModel vm;

  Future<void> _choose(BuildContext context) async {
    final String language = Localizations.localeOf(context).languageCode;
    final PlantSpecies? species = await showModalBottomSheet<PlantSpecies>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _LibrarySheet(),
    );
    if (species != null) vm.applySpecies(species, language);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final Tone tone = AppColors.okTone(Theme.of(context).brightness);
    final PlantSpecies? species = vm.species;
    return Tile(
      tone: tone,
      padding: EdgeInsets.zero,
      onTap: () => _choose(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                const Icon(PlantIcons.library, size: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        species?.nameIn(
                              Localizations.localeOf(context).languageCode,
                            ) ??
                            loc.chooseFromLibrary,
                        style: text.titleMedium?.copyWith(
                          color: tone.fg,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        loc.libraryHint,
                        style: text.bodySmall?.copyWith(color: tone.fg),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(PlantIcons.search, size: 22),
              ],
            ),
          ),
          if (species != null)
            Container(
              margin: const EdgeInsets.fromLTRB(6, 0, 6, 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SpeciesFacts(species: species),
            ),
        ],
      ),
    );
  }
}

class _LibrarySheet extends StatefulWidget {
  const _LibrarySheet();

  @override
  State<_LibrarySheet> createState() => _LibrarySheetState();
}

class _LibrarySheetState extends State<_LibrarySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final String language = Localizations.localeOf(context).languageCode;
    final List<PlantSpecies> found = plantLibrary
        .where((PlantSpecies s) => s.matches(_query))
        .toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                onChanged: (String v) => setState(() => _query = v),
                decoration: InputDecoration(
                  labelText: loc.searchPlants,
                  prefixIcon: const Icon(PlantIcons.search),
                ),
              ),
            ),
            Expanded(
              child: found.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        loc.libraryNoMatch,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: found.length,
                      itemBuilder: (BuildContext context, int i) => ListTile(
                        title: Text(found[i].nameIn(language)),
                        subtitle: Text(
                          '${found[i].latin}\n${lightLabel(loc, found[i].light)}',
                        ),
                        isThreeLine: true,
                        onTap: () => Navigator.pop(context, found[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
