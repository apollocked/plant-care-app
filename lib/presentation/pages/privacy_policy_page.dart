import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/plant_icons.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(loc.privacyPolicyTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(PlantIcons.privacy, size: 44),
              const SizedBox(height: 12),
              Text(
                loc.privacyPolicyTitle,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 10),
              Pill(
                label: loc.privacyPolicyLastUpdated,
                tone: AppColors.fieldTone(Theme.of(context).brightness),
              ),
              const SizedBox(height: 28),
              for (final (String title, String body) in <(String, String)>[
                (loc.privacySection1Title, loc.privacySection1Body),
                (loc.privacySection2Title, loc.privacySection2Body),
                (loc.privacySection3Title, loc.privacySection3Body),
                (loc.privacySection4Title, loc.privacySection4Body),
                (loc.privacySection5Title, loc.privacySection5Body),
                (loc.privacySection6Title, loc.privacySection6Body),
                (loc.privacySection7Title, loc.privacySection7Body),
              ])
                _PolicySection(title: title, body: body),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleLarge),
          const SizedBox(height: 8),
          Text(body, style: text.bodyMedium?.copyWith(height: 1.6)),
        ],
      ),
    );
  }
}
