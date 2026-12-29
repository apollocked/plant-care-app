import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

class NotificationPermissionHandler {
  static Future<bool> showPermissionDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => const _PermissionDialog(),
    );
    return result ?? false;
  }

  /// Says reminders cannot show and offers the system's notification settings.
  static void showBlocked(
    ScaffoldMessengerState messenger,
    AppLocalizations loc,
  ) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(loc.notificationsBlocked),
          duration: const Duration(seconds: 6),
          persist: false,
          action: SnackBarAction(
            label: loc.settings,
            onPressed: AwesomeNotifications().showNotificationConfigPage,
          ),
        ),
      );
  }
}

/// Explains reminders before the system asks for permission.
class _PermissionDialog extends StatelessWidget {
  const _PermissionDialog();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final Brightness b = theme.brightness;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      // Scrolls when the phone is sideways or the text is large.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.foodTone.bg,
                borderRadius: BorderRadius.circular(28),
              ),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  AppColors.foodTone.fg,
                  BlendMode.srcIn,
                ),
                child: const _RingingBell(),
              ),
            ),
            const SizedBox(height: 20),
            Text(loc.notifDialogTitle, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text(
              loc.notifDialogBody,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                Pill(
                  icon: PlantIcons.water,
                  label: loc.pillWater,
                  tone: AppColors.waterTone,
                ),
                Pill(
                  icon: PlantIcons.feed,
                  label: loc.pillFeed,
                  tone: AppColors.foodTone,
                ),
                Pill(
                  icon: PlantIcons.sun,
                  label: loc.pillLight,
                  tone: AppColors.okTone(b),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(PlantIcons.bell, size: 20),
                label: Text(
                  loc.allowNotifications,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(loc.maybeLater),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bell animation, rung three times and then still.
class _RingingBell extends StatefulWidget {
  const _RingingBell();

  @override
  State<_RingingBell> createState() => _RingingBellState();
}

class _RingingBellState extends State<_RingingBell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Lottie.asset(
      'assets/animations/icon_bell.json',
      controller: _c,
      onLoaded: (LottieComposition composition) {
        _c.duration = composition.duration;
        if (!still) _c.repeat(count: 3);
      },
      errorBuilder: (_, _, _) => const Icon(PlantIcons.bell, size: 56),
    );
  }
}
