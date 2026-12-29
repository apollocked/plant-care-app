import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/glass_card.dart';

class StartOnboardingWidget extends StatelessWidget {
  const StartOnboardingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        // Room for the app bar above and the page controls below.
        padding: EdgeInsets.fromLTRB(
          30,
          MediaQuery.paddingOf(context).top + 8,
          30,
          120,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: Lottie.asset('assets/animations/byscle.json'),
            ),
            myGlassCard(
              context,
              child: Column(
                children: [
                  Text(
                    loc.onboardingStartBody,
                    textAlign: TextAlign.start,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(),
                  ),
                  Text(
                    loc.onboardingStartCta,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
