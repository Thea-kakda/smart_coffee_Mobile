import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import 'onboarding_artwork.dart';

final class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

final class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pageCount = 3;
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    if (_currentPage == _pageCount - 1) {
      context.push('/login');
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _goToPreviousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final pages = [
      (
        title: localizations.onboardingWelcomeTitle,
        body: localizations.onboardingWelcomeBody,
        artwork: OnboardingArtworkType.coffee,
      ),
      (
        title: localizations.onboardingOrderingTitle,
        body: localizations.onboardingOrderingBody,
        artwork: OnboardingArtworkType.ordering,
      ),
      (
        title: localizations.onboardingBenefitsTitle,
        body: localizations.onboardingBenefitsBody,
        artwork: OnboardingArtworkType.benefits,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: PageView.builder(
                        key: const ValueKey('onboarding-page-view'),
                        controller: _pageController,
                        itemCount: _pageCount,
                        onPageChanged: (page) {
                          setState(() {
                            _currentPage = page;
                          });
                        },
                        itemBuilder: (context, index) {
                          final page = pages[index];
                          return _OnboardingPage(
                            title: page.title,
                            body: page.body,
                            artwork: page.artwork,
                            maxHeight: constraints.maxHeight,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            label: localizations.onboardingPageIndicator(
                              _currentPage + 1,
                              _pageCount,
                            ),
                            child: ExcludeSemantics(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(_pageCount, (index) {
                                  final isCurrent = index == _currentPage;
                                  return Container(
                                    width: isCurrent ? 28 : 8,
                                    height: 8,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          isCurrent
                                              ? SmartCoffeeTokens.coffeeBrown
                                              : SmartCoffeeTokens.border,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                          const SizedBox(height: SmartCoffeeTokens.spacing16),
                          if (_currentPage == 0)
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _goToNextPage,
                                child: Text(localizations.next),
                              ),
                            )
                          else
                            Row(
                              children: [
                                IconButton(
                                  onPressed: _goToPreviousPage,
                                  tooltip: localizations.back,
                                  icon: const Icon(Icons.arrow_back),
                                  style: IconButton.styleFrom(
                                    minimumSize: const Size(
                                      SmartCoffeeTokens.touchTarget,
                                      SmartCoffeeTokens.touchTarget,
                                    ),
                                    side: const BorderSide(
                                      color: SmartCoffeeTokens.border,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: SmartCoffeeTokens.spacing12,
                                ),
                                Expanded(
                                  child: FilledButton(
                                    onPressed: _goToNextPage,
                                    child: Text(
                                      _currentPage == _pageCount - 1
                                          ? localizations.getStarted
                                          : localizations.next,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

final class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.artwork,
    required this.maxHeight,
  });

  final String title;
  final String body;
  final OnboardingArtworkType artwork;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final artworkHeight = (maxHeight * 0.4).clamp(128.0, 240.0).toDouble();
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OnboardingArtwork(type: artwork, height: artworkHeight),
          const SizedBox(height: SmartCoffeeTokens.spacing16),
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: SmartCoffeeTokens.coffeeBrown,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: SmartCoffeeTokens.spacing12),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: SmartCoffeeTokens.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
