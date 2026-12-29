import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/storage_service.dart';

/// The plant's newest photo, or a plant icon on green until it has one.
class PlantAvatar extends StatelessWidget {
  const PlantAvatar({super.key, required this.plant, required this.size});

  final PlantModel plant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final int pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final Tone tone = AppColors.okTone(Theme.of(context).brightness);
    final Widget icon = ColoredBox(
      color: tone.bg,
      child: Icon(PlantIcons.plant, size: size * 0.55, color: tone.fg),
    );
    final String? photo = plant.imagePath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.3),
      child: SizedBox.square(
        dimension: size,
        child: photo == null
            ? icon
            : Image.file(
                StorageService().photoFile(photo),
                fit: BoxFit.cover,
                cacheWidth: pixels,
                errorBuilder: (_, _, _) => icon,
              ),
      ),
    );
  }
}
