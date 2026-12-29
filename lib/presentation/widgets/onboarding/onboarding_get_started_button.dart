import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/data/services/storage_service.dart';
import 'package:plant_care_app/presentation/pages/home_page.dart';

class OnboardingGetStartedButton extends StatelessWidget {
  const OnboardingGetStartedButton({super.key});

  void _completeOnboarding(BuildContext context) async {
    await StorageService().setNotFirstTime();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(storageService: StorageService()),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('button'),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _completeOnboarding(context),
        child: Text(AppLocalizations.of(context)!.getStarted),
      ),
    );
  }
}
