import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/logic/care_plan.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class HolidayPage extends StatefulWidget {
  const HolidayPage({super.key});

  @override
  State<HolidayPage> createState() => _HolidayPageState();
}

class _HolidayPageState extends State<HolidayPage> {
  final DateTime _today = dayOf(DateTime.now());
  late DateTimeRange _range = DateTimeRange(
    start: DateTime(_today.year, _today.month, _today.day + 1),
    end: DateTime(_today.year, _today.month, _today.day + 7),
  );

  Future<void> _pickDates() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: _today,
      lastDate: DateTime(_today.year + 1, _today.month, _today.day),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  Future<void> _share(
    BuildContext button,
    String dates,
    Map<DateTime, List<CareItem>> visits,
  ) async {
    final loc = AppLocalizations.of(context)!;
    final MaterialLocalizations format = MaterialLocalizations.of(context);
    final RenderBox box = button.findRenderObject()! as RenderBox;
    await SharePlus.instance.share(
      ShareParams(
        text: <String>[
          loc.holidayMessage(dates),
          for (final MapEntry<DateTime, List<CareItem>> v in visits.entries)
            '\n${format.formatMediumDate(v.key)}\n'
                '${v.value.map((CareItem i) => '• ${careLabel(loc, i)}').join('\n')}',
        ].join('\n'),
        // iPads need to know where the share menu should open.
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final MaterialLocalizations format = MaterialLocalizations.of(context);
    final String dates =
        '${format.formatShortDate(_range.start)} – ${format.formatShortDate(_range.end)}';
    final Map<DateTime, List<CareItem>> visits = holidayVisits(
      context.watch<PlantViewModel>().plants,
      _range.start,
      _range.end,
      _today,
    );

    return Scaffold(
      appBar: AppBar(title: Text(loc.holidaySheet)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: <Widget>[
            BigHeader(
              number: '${visits.length}',
              caption: visits.isEmpty
                  ? loc.holidayNone
                  : loc.holidayVisits(visits.length),
              detail: loc.holidayAssume,
            ),
            const SizedBox(height: 14),
            Tile(
              tone: AppColors.fieldTone(Theme.of(context).brightness),
              radius: 18,
              padding: const EdgeInsets.all(14),
              onTap: _pickDates,
              child: Row(
                children: <Widget>[
                  const Icon(PlantIcons.calendar, size: 26),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(loc.holidayDates, style: text.bodyMedium),
                        Text(dates, style: text.titleMedium),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(PlantIcons.edit, size: 20),
                ],
              ),
            ),
            for (final MapEntry<DateTime, List<CareItem>> v in visits.entries)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: GlassContainer(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        format.formatMediumDate(v.key),
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      for (final CareItem i in v.value)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: <Widget>[
                              CareIconBox(type: i.type),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  careLabel(loc, i),
                                  style: text.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (visits.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Builder(
                builder: (BuildContext button) => ElevatedButton.icon(
                  onPressed: () => _share(button, dates, visits),
                  icon: const Icon(PlantIcons.share, size: 20),
                  label: Text(loc.holidayShare),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
