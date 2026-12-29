import 'dart:math';

import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/presentation/widgets/motion/plant_art.dart';

/// Turns [size] from the care colour [from] to the calm colour [to] while [t]
/// goes from 0 to 1: water rises and drains, plant food bounces in and sinks,
/// anything else opens from the ground up.
void paintPour(
  Canvas canvas,
  Size size,
  double t, {
  required String type,
  required Color from,
  required Color to,
}) {
  final Rect all = Offset.zero & size;
  final double w = size.width;
  final double h = size.height;
  canvas
    ..save()
    ..clipRect(all);
  if (type == CareType.water) {
    canvas.drawRect(all, Paint()..color = t < .56 ? from : to);
    final double fall = seg(t, 0, .2, Curves.easeIn);
    if (fall < 1) {
      at(
        canvas,
        Offset(w / 2, -30 + (h + 40) * fall),
        () => paintDrop(canvas, const Color(0xFFA9C4FF)),
      );
    }
    for (final (int i, Color c) in const <Color>[
      Color(0xFF86ABFF),
      Color(0xFF3F6FF5),
    ].indexed) {
      final double up = seg(t, .14 + i * .05, .5 + i * .05, Curves.easeInOut);
      final double down = seg(
        t,
        .57 + i * .04,
        .94 + i * .06,
        Curves.easeInOut,
      );
      if (up == 0 || down == 1) continue;
      _wave(canvas, size, h + 14 - (h + 28) * (up - down), t * 9 + i * 2, c);
    }
    // Splashes where the drop landed.
    final Random random = Random(7);
    final double s = seg(t, .18, .5);
    if (s > 0 && s < 1) {
      for (int i = 0; i < 9; i++) {
        final double x = w / 2 + (random.nextDouble() - .5) * w * .7 * s;
        final double top = h * (.3 + random.nextDouble() * .5);
        canvas.drawCircle(
          Offset(x, h + 8 - top * 4 * s * (1 - s)),
          3 + random.nextDouble() * 4,
          Paint()..color = const Color(0xFFA9C4FF),
        );
      }
    }
  } else {
    final double open = type == CareType.feed
        ? seg(t, .55, .92, Curves.easeInOut)
        : seg(t, .1, .7, Curves.easeInOut);
    canvas
      ..drawRect(all, Paint()..color = from)
      ..drawCircle(
        Offset(w / 2, h),
        open * sqrt(w * w / 4 + h * h),
        Paint()..color = to,
      );
    if (type == CareType.feed) {
      const List<Color> colors = <Color>[
        Color(0xFF241A00),
        Color(0xFFA86A00),
        Color(0xFFFFFFFF),
        Color(0xFF6A3FC8),
      ];
      final Random random = Random(3);
      for (int i = 0; i < 22; i++) {
        final double r = 5 + random.nextDouble() * 4;
        final double rest = h - r - random.nextDouble() * 16;
        final double start = i * .009;
        final double y =
            -20 +
            (rest + 20) * seg(t, start, start + .4, Curves.bounceOut) +
            (h + 20 - rest) * seg(t, .55 + start, .72 + start, Curves.easeIn);
        canvas.drawCircle(
          Offset(14 + (w - 28) * ((i * .618) % 1), y),
          r,
          Paint()..color = colors[i % 4],
        );
      }
    }
  }
  canvas.restore();
}

void _wave(Canvas canvas, Size size, double y, double phase, Color color) {
  final Path p = Path()..moveTo(0, size.height);
  for (double x = 0; x <= size.width + 8; x += 8) {
    p.lineTo(x, y + sin(x / 19 + phase) * 7);
  }
  canvas.drawPath(
    p
      ..lineTo(size.width + 8, size.height)
      ..close(),
    Paint()..color = color,
  );
}

