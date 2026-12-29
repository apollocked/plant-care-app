import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/model/care.dart';

class FormSectionHeader extends StatelessWidget {
  const FormSectionHeader({
    super.key,
    required this.icon,
    required this.label,
    required this.onSurface,
  });

  final String icon;
  final String label;
  final Color onSurface;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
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
