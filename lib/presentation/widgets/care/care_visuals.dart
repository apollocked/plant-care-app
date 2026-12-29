import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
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

/// Logs care, plays a short animation and offers to take it back.
Future<void> logCare(BuildContext context, CareItem item) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final AppLocalizations loc = AppLocalizations.of(context)!;
  // People who turned animations off on their phone get none.
  final OverlayState? overlay = MediaQuery.disableAnimationsOf(context)
      ? null
      : Overlay.maybeOf(context, rootOverlay: true);
  final Future<void> Function()? undo = await context
      .read<PlantViewModel>()
      .markCareDone(item.plantId, item.type);
  if (undo == null) return;
  if (overlay != null && overlay.mounted) {
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _CareBurst(
        type: item.type,
        onDone: () => entry
          ..remove()
          ..dispose(),
      ),
    );
    overlay.insert(entry);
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
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(label: loc.undo, onPressed: undo),
      ),
    );
}

/// The care type's icon animation on its own colour, in the middle of the
/// screen for a second.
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
    duration: const Duration(milliseconds: 1300),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Tone tone = careTone(widget.type);
    final String file = switch (widget.type) {
      CareType.water => 'icon_water',
      CareType.feed => 'icon_feed',
      _ => 'icon_done',
    };
    return IgnorePointer(
      child: Center(
        child: FadeTransition(
          // In fast, hold, out fast.
          opacity: TweenSequence<double>(<TweenSequenceItem<double>>[
            TweenSequenceItem<double>(
              tween: Tween<double>(begin: 0, end: 1),
              weight: 12,
            ),
            TweenSequenceItem<double>(
              tween: ConstantTween<double>(1),
              weight: 73,
            ),
            TweenSequenceItem<double>(
              tween: Tween<double>(begin: 1, end: 0),
              weight: 15,
            ),
          ]).animate(_c),
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: _c,
              curve: const Interval(0, 0.25, curve: Curves.easeOutBack),
            ),
            child: Container(
              width: 148,
              height: 148,
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: tone.bg,
                borderRadius: BorderRadius.circular(40),
              ),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(tone.fg, BlendMode.srcIn),
                child: Lottie.asset(
                  'assets/animations/$file.json',
                  controller: _c,
                  errorBuilder: (_, _, _) =>
                      Icon(careIcon(widget.type), size: 72),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