/// One finished job as a square scene; [progress] runs from 0 to 1.
class CareScenePainter extends CustomPainter {
  CareScenePainter({
    required this.progress,
    required this.type,
    required this.tone,
    required this.ok,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final String type;
  final Tone tone;
  final Tone ok;

  @override
  bool shouldRepaint(CareScenePainter old) =>
      old.type != type || old.tone != tone || old.ok != ok;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = progress.value;
    canvas.scale(size.width / 200, size.height / 200);
    const Size box = Size(200, 200);
    switch (type) {
      case CareType.water || CareType.feed:
        paintPour(canvas, box, t, type: type, from: tone.bg, to: ok.bg);
        final double up = seg(t, .55, 1, Curves.elasticOut);
        at(
          canvas,
          const Offset(100, 138),
          () => paintPlant(
            canvas,
            droop: 1 - up,
            grow: 1 + (type == CareType.feed ? .22 * up : 0),
          ),
          scale: .95,
        );
      case CareType.mist:
        _mist(canvas, t);
      case CareType.rotate:
        _rotate(canvas, t);
      case CareType.wipe:
        _wipe(canvas, t);
      case CareType.repot:
        _repot(canvas, t);
      default:
        _hop(canvas, t);
    }
  }

  void _ground(Canvas canvas) => canvas.drawRect(
    const Rect.fromLTWH(0, 0, 200, 200),
    Paint()..color = tone.bg,
  );

  void _mist(Canvas canvas, double t) {
    _ground(canvas);
    at(
      canvas,
      const Offset(132, 142),
      () => paintPlant(
        canvas,
        grow: 1 + .12 * sin(seg(t, .45, .9) * pi),
        blink: t > .28 && t < .72,
      ),
      scale: .8,
    );
    final Random random = Random(5);
    for (int i = 0; i < 18; i++) {
      final double start = .2 + (i.isOdd ? .24 : 0) + i * .006;
      final double p = seg(t, start, start + .42, Curves.easeOut);
      final Offset end = Offset(
        110 + random.nextDouble() * 80,
        20 + random.nextDouble() * 100,
      );
      if (p == 0 || p == 1) continue;
      canvas.drawCircle(
        Offset.lerp(const Offset(62, 32), end, p)!,
        (5 + i % 4 * 3) * (.3 + p),
        Paint()..color = Colors.white.withValues(alpha: .95 * (1 - p * p)),
      );
    }
    final double squeeze =
        sin(seg(t, .2, .3) * pi) + sin(seg(t, .44, .54) * pi);
    final double slide =
        -70 * (1 - seg(t, 0, .18, Curves.easeOutBack)) -
        80 * seg(t, .86, 1, Curves.easeInBack);
    at(canvas, Offset(slide - 6 * squeeze, 0), () {
      canvas
        ..drawPath(
          Path()
            ..moveTo(42 - 6 * squeeze, 40)
            ..quadraticBezierTo(40 - 6 * squeeze, 54, 48 - 6 * squeeze, 58),
          line(const Color(0xFF5B3FB0), 7),
        )
        ..drawRRect(
          RRect.fromLTRBR(-6, 58, 44, 144, const Radius.circular(14)),
          soft(const Rect.fromLTRB(-6, 58, 44, 144), blue),
        )
        ..drawRRect(
          RRect.fromLTRBR(6, 34, 32, 62, const Radius.circular(6)),
          soft(const Rect.fromLTRB(6, 34, 32, 62), white),
        )
        ..drawRRect(
          RRect.fromLTRBR(-6, 22, 52, 40, const Radius.circular(8)),
          soft(const Rect.fromLTRB(-6, 22, 52, 40), lilac),
        )
        ..drawRect(
          const Rect.fromLTRB(52, 26, 60, 35),
          Paint()..color = const Color(0xFF5B3FB0),
        );
    });
  }

  void _rotate(Canvas canvas, double t) {
    _ground(canvas);
    at(canvas, const Offset(168, 34), () => paintSun(canvas, t));
    final double turn = seg(t, .3, .7, Curves.easeInOut);
    final double lean =
        .28 * seg(t, 0, .25, Curves.easeInOut) -
        .5 * turn +
        .22 * seg(t, .7, 1, Curves.elasticOut);
    at(
      canvas,
      const Offset(92, 138),
      () => paintPlant(
        canvas,
        lean: lean,
        turn: turn,
        widthScale: 1 - .75 * sin(turn * pi),
      ),
      scale: .86,
    );
    final Paint ink = line(tone.fg, 6);
    canvas.drawArc(
      const Rect.fromLTRB(36, 160, 148, 194),
      pi * .85,
      -pi * .7 * turn,
      false,
      ink,
    );
    final double tip = seg(t, .66, .8, Curves.easeOutBack);
    if (tip > 0) {
      at(
        canvas,
        const Offset(142, 185),
        () => canvas.drawPath(
          Path()
            ..moveTo(-11, -4)
            ..lineTo(0, 0)
            ..lineTo(-4, 11),
          ink,
        ),
        scale: tip,
      );
    }
  }

  void _wipe(Canvas canvas, double t) {
    _ground(canvas);
    void leaf() => at(
      canvas,
      const Offset(58, 174),
      () => paintLeaf(canvas, 88, 31),
      turn: .73,
      scale: 1.95,
    );
    final double x = -40 + 280 * seg(t, .1, .7, Curves.easeInOut);
    leaf();
    // Dust, only where the cloth has not been yet.
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(max(0, x), 0, 200, 200))
      ..saveLayer(null, Paint()..color = const Color(0x99FFFFFF))
      ..clipRect(const Rect.fromLTRB(0, 0, 200, 200));
    at(
      canvas,
      const Offset(58, 174),
      () {
        canvas.drawPath(
          Path()
            ..cubicTo(-31 * 1.15, -88 * .12, -31, -88 * .78, 0, -88)
            ..cubicTo(31, -88 * .78, 31 * 1.15, -88 * .12, 0, 0),
          Paint()..color = const Color(0xFF9A8F7C),
        );
      },
      turn: .73,
      scale: 1.95,
    );
    canvas
      ..restore()
      ..restore();
    if (x < 230) {
      at(canvas, Offset(x, 104 + 20 * sin(t * 26)), () {
        const Rect cloth = Rect.fromLTRB(-26, -30, 26, 30);
        canvas.drawRRect(
          RRect.fromRectAndRadius(cloth, const Radius.circular(12)),
          soft(cloth, gold),
        );
        for (final double s in const <double>[-14, 0, 14]) {
          canvas.drawLine(
            Offset(s, -16),
            Offset(s, 16),
            line(const Color(0x80FFFFFF), 4),
          );
        }
      }, turn: .14 * sin(t * 26));
    }
    for (final (int i, Offset o) in const <Offset>[
      Offset(150, 56),
      Offset(76, 96),
      Offset(130, 142),
    ].indexed) {
      final double s = sin(seg(t, .6 + i * .07, .86 + i * .07) * pi);
      if (s > 0) at(canvas, o, () => paintSpark(canvas), scale: s * 1.2);
    }
  }

