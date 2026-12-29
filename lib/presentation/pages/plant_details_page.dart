// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/presentation/widgets/details/action_bar.dart';
import 'package:plant_care_app/presentation/widgets/details/care_info_tab.dart';
import 'package:plant_care_app/presentation/widgets/details/history_tab.dart';
import 'package:plant_care_app/presentation/widgets/details/photos_tab.dart';
import 'package:plant_care_app/presentation/widgets/details/plant_hero_card.dart';
import 'package:plant_care_app/presentation/widgets/details/schedule_tab.dart';
import 'package:plant_care_app/presentation/widgets/details/plant_details_appbar.dart';
import 'package:plant_care_app/presentation/widgets/details/details_tabbar.dart';
import 'package:plant_care_app/presentation/widgets/details/delete_plant_dialog.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:provider/provider.dart';

class PlantDetailsPage extends StatefulWidget {
  const PlantDetailsPage({super.key, required this.plantId});
  final String plantId;

  @override
  State<PlantDetailsPage> createState() => _PlantDetailsPageState();
}

class _PlantDetailsPageState extends State<PlantDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final PlantViewModel vm = context.watch<PlantViewModel>();
    final PlantModel? plant = vm.getPlantById(widget.plantId);

    if (plant == null) {
      return Scaffold(
        appBar: AppBar(title: Text(loc.plantDetails)),
        body: Center(child: Text(loc.plantNotFound)),
      );
    }

    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: PlantDetailsAppBar(
        onDelete: () => _showDeleteDialog(context, plant, vm),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: PlantHeroCard(plant: plant),
            ),
            const SizedBox(height: 8),
            DetailsTabBar(controller: _tabController),
            const SizedBox(height: 14),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  CareInfoTab(plant: plant),
                  ScheduleTab(plant: plant, vm: vm),
                  HistoryTab(plant: plant),
                  PhotosTab(plant: plant, vm: vm),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DetailsActionBar(plant: plant, isDark: isDark),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    PlantModel plant,
    PlantViewModel vm,
  ) async {
    final bool? isDeleted = await showDialog<bool>(
      context: context,
      builder: (ctx) => DeletePlantDialog(plant: plant, vm: vm),
    );

    if (isDeleted == true && mounted) {
      Navigator.pop(context);
    }
  }
}
