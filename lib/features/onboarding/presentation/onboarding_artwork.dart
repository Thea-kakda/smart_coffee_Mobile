import 'package:flutter/material.dart';

import '../../../core/theme/smart_coffee_theme.dart';

enum OnboardingArtworkType { coffee, ordering, benefits }

final class OnboardingArtwork extends StatelessWidget {
  const OnboardingArtwork({
    required this.type,
    required this.height,
    super.key,
  });

  final OnboardingArtworkType type;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (heroIcon, leftIcon, rightIcon) = switch (type) {
      OnboardingArtworkType.coffee => (
        Icons.local_cafe_outlined,
        Icons.bakery_dining_outlined,
        Icons.coffee_outlined,
      ),
      OnboardingArtworkType.ordering => (
        Icons.shopping_bag_outlined,
        Icons.menu_book_outlined,
        Icons.local_cafe_outlined,
      ),
      OnboardingArtworkType.benefits => (
        Icons.stars_outlined,
        Icons.local_cafe_outlined,
        Icons.bakery_dining_outlined,
      ),
    };

    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: height * 0.68,
                  height: height * 0.68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.surface,
                    border: Border.all(
                      color: SmartCoffeeTokens.border,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    heroIcon,
                    size: height * 0.34,
                    color: SmartCoffeeTokens.coffeeBrown,
                  ),
                ),
                Align(
                  alignment: const Alignment(-0.88, -0.5),
                  child: _ArtworkBadge(icon: leftIcon),
                ),
                Align(
                  alignment: const Alignment(0.88, 0.52),
                  child: _ArtworkBadge(icon: rightIcon),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _ArtworkBadge extends StatelessWidget {
  const _ArtworkBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: SmartCoffeeTokens.warmSurface,
        border: Border.all(color: SmartCoffeeTokens.caramel),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 28, color: SmartCoffeeTokens.caramel),
    );
  }
}
