import 'dart:async';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/home/home_header.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/onboarding_bottom_controls.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/onboarding_step.dart';
import 'package:provider/provider.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const int _pages = 3;
  late PageController _controller;
  int _page = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (_controller.hasClients) {
        int nextPage = _controller.page!.round() + 1;
        if (nextPage < _pages) {
          _controller.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOutCubic,
          );
        } else {
          _timer?.cancel();
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeViewModel themeVm = context.watch<ThemeViewModel>();
    final loc = AppLocalizations.of(context)!;
    final List<Widget> pages = <Widget>[
      OnboardingStep(
        animation: 'onboarding_welcome',
        eyebrow: loc.welcome,
        title: loc.onboardingWelcomeTitle,
        body: loc.onboardingWelcomeBody,
      ),
      OnboardingStep(
        animation: 'onboarding_reminders',
        title: loc.onboardingInfoTitle1,
        body: loc.onboardingInfoBody1,
      ),
      OnboardingStep(
        animation: 'onboarding_private',
        title: loc.onboardingInfoTitle2,
        body: loc.onboardingInfoBody2,
        closing: loc.onboardingStartCta,
      ),
    ];

    return Scaffold(
      appBar: HomeAppBar(
        isDark: themeVm.isDarkMode,
        onToggleTheme: themeVm.toggleTheme,
      ),
      // People read at their own pace: once they touch the screen, the pages
      // stop turning by themselves.
      body: Listener(
        onPointerDown: (_) => _timer?.cancel(),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: PageView.builder(
                  itemCount: _pages,
                  itemBuilder: (_, int i) => pages[i],
                  controller: _controller,
                  onPageChanged: (int i) => setState(() => _page = i),
                ),
              ),
              OnboardingBottomControls(
                isLastPage: _page == _pages - 1,
                controller: _controller,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
