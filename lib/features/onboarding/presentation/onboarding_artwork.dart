import 'package:flutter/material.dart';

import '../../../core/theme/smart_coffee_theme.dart';

enum OnboardingArtworkType { coffee, ordering, benefits }

final class OnboardingArtwork extends StatefulWidget {
  const OnboardingArtwork({
    required this.type,
    required this.height,
    super.key,
  });

  final OnboardingArtworkType type;
  final double height;

  @override
  State<OnboardingArtwork> createState() => _OnboardingArtworkState();
}

final class _OnboardingArtworkState extends State<OnboardingArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
      value: 0.5,
    );

    _floatAnimation = CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOutSine,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_reduceMotion == reduceMotion) {
      return;
    }
    _reduceMotion = reduceMotion;
    _syncAnimation(reduceMotion);
  }

  void _syncAnimation(bool reduceMotion) {
    if (reduceMotion) {
      _floatController.stop();
      _floatController.value = 0.5;
      return;
    }
    if (!_floatController.isAnimating) {
      _floatController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visual = switch (widget.type) {
      OnboardingArtworkType.coffee => const _ArtworkVisual(
        heroIcon: Icons.local_cafe_outlined,
        leftIcon: Icons.bakery_dining_outlined,
        rightIcon: Icons.coffee_outlined,
        accentColor: SmartCoffeeTokens.coffeeBrown,
        badgeAccentColor: SmartCoffeeTokens.caramel,
      ),
      OnboardingArtworkType.ordering => const _ArtworkVisual(
        heroIcon: Icons.shopping_bag_outlined,
        leftIcon: Icons.menu_book_outlined,
        rightIcon: Icons.local_cafe_outlined,
        accentColor: SmartCoffeeTokens.caramel,
        badgeAccentColor: SmartCoffeeTokens.coffeeBrown,
      ),
      OnboardingArtworkType.benefits => const _ArtworkVisual(
        heroIcon: Icons.stars_outlined,
        leftIcon: Icons.local_cafe_outlined,
        rightIcon: Icons.bakery_dining_outlined,
        accentColor: SmartCoffeeTokens.coffeeBrown,
        badgeAccentColor: SmartCoffeeTokens.caramel,
      ),
    };

    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 320.0;
            final maxHeight = constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : widget.height;
            final baseSize = (maxHeight * 0.68).clamp(96.0, 220.0).clamp(
                  96.0,
                  maxWidth * 0.72,
                );
            final badgeSize = (baseSize * 0.32).clamp(44.0, 60.0).clamp(
                  40.0,
                  maxWidth * 0.22,
                );
            final outerSize = baseSize * 1.16;
            final canvasWidth = (outerSize + badgeSize * 0.9).clamp(
              0.0,
              maxWidth,
            );
            final reduceMotion = _reduceMotion ?? false;

            final artwork = Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: outerSize,
                  height: outerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: SmartCoffeeTokens.warmSurface.withValues(alpha: 0.55),
                    border: Border.all(
                      color: SmartCoffeeTokens.border.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                Container(
                  width: baseSize,
                  height: baseSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.surface,
                    border: Border.all(
                      color: SmartCoffeeTokens.border,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: Tween<double>(begin: 0.92, end: 1).animate(
                        animation,
                      ),
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: Icon(
                      visual.heroIcon,
                      key: ValueKey<OnboardingArtworkType>(widget.type),
                      size: baseSize * 0.48,
                      color: visual.accentColor,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: outerSize * 0.16,
                  child: _ArtworkBadge(
                    icon: visual.leftIcon,
                    size: badgeSize,
                    accentColor: visual.badgeAccentColor,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: outerSize * 0.14,
                  child: _ArtworkBadge(
                    icon: visual.rightIcon,
                    size: badgeSize,
                    accentColor: visual.badgeAccentColor,
                  ),
                ),
              ],
            );

            return Center(
              child: SizedBox(
                width: canvasWidth,
                height: outerSize,
                child: reduceMotion
                    ? artwork
                    : AnimatedBuilder(
                        animation: _floatAnimation,
                        child: artwork,
                        builder: (context, child) {
                          final offsetY = (_floatAnimation.value - 0.5) * 10;
                          return Transform.translate(
                            offset: Offset(0, offsetY),
                            child: child,
                          );
                        },
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _ArtworkVisual {
  const _ArtworkVisual({
    required this.heroIcon,
    required this.leftIcon,
    required this.rightIcon,
    required this.accentColor,
    required this.badgeAccentColor,
  });

  final IconData heroIcon;
  final IconData leftIcon;
  final IconData rightIcon;
  final Color accentColor;
  final Color badgeAccentColor;
}

final class _ArtworkBadge extends StatelessWidget {
  const _ArtworkBadge({
    required this.icon,
    required this.size,
    required this.accentColor,
  });

  final IconData icon;
  final double size;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: SmartCoffeeTokens.warmSurface,
        border: Border.all(color: accentColor.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: Icon(
          icon,
          key: ValueKey<IconData>(icon),
          size: size * 0.5,
          color: accentColor,
        ),
      ),
    );
  }
}
