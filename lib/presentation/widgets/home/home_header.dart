import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/presentation/widgets/home/settings_icon.dart';
import 'package:plant_care_app/presentation/widgets/home/theme_lang_controls.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/build_showcase.dart';

/// The app's name in heavy type, with settings beside it. On the welcome
/// screens [onToggleTheme] swaps settings for the theme and language buttons.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    required this.isDark,
    this.onToggleTheme,
    this.showcaseKey,
    this.showcaseTitle,
    this.showcaseDesc,
    this.onSettingsTap,
  });

  final bool isDark;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onSettingsTap;
  final GlobalKey? showcaseKey;
  final String? showcaseTitle;
  final String? showcaseDesc;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final Widget settings = SettingsIcon(onTap: onSettingsTap);
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 20,
      title: Text(
        loc.plantCare,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      actions: <Widget>[
        if (onToggleTheme != null)
          ThemeLangControls(isDark: isDark, onToggleTheme: onToggleTheme!)
        else
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: showcaseKey == null
                ? settings
                : buildShowcase(
                    key: showcaseKey!,
                    title: showcaseTitle ?? '',
                    description: showcaseDesc ?? '',
                    isDark: isDark,
                    targetBorderRadius: BorderRadius.circular(14),
                    child: settings,
                  ),
          ),
      ],
    );
  }
}
