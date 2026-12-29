import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

/// A reminder time; tapping it opens the clock.
class TimeTile extends StatelessWidget {
  const TimeTile({
    super.key,
    required this.type,
    required this.label,
    required this.time,
    required this.onTap,
  });

  final String type;
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Tile(
      tone: AppColors.fieldTone(Theme.of(context).brightness),
      radius: 18,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          CareIconBox(type: type),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: text.bodyMedium)),
          const SizedBox(width: 8),
          Text(time.format(context), style: text.titleMedium),
          const SizedBox(width: 8),
          const Icon(PlantIcons.clock, size: 18),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
