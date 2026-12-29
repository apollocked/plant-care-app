import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/services/widget_installer_service.dart';
import 'glass_container.dart';
import 'settings_section_header.dart';

class WidgetCreationSection extends StatefulWidget {
  const WidgetCreationSection({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  State<WidgetCreationSection> createState() => _WidgetCreationSectionState();
}

class _WidgetCreationSectionState extends State<WidgetCreationSection> {
  late Future<List<HomeScreenWidget>> _widgets;

  /// Also runs when the language changes, which changes the names.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _widgets = WidgetInstallerService.widgets(
      Localizations.localeOf(context).languageCode,
    );
  }

  Future<void> _add(String name) async {
    final loc = AppLocalizations.of(context)!;
    final scaffold = ScaffoldMessenger.of(context);
    // A yes only means the launcher is asking the user, who can still
    // decline, so the message does not claim more than that.
    final bool asked = await WidgetInstallerService.addWidgetToHomeScreen(name);
    scaffold.showSnackBar(
      SnackBar(
        content: Text(
          asked ? loc.widgetCreatedSuccess : loc.widgetCreateFailed,
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          label: loc.settingsWidget,
          icon: PlantIcons.widget,
          scheme: widget.scheme,
        ),
        const SizedBox(height: 10),
        GlassContainer(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<List<HomeScreenWidget>>(
            future: _widgets,
            builder: (context, snapshot) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(loc.createWidget, style: text.titleMedium),
                const SizedBox(height: 4),
                Text(loc.settingsWidgetDesc, style: text.bodySmall),
                for (final HomeScreenWidget w
                    in snapshot.data ?? const <HomeScreenWidget>[]) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(w.label, style: text.titleSmall),
                            Text(w.description, style: text.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () => _add(w.name),
                        child: Icon(
                          PlantIcons.add,
                          size: 22,
                          semanticLabel: '${loc.createWidget}: ${w.label}',
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
