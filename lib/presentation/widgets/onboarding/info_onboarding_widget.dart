import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/glass_card.dart';

class InfoOnboardingWidget extends StatefulWidget {
  const InfoOnboardingWidget({super.key});

  @override
  State<InfoOnboardingWidget> createState() => _InfoOnboardingWidgetState();
}

class _InfoOnboardingWidgetState extends State<InfoOnboardingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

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
              height: 250,
              child: Lottie.asset(
                'assets/animations/plant.json',
                controller: controller,
                onLoaded: (composition) {
                  controller.duration = const Duration(milliseconds: 1250);
                  controller.repeat(reverse: true, min: 0.05, max: 0.25);
                },
              ),
            ),
            const SizedBox(height: 16),
            // As tall as the longer text needs, and both cards the same.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: myGlassCard(
                      context,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            loc.onboardingInfoTitle1,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const Divider(),
                          Text(
                            loc.onboardingInfoBody1,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: myGlassCard(
                      context,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            loc.onboardingInfoTitle2,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const Divider(),
                          Text(
                            loc.onboardingInfoBody2,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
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
