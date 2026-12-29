import 'dart:math';

import 'package:flutter/material.dart';

/// The plant character and its props, drawn in code so every part can move.
/// Sizes are in the units of a 200 x 200 scene.

/// How far [t] is between [a] and [b], from 0 to 1, along [curve].
double seg(double t, double a, double b, [Curve curve = Curves.linear]) =>
    curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// Swings from 0 out and back [times] times while [t] goes from 0 to 1, and
/// settles at 0.
double wobble(double t, [int times = 3]) =>
    sin(t * times * 2 * pi) * (1 - t) * (t <= 0 || t >= 1 ? 0 : 1);

/// Draws with the origin moved to [at], then turned and scaled.
void at(
  Canvas canvas,
  Offset at,
  VoidCallback draw, {
  double turn = 0,
  double scale = 1,
  double? scaleX,
}) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..scale(scaleX ?? scale, scale);
  draw();
  canvas.restore();
}

const List<Color> leafLight = <Color>[
  Color(0xFFF0FFA8),
  Color(0xFFBDEB4F),
  Color(0xFF6DB327),
];
const List<Color> leafDark = <Color>[
  Color(0xFFB9E95A),
  Color(0xFF74BE30),
  Color(0xFF3C8522),
];
const List<Color> clay = <Color>[
  Color(0xFFFFB795),
  Color(0xFFFF7F52),
  Color(0xFFC9441F),
];
const List<Color> rim = <Color>[
  Color(0xFFFFC4A6),
  Color(0xFFFF8A60),
  Color(0xFFDB5A30),
];
const List<Color> blue = <Color>[
  Color(0xFFA9C8FF),
  Color(0xFF3F74FF),
  Color(0xFF1236B4),
];
const List<Color> gold = <Color>[
  Color(0xFFFFF0AE),
  Color(0xFFFFCB2E),
  Color(0xFFE08F00),
];
const List<Color> white = <Color>[
  Color(0xFFFFFFFF),
  Color(0xFFF1F3FA),
  Color(0xFFB9C1D9),
];
const List<Color> lilac = <Color>[
  Color(0xFFF2EBFF),
  Color(0xFFC6AEFF),
  Color(0xFF8767D6),
];

/// A rounded, lit-from-the-top-left fill for [area].
Paint soft(Rect area, List<Color> colors) => Paint()
  ..shader = RadialGradient(
    center: const Alignment(-0.35, -0.5),
    radius: 0.95,
    colors: colors,
    stops: const <double>[0, 0.45, 1],
  ).createShader(area);

Paint line(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// A leaf standing on the origin.
void paintLeaf(Canvas canvas, double h, double w, {bool dark = false}) {
  canvas
    ..drawPath(
      Path()
        ..cubicTo(-w * 1.15, -h * .12, -w, -h * .78, 0, -h)
        ..cubicTo(w, -h * .78, w * 1.15, -h * .12, 0, 0)
        ..close(),
      soft(Rect.fromLTRB(-w, -h, w, 0), dark ? leafDark : leafLight),
    )
    ..drawPath(
      Path()
        ..moveTo(0, -h * .06)
        ..quadraticBezierTo(w * .12, -h * .5, 0, -h * .82),
      line(const Color(0x733F7F1B), 3),
    )
    ..drawPath(
      Path()
        ..moveTo(-w * .52, -h * .34)
        ..quadraticBezierTo(-w * .58, -h * .58, -w * .26, -h * .77),
      line(const Color(0xA6FFFFFF), w * .17),
    );
}

typedef Leaf = ({double angle, double h, double w, bool dark});

const List<Leaf> _leaves = <Leaf>[
  (angle: -76, h: 58, w: 21, dark: true),
  (angle: 74, h: 60, w: 21, dark: true),
  (angle: -40, h: 80, w: 25, dark: false),
  (angle: 39, h: 82, w: 25, dark: false),
  (angle: 0, h: 96, w: 28, dark: false),
];

/// The leaves, growing out of the origin. [droop] 1 is thirsty; [lean] turns
/// them all, in radians.
void paintLeaves(
  Canvas canvas, {
  double grow = 1,
  double droop = 0,
  double lean = 0,
  double widthScale = 1,
}) {
  for (final Leaf l in _leaves) {
    final double fall = (l.angle >= 0 ? 0.66 : -0.66) * droop;
    at(
      canvas,
      Offset.zero,
      () => paintLeaf(canvas, l.h * (1 - droop * .14), l.w, dark: l.dark),
      turn: l.angle * pi / 180 + fall + lean,
      scale: grow,
      scaleX: grow * widthScale,
    );
  }
}

/// The pot with its face, centred on the origin. [turn] goes from 0 to 1 while
/// the pot makes one full turn.
void paintPot(
  Canvas canvas, {
  bool happy = true,
  bool blink = false,
  double turn = 0,
}) {
  final Path body = Path()
    ..moveTo(-45, -32)
    ..lineTo(45, -32)
    ..lineTo(36, 33)
    ..quadraticBezierTo(34, 47, 20, 47)
    ..lineTo(-20, 47)
    ..quadraticBezierTo(-34, 47, -36, 33)
    ..close();
  canvas
    ..drawPath(body, soft(const Rect.fromLTRB(-45, -32, 45, 47), clay))
    ..drawLine(
      const Offset(-34, -8),
      const Offset(-28, 28),
      line(const Color(0x73FFFFFF), 6),
    )
    ..save()
    ..clipPath(body);
  // The face leaves on one side and comes back on the other.
  final double side = turn == 0 || turn == 1
      ? 0
      : turn < .5
      ? turn * 2
      : turn * 2 - 2;
  const Color ink = Color(0xFF3B1409);
  at(canvas, Offset(side * 52, 0), () {
    for (final double x in const <double>[-15, 15]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, 1),
          width: 11.2,
          height: blink ? 2 : 15.2,
        ),
        Paint()..color = ink,
      );
      if (!blink) {
        canvas.drawCircle(
          Offset(x - 2, -2),
          2.1,
          Paint()..color = Colors.white,
        );
      }
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x * 1.8, 12), width: 12, height: 8),
        Paint()..color = const Color(0x66E23A1C),
      );
    }
    canvas.drawPath(
      happy
          ? (Path()
              ..moveTo(-9, 14)
              ..quadraticBezierTo(0, 24, 9, 14))
          : (Path()
              ..moveTo(-8, 20)
              ..quadraticBezierTo(0, 12, 8, 20)),
      line(ink, 4),
    );
  }, scaleX: 1 - side.abs() * .7);
  canvas
    ..restore()
    ..drawRRect(
      RRect.fromLTRBR(-53, -46, 53, -21, const Radius.circular(11)),
      soft(const Rect.fromLTRB(-53, -46, 53, -21), rim),
    )
    ..drawLine(
      const Offset(-42, -38),
      const Offset(-12, -38),
      line(const Color(0x8CFFFFFF), 5),
    );
}

