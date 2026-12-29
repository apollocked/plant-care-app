import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';

/// One welcome screen: an animation, a heavy title and a few lines under it.
class OnboardingStep extends StatelessWidget {
  const OnboardingStep({
    super.key,
    required this.animation,
    required this.title,
    required this.body,
    this.eyebrow,
    this.closing,
  });

  /// File name in assets/animations, without ".json".
  final String animation;
  final String title;
  final String body;

  /// A small label above the title, such as "Welcome".
  final String? eyebrow;

  /// A heavier last line that leads into the button below.
  final String? closing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Size screen = MediaQuery.sizeOf(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: SizedBox(
              // Smaller when the phone is held sideways.
              height: (screen.height * 0.36).clamp(120.0, 300.0),
              child: Lottie.asset(
                'assets/animations/$animation.json',
                animate: !MediaQuery.disableAnimationsOf(context),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (eyebrow != null) ...<Widget>[
            Pill(label: eyebrow!, tone: AppColors.okTone(theme.brightness)),
            const SizedBox(height: 12),
          ],
          Text(title, style: theme.textTheme.displaySmall),
          const SizedBox(height: 12),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          if (closing != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(closing!, style: theme.textTheme.titleMedium),
          ],
        ],
      ),
    );
  }
}
