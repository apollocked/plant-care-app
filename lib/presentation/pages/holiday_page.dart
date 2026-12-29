import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/logic/care_plan.dart';
import 'package:plant_care_app/logic/plant_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';
import 'package:plant_care_app/presentation/widgets/settings/gradient_scaffold.dart';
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
      appBar: AppBar(title: Text(loc.holidaySheet, style: text.titleLarge)),
      body: GradientScaffold(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              GlassContainer(
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    leading: const Icon(Icons.date_range_outlined),
                    title: Text(loc.holidayDates),
                    subtitle: Text(dates),
                    trailing: const Icon(Icons.edit_outlined, size: 20),
                    onTap: _pickDates,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                visits.isEmpty
                    ? loc.holidayNone
                    : loc.holidayVisits(visits.length),
                style: text.titleMedium,
              ),
              Text(loc.holidayAssume, style: text.bodySmall),
              for (final MapEntry<DateTime, List<CareItem>> v in visits.entries)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: GlassContainer(
                    borderRadius: 16,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          format.formatMediumDate(v.key),
                          style: text.titleSmall,
                        ),
                        for (final CareItem i in v.value)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  careIcon(i.type),
                                  size: 18,
                                  color: careColor(i.type),
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(careLabel(loc, i))),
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
                    icon: const Icon(Icons.share_outlined, size: 20),
                    label: Text(loc.holidayShare),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
