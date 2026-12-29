import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';
import 'package:plant_care_app/presentation/widgets/settings/gradient_scaffold.dart';
import 'package:provider/provider.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final MaterialLocalizations dates = MaterialLocalizations.of(context);
    final DateTime now = DateTime.now();
    final List<CareItem> items = <CareItem>[
      for (final PlantModel p in context.watch<PlantViewModel>().plants)
        ...p.careItems,
    ]..sort((CareItem a, CareItem b) => a.due.compareTo(b.due));
    final List<CareItem> due = items
        .where((CareItem i) => i.isDueOn(now))
        .toList();
    final List<CareItem> upcoming = items
        .where((CareItem i) => !i.isDueOn(now) && daysBetween(now, i.due) <= 7)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(loc.today, style: text.titleLarge)),
      body: GradientScaffold(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: <Widget>[
              Text(dates.formatFullDate(now), style: text.bodyMedium),
              const SizedBox(height: 16),
              if (due.isEmpty)
                GlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(loc.todayAllDone, style: text.titleMedium),
                      ),
                    ],
                  ),
                )
              else
                Text(loc.todayDueNow, style: text.titleMedium),
              for (final CareItem i in due)
                _CareRow(
                  item: i,
                  subtitle: daysBetween(i.due, now) > 0
                      ? loc.historyDaysLate(daysBetween(i.due, now))
                      : intervalLabel(loc, i.intervalDays),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      minimumSize: const Size(48, 44),
                    ),
                    onPressed: () => logCare(context, i),
                    child: Text(loc.done),
                  ),
                ),
              if (upcoming.isNotEmpty) ...<Widget>[
                const SizedBox(height: 24),
                Text(loc.todayComingUp, style: text.titleMedium),
              ],
              for (final CareItem i in upcoming)
                _CareRow(
                  item: i,
                  subtitle: daysBetween(now, i.due) == 1
                      ? loc.tomorrow
                      : dates.formatMediumDate(i.due),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CareRow extends StatelessWidget {
  const _CareRow({required this.item, required this.subtitle, this.trailing});
  final CareItem item;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: GlassContainer(
        borderRadius: 16,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            CareIconBox(type: item.type),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(careLabel(loc, item), style: text.titleSmall),
                  Text(subtitle, style: text.bodySmall),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
