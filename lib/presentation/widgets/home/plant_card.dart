import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/details/delete_plant_dialog.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';
import 'package:plant_care_app/presentation/widgets/home/plant_card_components.dart';
import 'package:provider/provider.dart';

class PlantCard extends StatefulWidget {
  const PlantCard({
    super.key,
    required this.plant,
    required this.onTap,
    required this.onWaterTap,
    required this.onFeedTap,
  });

  final PlantModel plant;
  final VoidCallback onTap;
  final VoidCallback onWaterTap;
  final VoidCallback onFeedTap;

  @override
  State<PlantCard> createState() => _PlantCardState();
}

class _PlantCardState extends State<PlantCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.97,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _healthScore() {
    if (!widget.plant.needsWaterNow && !widget.plant.needsFoodNow) return 1.0;
    if (widget.plant.needsWaterNow && widget.plant.needsFoodNow) return 0.2;
    return 0.6;
  }

  Color _healthColor() {
    final double s = _healthScore();
    if (s >= 0.9) return AppColors.healthHigh;
    if (s >= 0.5) return AppColors.healthMid;
    return AppColors.healthLow;
  }

  String _healthLabel(AppLocalizations loc) {
    final double s = _healthScore();
    if (s >= 0.9) return loc.healthThriving;
    if (s >= 0.5) return loc.healthNeedsCare;
    return loc.healthUrgent;
  }

  Future<void> _handleSwipeDelete() async {
    final scaffold = ScaffoldMessenger.of(context);
    final viewModel = context.read<PlantViewModel>();

    final PlantModel? removed = await viewModel.deletePlantWithUndo(
      widget.plant.id,
    );
    if (removed == null || !mounted) return;

    scaffold
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.snackbarBg,
          content: Text(removed.name),
          action: SnackBarAction(
            textColor: AppColors.snackbarAction,
            label: AppLocalizations.of(context)!.undo,
            onPressed: () => viewModel.undoDeletePlant(removed),
          ),
          duration: const Duration(seconds: 4),
          // With an action the default is to stay until dismissed.
          persist: false,
        ),
      ).closed.then((SnackBarClosedReason reason) {
        // Reminders and the widget are already updated; only the photo files
        // wait for the chance to undo.
        if (reason != SnackBarClosedReason.action) {
          viewModel.confirmDeletePlant(removed);
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final viewModel = context.read<PlantViewModel>();
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: Key(widget.plant.id.toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _handleSwipeDelete(),
      background: Container(
        decoration: BoxDecoration(
          color: AppColors.error.withAlpha(40),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 16),
        child: Icon(Icons.delete, color: scheme.error),
      ),

      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, child) =>
            Transform.scale(scale: _controller.value, child: child),
        child: GlassContainer(
          borderRadius: 20,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),

            onLongPress: () => _controller.reverse(),

            onLongPressUp: () {
              _controller.forward();
              showDialog(
                context: context,
                builder: (_) =>
                    DeletePlantDialog(plant: widget.plant, vm: viewModel),
              );
            },
            onTap: widget.onTap,
            onTapDown: (_) => _controller.reverse(),
            onTapUp: (_) => _controller.forward(),
            onTapCancel: () => _controller.forward(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CardHeader(
                    plant: widget.plant,
                    healthScore: _healthScore(),
                    healthColor: _healthColor(),
                    healthLabel: _healthLabel(loc),
                    onSurface: scheme.onSurface,
                  ),
                  const SizedBox(height: 14),
                  CardActions(
                    plant: widget.plant,
                    scheme: scheme,
                    onWaterTap: widget.onWaterTap,
                    onFeedTap: widget.onFeedTap,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
