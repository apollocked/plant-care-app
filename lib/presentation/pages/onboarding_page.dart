import 'dart:async';
import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/app_localizations.dart';
import 'package:plant_care_app/logic/theme_viewmodel.dart';
import 'package:plant_care_app/presentation/widgets/home/home_header.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/onboarding_bottom_controls.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/onboarding_step.dart';
import 'package:plant_care_app/presentation/widgets/onboarding/tile_board.dart';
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
  bool _leaving = false;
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
        eyebrow: loc.welcome,
        title: loc.onboardingWelcomeTitle,
        body: loc.onboardingWelcomeBody,
      ),
      OnboardingStep(
        title: loc.onboardingInfoTitle1,
        body: loc.onboardingInfoBody1,
      ),
      OnboardingStep(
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
                child: LayoutBuilder(
                  builder: (_, BoxConstraints box) {
                    // Beside the words when the phone is held sideways.
                    final bool side = box.maxWidth > box.maxHeight;
                    final double art = side
                        ? box.maxWidth * .4
                        : (box.maxHeight * .52).clamp(120, 340);
                    // One picture for all pages. It lies over the pages and
                    // lets touches through, so people can swipe on it too.
                    return Stack(
                      children: <Widget>[
                        PageView.builder(
                          itemCount: _pages,
                          itemBuilder: (_, int i) => Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: side ? art : 0,
                              top: side ? 0 : art,
                            ),
                            child: pages[i],
                          ),
                          controller: _controller,
                          onPageChanged: (int i) => setState(() => _page = i),
                        ),
                        PositionedDirectional(
                          start: 0,
                          end: side ? null : 0,
                          top: 0,
                          width: side ? art : null,
                          height: side ? box.maxHeight : art,
                          child: IgnorePointer(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 4,
                              ),
                              child: TileBoard(scene: _leaving ? 3 : _page),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              OnboardingBottomControls(
                isLastPage: _page == _pages - 1,
                controller: _controller,
                onLeave: () => setState(() => _leaving = true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
