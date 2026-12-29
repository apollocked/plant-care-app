import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

/// A tile's place on the 300 x 300 board, its tilt in turns, and the number it
/// shows, if any.
typedef _Spot = ({double x, double y, double w, double h, double turn, int? n});

_Spot _s(double x, double y, double w, double h, [double deg = 0, int? n]) =>
    (x: x, y: y, w: w, h: h, turn: deg / 360, n: n);

final List<List<_Spot>> _scenes = <List<_Spot>>[
  // Welcome: a pile that has just tumbled in.
  <_Spot>[
    _s(8, 198, 92, 92, -6),
    _s(104, 204, 92, 92, 4),
    _s(202, 196, 90, 90, 9),
    _s(50, 104, 92, 92, 12),
    _s(154, 104, 92, 92, -9),
    _s(104, 8, 92, 92, 18),
  ],
  // Reminders: the days count down to a plant that is due.
  <_Spot>[
    _s(16, 94, 268, 196, 0, 0),
    _s(16, 14, 48, 66, 0, 5),
    _s(71, 14, 48, 66, 0, 4),
    _s(126, 14, 48, 66, 0, 3),
    _s(181, 14, 48, 66, 0, 2),
    _s(236, 14, 48, 66, 0, 1),
  ],
  // Privacy: everything goes behind the lock.
  <_Spot>[
    for (int i = 0; i < 6; i++) _s(66 + i % 3 * 59, 124 + i ~/ 3 * 80, 50, 70),
  ],
  // Get started: the tiles become the home screen.
  <_Spot>[
    _s(8, 4, 284, 104, 0, 0),
    _s(8, 116, 138, 84, 0, 14),
    _s(154, 116, 138, 84, 0, 2),
    _s(8, 208, 138, 84, 0, 9),
    _s(154, 208, 138, 84, 0, 3),
    _s(104, 208, 92, 84, 0),
  ],
];

/// The welcome screens' picture: six coloured tiles that tumble in and take a
/// new arrangement for each [scene]. Scene 3 is the way into the app.
class TileBoard extends StatefulWidget {
  const TileBoard({super.key, required this.scene});
  final int scene;

  /// How long the tiles take to settle into a new scene.
  static const Duration time = Duration(milliseconds: 850);

  @override
  State<TileBoard> createState() => _TileBoardState();
}

class _TileBoardState extends State<TileBoard> {
  bool _landed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _landed = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Duration time = still ? Duration.zero : TileBoard.time;
    final Brightness b = Theme.of(context).brightness;
    final Color ink = Theme.of(context).colorScheme.onSurface;
    final int scene = widget.scene;
    final bool locked = scene == 2;
    final List<(Tone, IconData)> looks = <(Tone, IconData)>[
      (AppColors.waterTone, PlantIcons.water),
      (AppColors.foodTone, PlantIcons.feed),
      (AppColors.okTone(b), PlantIcons.plant),
      (AppColors.otherTone, PlantIcons.repot),
      (AppColors.alertTone(b), PlantIcons.check),
      ((bg: const Color(0xFF187A43), fg: Colors.white), PlantIcons.sprout),
    ];

    Widget tile(int i) {
      final _Spot s = _scenes[scene][i];
      final bool up = !_landed && !still;
      // Each tile starts a little after the one before it.
      final Curve curve = Interval(
        i * .06,
        1,
        curve: scene == 0 ? Curves.bounceOut : Curves.easeOutBack,
      );
      final (Tone tone, IconData icon) = looks[i];
      return AnimatedPositioned(
        key: ValueKey<int>(i),
        duration: time,
        curve: curve,
        left: s.x,
        top: up ? -340 - i * 30 : s.y,
        width: s.w,
        height: s.h,
        child: AnimatedOpacity(
          // The home screen has room for five.
          opacity: scene == 3 && i == 5 ? 0 : 1,
          duration: time ~/ 3,
          child: AnimatedRotation(
            turns: up ? s.turn + (i.isEven ? .2 : -.2) : s.turn,
            duration: time,
            curve: curve,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tone.bg,
                borderRadius: BorderRadius.circular(s.w < 60 ? 14 : 22),
              ),
              child: ClipRect(child: _face(context, s, i, tone, icon, time)),
            ),
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: FittedBox(
        child: SizedBox.square(
          dimension: 300,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // The lock's bow drops shut once the tiles are in.
              AnimatedPositioned(
                duration: time,
                curve: const Interval(.45, 1, curve: Curves.bounceOut),
                left: 97,
                top: locked ? 14 : -8,
                child: AnimatedScale(
                  scale: locked ? 1 : 0,
                  duration: time ~/ 2,
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: 106,
                    height: 130,
                    decoration: BoxDecoration(
                      border: Border.all(color: ink, width: 20),
                      borderRadius: BorderRadius.circular(53),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 52,
                top: 108,
                child: AnimatedScale(
                  scale: locked ? 1 : 0,
                  duration: time ~/ 2,
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: 196,
                    height: 182,
                    decoration: BoxDecoration(
                      color: ink,
                      borderRadius: BorderRadius.circular(38),
                    ),
                  ),
                ),
              ),
              // The blue tile lies on top.
              for (int i = 5; i >= 0; i--) tile(i),
            ],
          ),
        ),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    _Spot s,
    int i,
    Tone tone,
    IconData icon,
    Duration time,
  ) {
    final bool big = s.w > 200;
    final bool corner = s.n != null;
    final TextTheme text = Theme.of(context).textTheme;
    return Stack(
      children: <Widget>[
        // Five days in a row need the room for their number alone.
        if (!corner || s.w > 60)
          AnimatedAlign(
            duration: time,
            curve: Curves.easeOutCubic,
            alignment: corner ? const Alignment(.88, -.8) : Alignment.center,
            child: Icon(
              icon,
              color: tone.fg,
              size: corner
                  ? 24
                  : s.w > 60
                  ? 42
                  : 26,
            ),
          ),
        if (corner)
          Align(
            alignment: s.w > 60 ? const Alignment(-.86, .8) : Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  BigNumber(
                    '${s.n}',
                    size: big
                        ? (s.h > 150 ? 120 : 64)
                        : s.w > 60
                        ? 52
                        : 32,
                    color: tone.fg,
                  ),
                  if (big)
                    Text(
                      AppLocalizations.of(context)!.tileDueToday,
                      textScaler: TextScaler.noScaling,
                      style: text.titleMedium?.copyWith(color: tone.fg),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
