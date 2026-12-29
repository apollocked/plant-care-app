import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/care.dart';

/// The heading of one part of the add-plant form.
class FormSectionHeader extends StatelessWidget {
  const FormSectionHeader({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) =>
      Text(label, style: Theme.of(context).textTheme.titleLarge);
}

/// For care intervals. [weeks] says the number typed is in weeks.
String? validatePositiveInt(
  String? v,
  AppLocalizations loc, {
  bool weeks = false,
}) {
  if (v == null || v.isEmpty) return loc.validatorRequired;
  final int? val = int.tryParse(v);
  // Unparsable digits can only be a number too big for an int.
  if (val == null || val > maxIntervalDays ~/ (weeks ? 7 : 1)) {
    return loc.validatorTooLong;
  }
  if (val <= 0) return loc.validatorMustBePositive;
  return null;
}
