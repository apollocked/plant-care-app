import 'package:flutter/material.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';

class PlantWidgetCanvas extends StatelessWidget {
  const PlantWidgetCanvas({
    super.key,
    required this.total,
    required this.happy,
    required this.needWater,
    required this.needFood,
    required this.locale,
    required this.textMyPlants,
    required this.textTotal,
    required this.textHealthy,
    required this.textWater,
    required this.textFeed,
  });

  final int total;
  final int happy;
  final int needWater;
  final int needFood;
  final Locale locale;
  final String textMyPlants;
  final String textTotal;
  final String textHealthy;
  final String textWater;
  final String textFeed;

  @override
  Widget build(BuildContext context) {
    final bool isRTL = ['ar', 'ku', 'fa'].contains(locale.languageCode);
    final ThemeData theme = Theme.of(context);
    final Brightness b = theme.brightness;
    final Tone quiet = AppColors.fieldTone(b);
    // As on the home screen, a tile is loud only while plants are waiting.
    return MediaQuery(
      data: const MediaQueryData(size: Size(360, 180)),
      child: Directionality(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: 360,
            height: 180,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: <Widget>[
                      const Icon(PlantIcons.plant, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          textMyPlants,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(
                        '$textTotal $total',
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _stat(theme, happy, textHealthy, AppColors.okTone(b)),
                      const SizedBox(width: 8),
                      _stat(
                        theme,
                        needWater,
                        textWater,
                        needWater > 0 ? AppColors.waterTone : quiet,
                      ),
                      const SizedBox(width: 8),
                      _stat(
                        theme,
                        needFood,
                        textFeed,
                        needFood > 0 ? AppColors.foodTone : quiet,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(ThemeData theme, int value, String label, Tone tone) => Expanded(
    child: Tile(
      tone: tone,
      radius: 18,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: BigNumber('$value', size: 64)),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(color: tone.fg),
          ),
        ],
      ),
    ),
  );
}
