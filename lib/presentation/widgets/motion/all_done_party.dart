import 'dart:math';

import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/presentation/widgets/motion/plant_art.dart';

/// The plant jumps up in a burst of leaves once the day's last job is done.
/// It takes no touches, so Undo under it still works.
class AllDoneParty extends StatefulWidget {
  const AllDoneParty({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<AllDoneParty> createState() => _AllDonePartyState();
}

class _AllDonePartyState extends State<AllDoneParty>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Tone ok = AppColors.okTone(Theme.of(context).brightness);
    return IgnorePointer(
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(child: CustomPaint(painter: _PartyPainter(_c, ok))),
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _c,
              curve: const Interval(.1, .25),
              reverseCurve: const Interval(.1, .25),
            ),
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, Widget? child) => Transform.translate(
                offset: const Offset(0, 116),
                child: Transform.scale(
                  scale:
                      seg(_c.value, .1, .3, Curves.easeOutBack) *
                      (1 - seg(_c.value, .88, 1, Curves.easeIn)),
                  child: child,
                ),
              ),
              child: SizedBox(
                width: 230,
                child: Text(
                  AppLocalizations.of(context)!.todayAllDone,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(color: ok.fg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartyPainter extends CustomPainter {
  _PartyPainter(this.progress, this.ok) : super(repaint: progress);
  final Animation<double> progress;
  final Tone ok;

  @override
  bool shouldRepaint(_PartyPainter old) => old.ok != ok;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    canvas.translate(size.width / 2, size.height / 2);
    final double out = 1 - seg(t, .88, 1, Curves.easeIn);
    canvas.drawCircle(
      Offset.zero,
      172 * seg(t, 0, .2, Curves.easeOutBack) * out,
      Paint()..color = ok.bg,
    );
    final Random random = Random(11);
    for (int i = 0; i < 28; i++) {
      final double fly = seg(t, .14, .4, Curves.easeOutCubic);
      final double fall = seg(t, .4, .95, Curves.easeIn);
      final double angle = i / 28 * 2 * pi;
      final double far = 120 + random.nextDouble() * 110;
      final double spin = (random.nextDouble() - .5) * 8;
      if (fly == 0 || fall == 1) continue;
      at(
        canvas,
        Offset(
          cos(angle) * far * fly,
          sin(angle) * far * fly - 40 + 380 * fall,
        ),
        () => i % 4 == 0
            ? paintDrop(canvas)
            : paintLeaf(canvas, 86, 30, dark: i.isOdd),
        turn: spin * (fly + fall),
        scale: (i % 4 == 0 ? .5 : .28 + i % 3 * .08) * fly,
      );
    }
    final double hop =
        1.3 * sin(seg(t, .12, .4) * pi) +
        .7 * sin(seg(t, .4, .6) * pi) +
        .3 * sin(seg(t, .6, .72) * pi);
    at(
      canvas,
      Offset(0, 24 - 46 * hop),
      () => paintPlant(
        canvas,
        lean: .3 * wobble(seg(t, .15, .85), 4),
        blink: hop > .9,
      ),
      scale: 1.05 * seg(t, .08, .22, Curves.easeOutBack) * out,
    );
  }
}
