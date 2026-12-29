import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/l10n.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/logic/language_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:provider/provider.dart';

class ThemeLangControls extends StatelessWidget {
  const ThemeLangControls({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final Tone field = AppColors.fieldTone(theme.brightness);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          BarIconButton(
            icon: isDark ? PlantIcons.sun : PlantIcons.moon,
            tooltip: isDark ? loc.lightMode : loc.darkMode,
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: 4),
          Consumer<LanguageService>(
            builder: (BuildContext context, LanguageService langService, _) {
              return PopupMenuButton<Locale>(
                tooltip: loc.settingsLanguage,
                offset: const Offset(0, 52),
                style: IconButton.styleFrom(
                  backgroundColor: field.bg,
                  foregroundColor: field.fg,
                  fixedSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(PlantIcons.translate, size: 22),
                onSelected: langService.setLocale,
                itemBuilder: (BuildContext context) => <PopupMenuEntry<Locale>>[
                  for (final Locale locale in L10n.all)
                    PopupMenuItem<Locale>(
                      value: locale,
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              L10n.getNativeName(locale.languageCode),
                            ),
                          ),
                          if (langService.locale == locale)
                            const Icon(PlantIcons.check, size: 20),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
