import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/presentation/widgets/details/delete_plant_dialog.dart';
import 'package:plant_care_app/presentation/widgets/motion/care_scene.dart';
import 'package:plant_care_app/presentation/widgets/motion/plant_art.dart';
import 'package:plant_care_app/presentation/widgets/motion/rolling_number.dart';
import 'package:provider/provider.dart';

/// One plant as a countdown tile: how many days until [item] is due. A tile
/// that is due takes the colour of its job and offers to log it. Once the job
/// is logged the tile fills with water or plant food and counts up.
class PlantCard extends StatefulWidget {
  const PlantCard({
    super.key,
    required this.plant,
    required this.item,
    required this.onTap,
    this.wide = false,
  });

  final PlantModel plant;

  /// Null when the plant has no job of the kind the home screen is showing.
  final CareItem? item;
  final VoidCallback onTap;

  /// The first tile that is due spans the screen and spells its action out.
  final bool wide;

  @override
  State<PlantCard> createState() => _PlantCardState();
}

class _PlantCardState extends State<PlantCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pour = AnimationController(
    vsync: this,
    duration: careSceneTime,
    value: 1,
  );

  /// The job as it was before it was logged, shown until the fill covers it.
  CareItem? _before;

  @override
  void didUpdateWidget(PlantCard old) {
    super.didUpdateWidget(old);
    final DateTime now = DateTime.now();
    final CareItem? was = old.item;
    final CareItem? item = widget.item;
    if (was == null || item == null || was.type != item.type) {
      _pour.value = 1;
    } else if (was.isDueOn(now) && !item.isDueOn(now)) {
      _before = was;
      if (!MediaQuery.disableAnimationsOf(context)) _pour.forward(from: 0);
    } else if (item.isDueOn(now)) {
      _pour.value = 1; // Undone before the animation ended.
    }
  }

  @override
  void dispose() {
    _pour.dispose();
    super.dispose();
  }

  Tone _tone(CareItem? i, DateTime now, Brightness b) => i == null
      ? AppColors.fieldTone(b)
      : i.isDueOn(now)
      ? careTone(i.type)
      : AppColors.okTone(b);

  @override
  Widget build(BuildContext context) =>
      AnimatedBuilder(animation: _pour, builder: (_, _) => _tile(context));

  Widget _tile(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final DateTime now = DateTime.now();
    final bool wide = widget.wide;
    final double t = _pour.value;
    final bool pouring = t < 1;
    final CareItem? item = widget.item;
    final CareItem? i = pouring && t < .55 ? _before : item;
    final bool due = item != null && item.isDueOn(now);
    final int days = i == null ? 0 : daysBetween(now, i.due);
    final Tone tone = _tone(i, now, theme.brightness);
    final String caption = i == null
        ? loc.taskOff
        : days < 0
        ? loc.tileDaysLate(-days)
        : i.isDueOn(now)
        ? loc.tileDueToday
        : loc.tileDaysLeft(days);
    final bool extra =
        i != null && i.type != CareType.water && i.type != CareType.feed;
    final String action = switch (i?.type) {
      CareType.water => loc.waterNow,
      CareType.feed => loc.feedNow,
      _ => loc.done,
    };
    final Duration quick = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    void log() => logCare(context, item!, scene: extra);

    final Widget content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.plant.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: tone.fg,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(i == null ? PlantIcons.task : careIcon(i.type), size: 20),
            ],
          ),
          if (extra)
            Text(
              taskName(loc, i.type, i.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(color: tone.fg),
            ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    RollingNumber(
                      item == null
                          ? '–'
                          : '${daysBetween(now, item.due).abs()}',
                      size: wide ? 104 : 76,
                    ),
                    Text(
                      caption,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: tone.fg,
                      ),
                    ),
                  ],
                ),
              ),
              if (wide)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 22),
                      child: CustomPaint(
                        size: const Size(96, 84),
                        painter: _TilePlant(
                          droop: due ? 1 : 1 - seg(t, .6, 1, Curves.elasticOut),
                          fed: i?.type == CareType.feed,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Keeps its place while it shrinks, so nothing jumps.
                    AnimatedScale(
                      scale: due ? 1 : 0,
                      duration: quick,
                      curve: due ? Curves.easeOutBack : Curves.easeInBack,
                      child: IgnorePointer(
                        ignoring: !due,
                        child: ExcludeSemantics(
                          excluding: !due,
                          child: ConstrainedBox(
                            // Long labels wrap rather than push the number
                            // away.
                            constraints: const BoxConstraints(maxWidth: 190),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: tone.fg,
                                foregroundColor: tone.bg,
                                shape: const StadiumBorder(),
                              ),
                              onPressed: due ? log : null,
                              child: Text(action, textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else if (due)
                IconButton(
                  tooltip: action,
                  onPressed: log,
                  style: IconButton.styleFrom(
                    backgroundColor: tone.fg,
                    foregroundColor: tone.bg,
                    fixedSize: const Size(48, 48),
                  ),
                  icon: const Icon(PlantIcons.check, size: 24),
                ),
            ],
          ),
        ],
      ),
    );

    return TweenAnimationBuilder<Color?>(
      // Colours blend when the tab changes; a pour paints its own.
      tween: ColorTween(end: tone.bg),
      duration: pouring ? Duration.zero : quick,
      child: Stack(
        children: <Widget>[
          if (pouring && item != null)
            Positioned.fill(
              child: CustomPaint(
                painter: _PourPainter(
                  _pour,
                  type: item.type,
                  from: careTone(item.type).bg,
                  to: AppColors.okTone(theme.brightness).bg,
                ),
              ),
            ),
          content,
        ],
      ),
      builder: (_, Color? bg, Widget? child) => Tile(
        tone: (bg: bg ?? tone.bg, fg: tone.fg),
        onTap: widget.onTap,
        onLongPress: () => showDialog<bool>(
          context: context,
          builder: (_) => DeletePlantDialog(
            plant: widget.plant,
            vm: context.read<PlantViewModel>(),
          ),
        ),
        padding: EdgeInsets.zero,
        child: child!,
      ),
    );
  }
}

class _PourPainter extends CustomPainter {
  _PourPainter(
    this.progress, {
    required this.type,
    required this.from,
    required this.to,
  }) : super(repaint: progress);
  final Animation<double> progress;
  final String type;
  final Color from;
  final Color to;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPour(canvas, size, progress.value, type: type, from: from, to: to);

  @override
  bool shouldRepaint(_PourPainter old) =>
      old.type != type || old.from != from || old.to != to;
}

/// The plant on the wide tile: it hangs while it waits and stands up after.
class _TilePlant extends CustomPainter {
  const _TilePlant({required this.droop, required this.fed});
  final double droop;
  final bool fed;

  @override
  void paint(Canvas canvas, Size size) => at(
    canvas,
    Offset(size.width / 2, size.height - 24),
    () => paintPlant(
      canvas,
      droop: droop,
      grow: 1 + (fed ? .16 * (1 - droop) : 0),
    ),
    scale: .5,
  );

  @override
  bool shouldRepaint(_TilePlant old) => old.droop != droop || old.fed != fed;
}
