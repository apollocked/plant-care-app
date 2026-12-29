import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:provider/provider.dart';

IconData careIcon(String type) => switch (type) {
  CareType.water => Icons.water_drop_outlined,
  CareType.feed => Icons.grass_outlined,
  CareType.mist => Icons.shower_outlined,
  CareType.rotate => Icons.rotate_right_rounded,
  CareType.wipe => Icons.cleaning_services_outlined,
  CareType.repot => Icons.yard_outlined,
  _ => Icons.task_alt_rounded,
};

Color careColor(String type) => switch (type) {
  CareType.water => AppColors.water,
  CareType.feed => AppColors.warning,
  _ => AppColors.tealAccent,
};

class CareIconBox extends StatelessWidget {
  const CareIconBox({super.key, required this.type});
  final String type;

  @override
  Widget build(BuildContext context) {
    final Color color = careColor(type);
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(careIcon(type), size: 18, color: color),
    );
  }
}

/// Logs care and offers to take it back.
Future<void> logCare(BuildContext context, CareItem item) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final AppLocalizations loc = AppLocalizations.of(context)!;
  final Future<void> Function()? undo = await context
      .read<PlantViewModel>()
      .markCareDone(item.plantId, item.type);
  if (undo == null) return;
  final String message = switch (item.type) {
    CareType.water => loc.snackWatered(item.plantName),
    CareType.feed => loc.snackFed(item.plantName),
    _ => loc.careLogged(careLabel(loc, item)),
  };
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(label: loc.undo, onPressed: undo),
      ),
    );
}
