import 'dart:math';

import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/motion/plant_art.dart';

/// The home screen before the first plant: a sprout that grows out of the 0,
/// and what to do next.
class EmptyPlantState extends StatefulWidget {
  const EmptyPlantState({super.key});

  @override
  State<EmptyPlantState> createState() => _EmptyPlantStateState();
}

class _EmptyPlantStateState extends State<EmptyPlantState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (_c.isDismissed) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    return Padding(
      // The bottom keeps the hint clear of the floating add button.
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CustomPaint(
            size: const Size(190, 248),
            painter: _ZeroPainter(_c, theme.colorScheme.onSurface),
          ),
          const SizedBox(height: 14),
          Text(loc.noPlantsYet, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            loc.noPlantsDesc,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              const Icon(PlantIcons.addPlant, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  loc.noPlantsHint,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A seed drops into a large 0, the 0 gives a little, and a sprout climbs out
/// and sways until it is still.
class _ZeroPainter extends CustomPainter {
  _ZeroPainter(this.progress, this.ink) : super(repaint: progress);
  final Animation<double> progress;
  final Color ink;

  static const Color _earth = Color(0xFF7A431F);

  @override
  bool shouldRepaint(_ZeroPainter old) => old.ink != ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    // Drawn on a 220 x 300 board whose bottom centre is the foot of the 0.
    canvas
      ..translate(size.width / 2, size.height)
      ..scale(size.height / 300);
    final double give = .13 * wobble(seg(t, .15, .42), 2);
    const Rect outer = Rect.fromLTRB(-76, -200, 76, 0);
    const Rect hole = Rect.fromLTRB(-26, -150, 26, -50);
    final RRect holeShape = RRect.fromRectAndRadius(
      hole,
      const Radius.elliptical(26, 40),
    );
    canvas
      ..save()
      ..scale(1 + give * .6, 1 - give)
      ..drawDRRect(
        RRect.fromRectAndRadius(outer, const Radius.elliptical(76, 92)),
        holeShape,
        Paint()..color = ink,
      )
      ..clipRRect(holeShape)
      ..drawOval(const Rect.fromLTRB(-34, -78, 34, 0), Paint()..color = _earth)
      ..restore();

    final double drop = seg(t, .04, .15, Curves.easeIn);
    if (drop > 0 && drop < 1) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -320 + 250 * drop),
          width: 15,
          height: 21,
        ),
        Paint()..color = _earth,
      );
    }

    final double climb = seg(t, .24, .42, Curves.easeInOut);
    if (climb == 0) return;
    // A sway that dies out from the soil up.
    final double sway = .09 * wobble(seg(t, .45, 1), 3);
    canvas
      ..save()
      ..translate(0, -72)
      ..rotate(sway);
    final Path stem = Path()
      ..moveTo(0, 0)
      ..cubicTo(-4, -40, 6, -90, 0, -150);
    for (final metric in stem.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * climb),
        line(const Color(0xFF5FA628), 9),
      );
    }
    const List<(double, double, Leaf)> leaves = <(double, double, Leaf)>[
      (-58, .32, (angle: -68, h: 52, w: 17, dark: true)),
      (-74, .35, (angle: 66, h: 56, w: 18, dark: true)),
      (-112, .39, (angle: -52, h: 66, w: 21, dark: false)),
      (-128, .42, (angle: 50, h: 68, w: 21, dark: false)),
      (-148, .46, (angle: 0, h: 74, w: 23, dark: false)),
    ];
    for (final (double y, double start, Leaf l) in leaves) {
      final double open = seg(t, start, start + .3, Curves.elasticOut);
      if (open <= 0) continue;
      at(
        canvas,
        Offset(sin(y / 48) * 2, y),
        () => paintLeaf(canvas, l.h, l.w, dark: l.dark),
        turn: l.angle * pi / 180 + sway * 1.6,
        scale: open,
      );
    }
    canvas.restore();
  }
}
