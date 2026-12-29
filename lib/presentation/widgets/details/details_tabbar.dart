import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';

/// The plant page's sections as heavy words with an underline.
class DetailsTabBar extends StatelessWidget {
  const DetailsTabBar({super.key, required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final TextStyle? label = theme.textTheme.titleMedium?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w900,
    );
    return TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.label,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(width: 4, color: theme.colorScheme.onSurface),
      ),
      labelColor: theme.colorScheme.onSurface,
      unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
      labelStyle: label,
      unselectedLabelStyle: label,
      tabs: <Widget>[
        Tab(text: loc.tabCareInfo),
        Tab(text: loc.tabSchedule),
        Tab(text: loc.tabHistory),
        Tab(text: loc.tabPhotos),
      ],
    );
  }
}
