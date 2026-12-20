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
  static const int _pageCount = 3;

  static const Color _backgroundColor = Color(0xFFF9F9F9);
  static const Color _primaryGreen = Color(0xFF046D57);

  final PageController _pageController = PageController();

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
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _skipOnboarding() {
    context.push('/login');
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
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                // Onboarding pages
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
                            showSkip: index < _pageCount - 1,
                            skipLabel: localizations.skip,
                            onSkip: _skipOnboarding,
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Bottom navigation
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Page indicator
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

                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: isCurrent ? 28 : 8,
                                    height: 8,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          isCurrent
                                              ? _primaryGreen
                                              : SmartCoffeeTokens.border,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),

                          const SizedBox(height: SmartCoffeeTokens.spacing16),

                          // Navigation buttons
                          if (_currentPage == 0)
                            _buildNextButton(localizations.next)
                          else
                            Row(
                              children: [
                                // Back button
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

                                const SizedBox(width: 12),

                                // Next / Get Started
                                Expanded(
                                  child: _buildNextButton(
                                    _currentPage == _pageCount - 1
                                        ? localizations.getStarted
                                        : localizations.next,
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

  Widget _buildNextButton(String label) {
    return SizedBox(
      width: double.infinity,
      height: SmartCoffeeTokens.touchTarget,
      child: FilledButton(
        onPressed: _goToNextPage,
        style: FilledButton.styleFrom(
          backgroundColor: _primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(21),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

// ============================================================
// ONBOARDING PAGE CONTENT
// ============================================================

final class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.artwork,
    required this.maxHeight,
    required this.showSkip,
    required this.skipLabel,
    required this.onSkip,
  });

  final String title;
  final String body;
  final OnboardingArtworkType artwork;
  final double maxHeight;
  final bool showSkip;
  final String skipLabel;
  final VoidCallback onSkip;

  static const Color _primaryGreen = Color(0xFF046D57);
  static const Color _titleColor = Color(0xFF3C3C3C);
  static const Color _bodyColor = Color(0xFF1E1E1E);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final artworkHeight = (maxHeight * 0.36).clamp(160.0, 254.0).toDouble();

    return Stack(
      children: [
        // Main content
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 110, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Illustration
              Center(
                child: SizedBox(
                  width: 288,
                  height: artworkHeight,
                  child: OnboardingArtwork(
                    type: artwork,
                    height: artworkHeight,
                  ),
                ),
              ),

              const SizedBox(height: 19),

              // Title
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: _titleColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Description
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: _bodyColor.withValues(alpha: 0.6),
                  fontSize: 20,
                  height: 1.3,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),

        // Skip button - top right
        if (showSkip)
          Positioned(
            top: 16,
            right: 24,
            child: TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: _primaryGreen,
                minimumSize: const Size(
                  SmartCoffeeTokens.touchTarget,
                  SmartCoffeeTokens.touchTarget,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(
                skipLabel,
                style: const TextStyle(
                  color: _primaryGreen,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
