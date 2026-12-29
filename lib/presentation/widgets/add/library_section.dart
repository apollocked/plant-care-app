import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/plant_library.dart';
import 'package:plant_care_app/logic/add_plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/care/species_facts.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';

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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final PlantSpecies? species = vm.species;
    return GlassContainer(
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: <Widget>[
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              leading: Icon(Icons.menu_book_outlined, color: scheme.primary),
              title: Text(
                species?.nameIn(Localizations.localeOf(context).languageCode) ??
                    loc.chooseFromLibrary,
              ),
              subtitle: Text(loc.libraryHint),
              trailing: const Icon(Icons.search_rounded),
              onTap: () => _choose(context),
            ),
            if (species != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: SpeciesFacts(species: species),
              ),
          ],
        ),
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
                  prefixIcon: const Icon(Icons.search_rounded),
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
