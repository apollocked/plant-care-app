import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/data/model/care.dart';
import 'package:plant_care_app/presentation/widgets/care/care_visuals.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'form_helpers.dart';
import 'schedule_tips.dart';

/// How often to water and feed, each as one heavy number on its own colour.
class CareScheduleSection extends StatelessWidget {
  const CareScheduleSection({
    super.key,
    required this.waterDaysCtrl,
    required this.feedDaysCtrl,
    this.waterUnitIsWeeks = false,
    this.feedUnitIsWeeks = false,
    this.onWaterUnitChanged,
    this.onFeedUnitChanged,
  });

  final TextEditingController waterDaysCtrl;
  final TextEditingController feedDaysCtrl;
  final bool waterUnitIsWeeks;
  final bool feedUnitIsWeeks;
  final ValueChanged<bool>? onWaterUnitChanged;
  final ValueChanged<bool>? onFeedUnitChanged;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FormSectionHeader(label: loc.sectionCareSchedule),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _IntervalField(
                  type: CareType.water,
                  controller: waterDaysCtrl,
                  label: loc.labelWaterEvery,
                  unitIsWeeks: waterUnitIsWeeks,
                  onUnitChanged: onWaterUnitChanged,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _IntervalField(
                  type: CareType.feed,
                  controller: feedDaysCtrl,
                  label: loc.labelFeedEvery,
                  unitIsWeeks: feedUnitIsWeeks,
                  onUnitChanged: onFeedUnitChanged,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const ScheduleTips(),
      ],
    );
  }
}

class _IntervalField extends StatelessWidget {
  const _IntervalField({
    required this.type,
    required this.controller,
    required this.label,
    required this.unitIsWeeks,
    required this.onUnitChanged,
  });

  final String type;
  final TextEditingController controller;
  final String label;
  final bool unitIsWeeks;
  final ValueChanged<bool>? onUnitChanged;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final Tone tone = careTone(type);
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    return Tile(
      tone: tone,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(careIcon(type), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(color: tone.fg),
                ),
              ),
            ],
          ),
          // The numeral keeps its size at any system text size; the error
          // under it still grows.
          MediaQuery.withNoTextScaling(
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              cursorColor: tone.fg,
              style: TextStyle(
                fontSize: 64,
                height: 1.1,
                fontWeight: FontWeight.w900,
                letterSpacing: -3,
                color: tone.fg,
              ),
              decoration: InputDecoration(
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                hintText: '0',
                hintStyle: TextStyle(color: tone.fg.withValues(alpha: 0.35)),
                errorMaxLines: 3,
                errorStyle: TextStyle(
                  fontSize: scaler.scale(13),
                  fontWeight: FontWeight.w700,
                  color: tone.fg,
                ),
              ),
              validator: (String? v) =>
                  validatePositiveInt(v, loc, weeks: unitIsWeeks),
            ),
          ),
          if (onUnitChanged != null)
            Tooltip(
              message: unitIsWeeks ? loc.switchToDays : loc.switchToWeeks,
              child: TextButton.icon(
                onPressed: () => onUnitChanged!(!unitIsWeeks),
                style: TextButton.styleFrom(
                  foregroundColor: tone.fg,
                  padding: EdgeInsets.zero,
                ),
                iconAlignment: IconAlignment.end,
                icon: const Icon(PlantIcons.swap, size: 18),
                label: Text(unitIsWeeks ? loc.suffixWeeks : loc.suffixDays),
              ),
            ),
        ],
      ),
    );
  }
}
