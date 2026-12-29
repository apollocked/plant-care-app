import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/l10n.dart';
import 'package:plant_care_app/logic/language_viewmodel.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/presentation/pages/privacy_policy_page.dart';
import 'package:plant_care_app/presentation/widgets/settings/backup_section.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';
import 'package:plant_care_app/presentation/widgets/settings/widget_creation_section.dart';
import 'package:plant_care_app/presentation/widgets/settings/settings_section_header.dart';
import 'package:plant_care_app/presentation/widgets/settings/settings_switch_tile.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ThemeViewModel themeVm = context.watch<ThemeViewModel>();
    final LanguageService langService = context.watch<LanguageService>();

    return Scaffold(
      appBar: AppBar(title: Text(loc.settings)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsSectionHeader(
                label: loc.settingsAppearance,
                icon: PlantIcons.palette,
                scheme: scheme,
              ),
              const SizedBox(height: 10),
              GlassContainer(
                padding: EdgeInsets.zero,
                child: Material(
                  type: MaterialType.transparency,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(22),
                  child: Column(
                    children: [
                      SettingsSwitchTile(
                        icon: themeVm.isDarkMode
                            ? PlantIcons.moon
                            : PlantIcons.sun,
                        title: themeVm.isDarkMode
                            ? loc.darkMode
                            : loc.lightMode,
                        value: themeVm.isDarkMode,
                        onChanged: (_) => themeVm.toggleTheme(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SettingsSectionHeader(
                label: loc.settingsLanguage,
                icon: PlantIcons.translate,
                scheme: scheme,
              ),
              const SizedBox(height: 10),
              GlassContainer(
                padding: EdgeInsets.zero,
                child: Material(
                  type: MaterialType.transparency,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(22),
                  child: Column(
                    children: L10n.all.map((Locale locale) {
                      final bool isSelected = langService.locale == locale;
                      return ListTile(
                        leading: const Icon(PlantIcons.language, size: 22),
                        title: Text(
                          L10n.getNativeName(locale.languageCode),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: isSelected ? FontWeight.w900 : null,
                              ),
                        ),
                        trailing: isSelected
                            ? const Icon(PlantIcons.check, size: 22)
                            : null,
                        onTap: () => langService.setLocale(locale),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              BackupSection(scheme: scheme),
              const SizedBox(height: 24),
              WidgetCreationSection(scheme: scheme),
              const SizedBox(height: 24),
              SettingsSectionHeader(
                label: loc.settingsAbout,
                icon: PlantIcons.info,
                scheme: scheme,
              ),
              const SizedBox(height: 10),
              GlassContainer(
                padding: EdgeInsets.zero,
                child: Material(
                  type: MaterialType.transparency,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(22),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(PlantIcons.privacy, size: 22),
                        title: Text(loc.privacyPolicy),
                        trailing: const Icon(PlantIcons.next, size: 20),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PrivacyPolicyPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1, indent: 56, endIndent: 16),
                      ListTile(
                        leading: const Icon(PlantIcons.info, size: 22),
                        title: Text(loc.settingsVersion),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  loc.settingsFooter,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.4,
                    letterSpacing: 0.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
