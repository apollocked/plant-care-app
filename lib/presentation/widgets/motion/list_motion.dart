import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Rises into place once, a little later for each [index].
class SpringIn extends StatelessWidget {
  const SpringIn({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Tiles past the first screen need no longer wait than the last one on it.
    final int wait = index.clamp(0, 7) * 60;
    final int total = 600 + wait;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Duration(milliseconds: total),
      curve: Interval(wait / total, 1),
      child: child,
      builder: (_, double t, Widget? child) {
        final double spring = Curves.easeOutBack.transform(t);
        return Opacity(
          opacity: (t * 2.5).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, 70 * (1 - spring)),
            child: Transform.scale(scale: .88 + .12 * spring, child: child),
          ),
        );
      },
    );
  }
}

/// Slides its child from where it was to where it is now, measured inside the
/// box that owns [area]. Needs a global key to keep its state as it moves.
class Glide extends StatefulWidget {
  const Glide({super.key, required this.area, required this.child});
  final GlobalKey area;
  final Widget child;

  @override
  State<Glide> createState() => _GlideState();
}

class _GlideState extends State<Glide> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GlideBox(
    move: _c,
    area: widget.area,
    still: MediaQuery.disableAnimationsOf(context),
    child: widget.child,
  );
}

class _GlideBox extends SingleChildRenderObjectWidget {
  const _GlideBox({
    required this.move,
    required this.area,
    required this.still,
    super.child,
  });
  final AnimationController move;
  final GlobalKey area;
  final bool still;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGlide(move, area, still);

  @override
  void updateRenderObject(BuildContext context, _RenderGlide box) =>
      box.still = still;
}

class _RenderGlide extends RenderProxyBox {
  _RenderGlide(this.move, this.area, this.still);
  final AnimationController move;
  final GlobalKey area;
  bool still;
  Offset? _last;
  Offset _from = Offset.zero;
  bool _starting = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    move.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    move.removeListener(markNeedsPaint);
    super.detach();
  }

  Offset get _shift => _starting
      ? _from
      : _from * (1 - Curves.easeOutBack.transform(move.value));

  @override
  void paint(PaintingContext context, Offset offset) {
    final RenderObject? home = area.currentContext?.findRenderObject();
    if (home != null) {
      final Offset now = localToGlobal(Offset.zero, ancestor: home);
      final Offset? last = _last;
      if (last != null && !still && (last - now).distance > 1) {
        _from = last - now + _shift;
        _starting = true;
        // The controller may not tick while the frame is being painted.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _starting = false;
          if (attached) move.forward(from: 0);
        });
      }
      _last = now;
    }
    if (child != null) context.paintChild(child!, offset + _shift);
  }
}
