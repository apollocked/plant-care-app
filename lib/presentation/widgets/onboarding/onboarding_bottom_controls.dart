import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/onboarding_get_started_button.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

/// Skip, the page dots and Next; on the last page, Get Started instead.
class OnboardingBottomControls extends StatelessWidget {
  const OnboardingBottomControls({
    super.key,
    required this.isLastPage,
    required this.controller,
    required this.onLeave,
  });
  final bool isLastPage;
  final PageController controller;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Decoration only: Skip and Next are the controls. Left in, screen
          // readers would find an 8 pixel high button with no name.
          ExcludeSemantics(
            child: SmoothPageIndicator(
              controller: controller,
              count: 3,
              effect: ExpandingDotsEffect(
                activeDotColor: scheme.onSurface,
                dotColor: scheme.outline,
                dotHeight: 8,
                dotWidth: 8,
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (isLastPage)
            OnboardingGetStartedButton(onLeave: onLeave)
          else
            Row(
              children: <Widget>[
                TextButton(
                  onPressed: () => controller.animateToPage(
                    2,
                    curve: Curves.easeInOutCubic,
                    duration: const Duration(milliseconds: 200),
                  ),
                  child: Text(loc.skip),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                  ),
                  onPressed: () => controller.nextPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  ),
                  child: Text(loc.next),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
