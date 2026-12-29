import 'package:flutter/material.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/data/services/storage_service.dart';

/// The plant's newest photo, or the app's plant icon until it has one.
class PlantAvatar extends StatelessWidget {
  const PlantAvatar({
    super.key,
    required this.plant,
    required this.size,
    required this.iconPadding,
  });

  final PlantModel plant;
  final double size;
  final double iconPadding;

  @override
  Widget build(BuildContext context) {
    final int pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final Widget icon = Padding(
      padding: EdgeInsets.all(iconPadding),
      child: Image.asset(
        'assets/icons/plant_icon.png',
        fit: BoxFit.contain,
        cacheWidth: pixels,
      ),
    );
    final String? photo = plant.imagePath;
    return SizedBox.square(
      dimension: size,
      child: photo == null
          ? icon
          : ClipOval(
              child: Image.file(
                StorageService().photoFile(photo),
                fit: BoxFit.cover,
                cacheWidth: pixels,
                errorBuilder: (_, _, _) => icon,
              ),
            ),
    );
  }
}
