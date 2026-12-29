import 'package:flutter/material.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/l10n/care_labels.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/data/model/plant_model.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/settings/glass_container.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key, required this.plant});
  final PlantModel plant;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  late DateTime _selected = dayOf(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);

  void _showMonth(int offset) => setState(() {
    _month = DateTime(_month.year, _month.month + offset);
    _selected = _month;
  });

  String _label(AppLocalizations loc, String type, String? name) =>
      switch (type) {
        CareType.water => loc.scheduleWatering,
        CareType.feed => loc.scheduleFeeding,
        _ => taskName(loc, type, name),
      };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final MaterialLocalizations dates = MaterialLocalizations.of(context);
    final List<CareEntry> month = widget.plant.log
        .where(
          (CareEntry e) =>
              e.at.year == _month.year && e.at.month == _month.month,
        )
        .toList();
    final List<CareEntry> entries = month
        .where((CareEntry e) => isSameDay(e.at, _selected))
        .toList();
    final List<CareItem> due = widget.plant.careItems
        .where((CareItem i) => isSameDay(i.due, _selected))
        .toList();
    int count(bool Function(CareEntry) test) => month.where(test).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _Stat(
                  count((CareEntry e) => e.type == CareType.water),
                  loc.historyWatered,
                  AppColors.waterTone,
                ),
                const SizedBox(width: 8),
                _Stat(
                  count((CareEntry e) => e.type == CareType.feed),
                  loc.historyFed,
                  AppColors.foodTone,
                ),
                const SizedBox(width: 8),
                _Stat(
                  count((CareEntry e) => e.daysLate > 0),
                  loc.historyLate,
                  AppColors.alertTone(Theme.of(context).brightness),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GlassContainer(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: dates.previousMonthTooltip,
                      onPressed: () => _showMonth(-1),
                      icon: const Icon(PlantIcons.back),
                    ),
                    Expanded(
                      child: Text(
                        dates.formatMonthYear(_month),
                        textAlign: TextAlign.center,
                        style: text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: dates.nextMonthTooltip,
                      onPressed: () => _showMonth(1),
                      icon: const Icon(PlantIcons.next),
                    ),
                  ],
                ),
                _MonthGrid(
                  month: _month,
                  selected: _selected,
                  log: month,
                  dueItems: widget.plant.careItems,
                  onSelect: (DateTime d) => setState(() => _selected = d),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(dates.formatFullDate(_selected), style: text.titleSmall),
                if (entries.isEmpty && due.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      widget.plant.log.isEmpty
                          ? loc.historyStart
                          : loc.historyNone,
                      style: text.bodyMedium,
                    ),
                  ),
                for (final CareEntry e in entries)
                  _DayRow(
                    type: e.type,
                    label: e.daysLate > 0
                        ? '${_label(loc, e.type, e.name)} · ${loc.historyDaysLate(e.daysLate)}'
                        : _label(loc, e.type, e.name),
                    done: true,
                  ),
                for (final CareItem i in due)
                  _DayRow(
                    type: i.type,
                    label: loc.historyDue(_label(loc, i.type, i.name)),
                    done: false,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.log,
    required this.dueItems,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final List<CareEntry> log;
  final List<CareItem> dueItems;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations dates = MaterialLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final int first = dates.firstDayOfWeekIndex;
    final int offset = (month.weekday % 7 - first + 7) % 7;
    final int days = DateTime(month.year, month.month + 1, 0).day;
    final int rows = ((offset + days) / 7).ceil();

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 0; i < 7; i++)
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    dates.narrowWeekdays[(first + i) % 7],
                    textAlign: TextAlign.center,
                    style: text.labelMedium,
                  ),
                ),
              ),
          ],
        ),
        for (int r = 0; r < rows; r++)
          Row(
            children: <Widget>[
              for (int c = 0; c < 7; c++)
                Expanded(child: _day(context, r * 7 + c - offset + 1, days)),
            ],
          ),
      ],
    );
  }

  Widget _day(BuildContext context, int number, int days) {
    if (number < 1 || number > days) return const SizedBox(height: 46);
    final DateTime day = DateTime(month.year, month.month, number);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Set<String> done = <String>{
      for (final CareEntry e in log)
        if (isSameDay(e.at, day)) e.type,
    };
    final Set<String> due = <String>{
      for (final CareItem i in dueItems)
        if (isSameDay(i.due, day)) i.type,
    };
    final bool isSelected = day == selected;
    final bool isToday = isSameDay(day, DateTime.now());
    return Semantics(
      button: true,
      selected: isSelected,
      label: MaterialLocalizations.of(context).formatFullDate(day),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onSelect(day),
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? scheme.primary : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                MaterialLocalizations.of(context).formatDecimal(number),
                style: TextStyle(
                  fontWeight: isToday ? FontWeight.w900 : FontWeight.w500,
                  color: isSelected ? scheme.onPrimary : scheme.onSurface,
                  decoration: isToday ? TextDecoration.underline : null,
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 7,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (final String t in done.take(4)) _dot(t, filled: true),
                    for (final String t in due.take(4 - done.take(4).length))
                      _dot(t, filled: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(String type, {required bool filled}) => Container(
    width: 7,
    height: 7,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: filled ? careColor(type) : null,
      border: Border.all(color: careColor(type), width: 1.5),
    ),
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.type, required this.label, required this.done});
  final String type;
  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      children: <Widget>[
        CareIconBox(type: type),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        if (done) const Icon(PlantIcons.check, size: 20),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.tone);
  final int value;
  final String label;
  final Tone tone;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Tile(
      tone: tone,
      radius: 18,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BigNumber('$value', size: 48),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: tone.fg),
          ),
        ],
      ),
    ),
  );
}
