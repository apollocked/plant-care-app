import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/presentation/pages/home_page.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/tile_board.dart';

class OnboardingGetStartedButton extends StatefulWidget {
  const OnboardingGetStartedButton({super.key, required this.onLeave});

  /// Starts the closing animation, which plays before home opens.
  final VoidCallback onLeave;

  @override
  State<OnboardingGetStartedButton> createState() =>
      _OnboardingGetStartedButtonState();
}

class _OnboardingGetStartedButtonState
    extends State<OnboardingGetStartedButton> {
  bool _leaving = false;

  Future<void> _completeOnboarding() async {
    if (_leaving) return;
    _leaving = true;
    final bool still = MediaQuery.disableAnimationsOf(context);
    await StorageService().setNotFirstTime();
    if (!mounted) return;
    if (!still) {
      widget.onLeave();
      await Future<void>.delayed(TileBoard.time);
      if (!mounted) return;
    }
    await Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => HomePage(storageService: StorageService()),
        transitionsBuilder: (_, Animation<double> a, _, Widget child) =>
            FadeTransition(opacity: a, child: child),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('button'),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _completeOnboarding,
        child: Text(AppLocalizations.of(context)!.getStarted),
      ),
    );
  }
}
