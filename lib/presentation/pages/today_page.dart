import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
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
      appBar: AppBar(title: Text(loc.today)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: <Widget>[
            BigHeader(
              number: '${due.length}',
              caption: due.isEmpty ? loc.todayAllDone : loc.todayDueNow,
              detail: dates.formatFullDate(now),
            ),
            const SizedBox(height: 6),
            for (final CareItem i in due)
              _CareRow(
                item: i,
                tone: careTone(i.type),
                subtitle: daysBetween(i.due, now) > 0
                    ? loc.historyDaysLate(daysBetween(i.due, now))
                    : intervalLabel(loc, i.intervalDays),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: careTone(i.type).fg,
                    foregroundColor: careTone(i.type).bg,
                    shape: const StadiumBorder(),
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () => logCare(context, i),
                  child: Text(loc.done),
                ),
              ),
            if (upcoming.isNotEmpty) ...<Widget>[
              const SizedBox(height: 28),
              Text(loc.todayComingUp, style: text.titleLarge),
            ],
            for (final CareItem i in upcoming)
              _CareRow(
                item: i,
                tone: AppColors.fieldTone(Theme.of(context).brightness),
                subtitle: daysBetween(now, i.due) == 1
                    ? loc.tomorrow
                    : dates.formatMediumDate(i.due),
              ),
          ],
        ),
      ),
    );
  }
}

class _CareRow extends StatelessWidget {
  const _CareRow({
    required this.item,
    required this.subtitle,
    required this.tone,
    this.trailing,
  });
  final CareItem item;
  final String subtitle;
  final Tone tone;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Tile(
        tone: tone,
        radius: 18,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            // On its own colour the box would vanish, so only the icon shows.
            if (trailing == null)
              CareIconBox(type: item.type)
            else
              Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(careIcon(item.type), size: 24),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    careLabel(loc, item),
                    style: text.titleSmall?.copyWith(color: tone.fg),
                  ),
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(color: tone.fg),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
