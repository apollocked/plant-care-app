import 'dart:ui';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'plant_icon_circle.dart';
import 'notif_dialog_content.dart';
import 'feature_pills_row.dart';
import 'allow_button.dart';
import 'later_button.dart';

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

class _PermissionDialog extends StatelessWidget {
  const _PermissionDialog();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg = isDark ? AppColors.darkSurface : Colors.white;
    final Color textColor = isDark ? Colors.white : AppColors.lightText;
    final Color subtextColor = isDark
        ? Colors.white.withValues(alpha: 0.6)
        : AppColors.lightSubtext;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: isDark ? 24 : 0,
            sigmaY: isDark ? 24 : 0,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : scheme.primary.withValues(alpha: 0.12),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.1),
                  blurRadius: 40,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            // Scrolls when the phone is sideways or the text is large.
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PlantIconCircle(scheme: scheme),
                  const SizedBox(height: 24),
                  NotifDialogContent(
                    textColor: textColor,
                    subtextColor: subtextColor,
                  ),
                  const SizedBox(height: 16),
                  FeaturePillsRow(isDark: isDark),
                  const SizedBox(height: 28),
                  AllowButton(scheme: scheme),
                  const SizedBox(height: 10),
                  LaterButton(subtextColor: subtextColor, isDark: isDark),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