/// The whole character, about 106 wide and 180 high around the origin.
void paintPlant(
  Canvas canvas, {
  double grow = 1,
  double droop = 0,
  double lean = 0,
  double widthScale = 1,
  double turn = 0,
  bool blink = false,
  bool? happy,
}) {
  at(
    canvas,
    const Offset(0, -36),
    () => paintLeaves(
      canvas,
      grow: grow,
      droop: droop,
      lean: lean,
      widthScale: widthScale,
    ),
  );
  paintPot(canvas, happy: happy ?? droop < .5, blink: blink, turn: turn);
}

void paintDrop(Canvas canvas, [Color? flat]) {
  canvas.drawPath(
    Path()
      ..moveTo(0, -24)
      ..cubicTo(13, -7, 19, 2, 19, 11)
      ..arcToPoint(const Offset(-19, 11), radius: const Radius.circular(19))
      ..cubicTo(-19, 2, -13, -7, 0, -24)
      ..close(),
    flat == null
        ? soft(const Rect.fromLTRB(-19, -24, 19, 30), blue)
        : (Paint()..color = flat),
  );
}

void paintBell(Canvas canvas) {
  canvas
    ..drawCircle(
      const Offset(0, 20),
      8,
      Paint()..color = const Color(0xFFD07F00),
    )
    ..drawPath(
      Path()
        ..moveTo(-26, 16)
        ..quadraticBezierTo(-19, 9, -18, -6)
        ..quadraticBezierTo(-17, -26, 0, -26)
        ..quadraticBezierTo(17, -26, 18, -6)
        ..quadraticBezierTo(19, 9, 26, 16)
        ..quadraticBezierTo(27, 20, 22, 20)
        ..lineTo(-22, 20)
        ..quadraticBezierTo(-27, 20, -26, 16)
        ..close(),
      soft(const Rect.fromLTRB(-26, -26, 26, 20), gold),
    )
    ..drawCircle(
      const Offset(0, -28),
      5,
      Paint()..color = const Color(0xFFFFCB2E),
    )
    ..drawPath(
      Path()
        ..moveTo(-9, -12)
        ..quadraticBezierTo(-9, -17, -4, -19),
      line(const Color(0xE6FFFFFF), 4),
    );
}

void paintSun(Canvas canvas, double turn) {
  for (int i = 0; i < 8; i++) {
    at(
      canvas,
      Offset.zero,
      () => canvas.drawLine(
        const Offset(0, -22),
        const Offset(0, -28),
        line(const Color(0xFFFFC21F), 7),
      ),
      turn: i * pi / 4 + turn,
    );
  }
  canvas.drawCircle(
    Offset.zero,
    15,
    soft(Rect.fromCircle(center: Offset.zero, radius: 15), gold),
  );
}

void paintSpark(Canvas canvas, [double r = 14]) {
  final double k = r * .14;
  canvas.drawPath(
    Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(k, -k, r, 0)
      ..quadraticBezierTo(k, k, 0, r)
      ..quadraticBezierTo(-k, k, -r, 0)
      ..quadraticBezierTo(-k, -k, 0, -r),
    Paint()..color = Colors.white,
  );
}

/// A soft, tube-like arm along [path].
void paintLimb(Canvas canvas, Path path, [double w = 18]) {
  canvas
    ..drawPath(path, line(const Color(0xFF7F61CE), w))
    ..drawPath(
      path.shift(Offset(-w * .08, -w * .1)),
      line(const Color(0xFFC3ABFF), w * .7),
    )
    ..drawPath(
      path.shift(Offset(-w * .2, -w * .24)),
      line(const Color(0xD9F4EEFF), w * .2),
    );
}

void paintHand(Canvas canvas, Offset o) => canvas.drawCircle(
  o,
  12,
  soft(Rect.fromCircle(center: o, radius: 12), white),
);