  void _repot(Canvas canvas, double t) {
    _ground(canvas);
    final double lift = seg(t, .12, .3, Curves.easeOut);
    final double land = seg(t, .55, .68, Curves.easeIn);
    final double out = seg(t, .28, .45, Curves.easeIn);
    final double squash = sin(seg(t, .68, .82) * pi) * .12;
    canvas.translate(100, 148);
    at(
      canvas,
      Offset(0, 14 - 82 * lift + 54 * land),
      () => paintLeaves(canvas, lean: .12 * wobble(seg(t, .3, .55), 2)),
      scale: .66 + .22 * land,
    );
    if (out < 1) {
      at(
        canvas,
        Offset(-170 * out, 16),
        () => paintPot(canvas),
        turn: -.9 * out,
        scale: .62,
      );
    }
    final double rise = seg(t, .34, .54, Curves.easeOutBack);
    if (rise > 0) {
      at(
        canvas,
        Offset(0, 150 * (1 - rise) + 46 * squash),
        () => at(
          canvas,
          Offset.zero,
          () => paintPot(canvas, blink: squash > .03),
          scale: 1 - squash,
          scaleX: 1 + squash * .6,
        ),
      );
    }
    final double soil = seg(t, .66, .92);
    if (soil > 0 && soil < 1) {
      final Random random = Random(2);
      for (int i = 0; i < 8; i++) {
        canvas.drawCircle(
          Offset(
            (random.nextDouble() - .5) * 160 * soil,
            -46 - (150 + random.nextDouble() * 80) * soil * (1 - soil),
          ),
          3 + random.nextDouble() * 3,
          Paint()..color = const Color(0xFF6B3A1E),
        );
      }
    }
  }

  /// A custom task has no picture of its own: the plant hops for joy.
  void _hop(Canvas canvas, double t) {
    _ground(canvas);
    final double up = sin(seg(t, .1, .4) * pi) + .5 * sin(seg(t, .4, .62) * pi);
    at(
      canvas,
      Offset(100, 138 - 34 * up),
      () =>
          paintPlant(canvas, lean: .2 * wobble(seg(t, .1, .9)), blink: up > .5),
      scale: .9,
    );
    for (final (int i, Offset o) in const <Offset>[
      Offset(34, 60),
      Offset(166, 48),
      Offset(172, 120),
    ].indexed) {
      final double s = sin(seg(t, .25 + i * .1, .6 + i * .1) * pi);
      if (s > 0) at(canvas, o, () => paintSpark(canvas), scale: s * 1.3);
    }
  }
}
