import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';

class SettingsIcon extends StatelessWidget {
  const SettingsIcon({
    super.key,
    required this.isDark,
    required this.onSurface,
    this.onTap,
  });

  final bool isDark;
  final Color onSurface;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // An IconButton is 48 wide to the finger and has a name for screen
    // readers; the circle drawn inside keeps its size.
    return IconButton(
      tooltip: AppLocalizations.of(context)!.settings,
      padding: EdgeInsets.zero,
      onPressed: onTap,
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.06),
        ),
        child: Icon(
          Icons.settings_outlined,
          size: 20,
          color: onSurface.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}
