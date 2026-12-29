import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/motion/all_done_party.dart';
import 'package:plant_care_app/presentation/widgets/motion/care_scene.dart';
import 'package:provider/provider.dart';

IconData careIcon(String type) => switch (type) {
  CareType.water => PlantIcons.water,
  CareType.feed => PlantIcons.feed,
  CareType.mist => PlantIcons.mist,
  CareType.rotate => PlantIcons.rotate,
  CareType.wipe => PlantIcons.wipe,
  CareType.repot => PlantIcons.repot,
  _ => PlantIcons.task,
};

/// The colour of a care type as a small mark, such as a calendar dot.
Color careColor(String type) => careTone(type).bg;

/// The fill a care type owns: blue is water, yellow is food, lilac the rest.
Tone careTone(String type) => switch (type) {
  CareType.water => AppColors.waterTone,
  CareType.feed => AppColors.foodTone,
  _ => AppColors.otherTone,
};

class CareIconBox extends StatelessWidget {
  const CareIconBox({super.key, required this.type});
  final String type;

  @override
  Widget build(BuildContext context) {
    final Tone tone = careTone(type);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: tone.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(careIcon(type), size: 20, color: tone.fg),
    );
  }
}

/// How long a tile or scene takes to show finished care.
const Duration careSceneTime = Duration(milliseconds: 1700);

/// Logs care, plays a short animation and offers to take it back. A tile that
/// shows the care on itself passes [scene] false.
Future<void> logCare(
  BuildContext context,
  CareItem item, {
  bool scene = true,
}) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final AppLocalizations loc = AppLocalizations.of(context)!;
  final PlantViewModel vm = context.read<PlantViewModel>();
  // People who turned animations off on their phone get none.
  final OverlayState? overlay = MediaQuery.disableAnimationsOf(context)
      ? null
      : Overlay.maybeOf(context, rootOverlay: true);
  final bool wasDue = item.isDueOn(DateTime.now());
  final Future<void> Function()? undo = await vm.markCareDone(
    item.plantId,
    item.type,
  );
  if (undo == null) return;
  bool allDone() => !vm.plants.any(
    (PlantModel p) =>
        p.careItems.any((CareItem i) => i.isDueOn(DateTime.now())),
  );
  final bool party = overlay != null && wasDue && allDone();
  if (scene) {
    _show(
      overlay,
      (VoidCallback done) => _CareBurst(type: item.type, onDone: done),
    );
  }
  if (party) {
    Future<void>.delayed(careSceneTime, () {
      // Undo may have put the job back in the meantime.
      if (allDone()) {
        _show(overlay, (VoidCallback done) => AllDoneParty(onDone: done));
      }
    });
  }
  final String message = switch (item.type) {
    CareType.water => loc.snackWatered(item.plantName),
    CareType.feed => loc.snackFed(item.plantName),
    _ => loc.careLogged(careLabel(loc, item)),
  };
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: party ? 7 : 4),
        persist: false,
        action: SnackBarAction(label: loc.undo, onPressed: undo),
      ),
    );
}

/// Puts an animation above everything until it says it is done.
void _show(OverlayState? overlay, Widget Function(VoidCallback done) build) {
  if (overlay == null || !overlay.mounted) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => build(
      () => entry
        ..remove()
        ..dispose(),
    ),
  );
  overlay.insert(entry);
}

/// The finished job as a small scene in the middle of the screen.
class _CareBurst extends StatefulWidget {
  const _CareBurst({required this.type, required this.onDone});
  final String type;
  final VoidCallback onDone;

  @override
  State<_CareBurst> createState() => _CareBurstState();
}

class _CareBurstState extends State<_CareBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: careSceneTime,
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: ScaleTransition(
          // In fast, hold, out fast.
          scale: TweenSequence<double>(<TweenSequenceItem<double>>[
            TweenSequenceItem<double>(
              tween: Tween<double>(
                begin: 0,
                end: 1,
              ).chain(CurveTween(curve: Curves.easeOutBack)),
              weight: 16,
            ),
            TweenSequenceItem<double>(
              tween: ConstantTween<double>(1),
              weight: 74,
            ),
            TweenSequenceItem<double>(
              tween: Tween<double>(
                begin: 1,
                end: 0,
              ).chain(CurveTween(curve: Curves.easeInBack)),
              weight: 10,
            ),
          ]).animate(_c),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(48),
            child: CustomPaint(
              size: const Size.square(208),
              painter: CareScenePainter(
                progress: _c,
                type: widget.type,
                tone: careTone(widget.type),
                ok: AppColors.okTone(Theme.of(context).brightness),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
