import 'dart:math';

import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/motion/plant_art.dart';

/// The plant rings a bell twice, and each ring drops a reminder like the ones
/// the app sends.
class RingingPlant extends StatefulWidget {
  const RingingPlant({super.key});

  @override
  State<RingingPlant> createState() => _RingingPlantState();
}

class _RingingPlantState extends State<RingingPlant>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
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
    final AppLocalizations loc = AppLocalizations.of(context)!;
    Widget card(int i, Tone tone, IconData icon) => PositionedDirectional(
      start: 12 + i * 10,
      end: 12 + i * 10,
      top: 10 + i * 48,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -3.2), end: Offset.zero)
            .animate(
              CurvedAnimation(
                parent: _c,
                curve: Interval(
                  .16 + i * .4,
                  .42 + i * .4,
                  curve: Curves.easeOutBack,
                ),
              ),
            ),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: tone.bg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: tone.fg),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  loc.notifCareTitle(i + 1),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: AppColors.lightText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: 236,
          width: double.infinity,
          child: Stack(
            children: <Widget>[
              Positioned.fill(child: CustomPaint(painter: _RingPainter(_c))),
              card(1, AppColors.foodTone, PlantIcons.feed),
              card(0, AppColors.waterTone, PlantIcons.water),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress) : super(repaint: progress);
  final Animation<double> progress;

  @override
  bool shouldRepaint(_RingPainter old) => false;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = AppColors.foodTone.bg)
      ..translate(size.width / 2 - 16, size.height - 40)
      ..scale(.8);
    final double first = seg(t, .02, .36);
    final double second = seg(t, .42, .76);
    final double swing = wobble(first) + wobble(second);
    const Offset bell = Offset(108, -52);
    for (final double ring in <double>[first, second]) {
      for (int i = 0; i < 3; i++) {
        final double r = seg(ring, i * .1, .6 + i * .1, Curves.easeOut);
        if (r == 0 || r == 1) continue;
        canvas.drawCircle(
          bell,
          34 + 96 * r,
          line(Colors.white.withValues(alpha: .9 * (1 - r)), 8),
        );
      }
    }
    paintLimb(
      canvas,
      Path()
        ..moveTo(-42, -8)
        ..quadraticBezierTo(-78, 8, -56, 30),
    );
    paintHand(canvas, const Offset(-52, 32));
    final double beat = swing.abs() * .06;
    paintPlant(
      canvas,
      lean: .1 * swing,
      grow: 1 - beat,
      blink: swing.abs() > .6,
    );
    // The arm turns at the shoulder, the bell at its handle.
    at(canvas, const Offset(42, -8), () {
      canvas.translate(-42, 8);
      paintLimb(
        canvas,
        Path()
          ..moveTo(42, -8)
          ..quadraticBezierTo(86, 2, 96, -30),
      );
      at(
        canvas,
        const Offset(106, -78),
        () => at(
          canvas,
          const Offset(0, 40),
          () => paintBell(canvas),
          scale: 1.4,
        ),
        turn: .5 * swing,
      );
      paintHand(canvas, const Offset(100, -36));
    }, turn: -pi / 20 * swing);
  }
}
