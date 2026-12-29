import 'package:flutter/material.dart';

/// Opens [page] out of the widget that owns [origin]: its box grows to fill
/// the screen, or, with [circle], a circle spreads from its middle. Going back
/// plays it in reverse. Apple devices keep their own transition, which carries
/// the swipe back.
Route<T> revealRoute<T>(
  BuildContext origin, {
  required WidgetBuilder page,
  required Color color,
  double radius = 22,
  bool circle = false,
}) {
  final TargetPlatform platform = Theme.of(origin).platform;
  if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
    return MaterialPageRoute<T>(builder: page);
  }
  final RenderBox box = origin.findRenderObject()! as RenderBox;
  final Rect from = box.localToGlobal(Offset.zero) & box.size;
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 480),
    reverseTransitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (BuildContext context, _, _) => page(context),
    transitionsBuilder: (_, Animation<double> animation, _, Widget child) {
      final Animation<double> open = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOutCubicEmphasized,
        reverseCurve: Curves.easeInOutCubic,
      );
      return ClipPath(
        clipper: _Reveal(open, from, radius, circle),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            child,
            // The page fades in from the colour it grew out of.
            IgnorePointer(
              child: FadeTransition(
                opacity: Tween<double>(begin: 1, end: 0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: const Interval(.25, .8),
                  ),
                ),
                child: ColoredBox(color: color),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Reveal extends CustomClipper<Path> {
  _Reveal(this.open, this.from, this.radius, this.circle) : super(reclip: open);
  final Animation<double> open;
  final Rect from;
  final double radius;
  final bool circle;

  @override
  Path getClip(Size size) {
    final double t = open.value;
    final Rect all = Offset.zero & size;
    if (circle) {
      return Path()..addOval(
        Rect.fromCircle(
          center: from.center,
          radius:
              from.shortestSide / 2 * (1 - t) +
              (size.bottomRight(Offset.zero)).distance * t,
        ),
      );
    }
    return Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.lerp(from, all, t)!,
        Radius.circular(radius * (1 - t)),
      ),
    );
  }

  @override
  bool shouldReclip(_Reveal old) => old.from != from || old.open != open;
}
