import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/care.dart';

/// Name of an extra task. Custom tasks carry their own [name].
String taskName(AppLocalizations loc, String type, String? name) =>
    switch (type) {
      CareType.mist => loc.taskMist,
      CareType.rotate => loc.taskRotate,
      CareType.wipe => loc.taskWipe,
      CareType.repot => loc.taskRepot,
      _ => name ?? '',
    };

/// Short sentence such as "Water Monstera" or "Mist leaves: Monstera".
String careLabel(AppLocalizations loc, CareItem item) => switch (item.type) {
  CareType.water => loc.notifWaterTitle(item.plantName),
  CareType.feed => loc.notifFeedTitle(item.plantName),
  _ => '${taskName(loc, item.type, item.name)}: ${item.plantName}',
};

String intervalLabel(AppLocalizations loc, int days) {
  if (days % 30 == 0) return loc.scheduleEveryNMonths(days ~/ 30);
  if (days % 7 == 0) return loc.scheduleEveryNWeeks(days ~/ 7);
  return loc.scheduleEveryNDays(days);
}

/// A day and time in the app's language and the phone's 12 or 24-hour clock.
/// Flutter has no Kurdish dates, so Kurdish gets the English form.
String dateTimeLabel(BuildContext context, DateTime at) {
  final MaterialLocalizations format = MaterialLocalizations.of(context);
  final String time = format.formatTimeOfDay(
    TimeOfDay.fromDateTime(at),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '${format.formatShortMonthDay(at)}, $time';
}
