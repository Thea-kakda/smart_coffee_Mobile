import 'package:flutter/material.dart';

import '../theme/smart_coffee_theme.dart';

/// Displays a backend-provided product image URL with safe validation,
/// loading indicator, and placeholder fallback for missing/invalid/failed URLs.
final class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = SmartCoffeeTokens.radius,
    this.fit = BoxFit.cover,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  static bool isValidNetworkUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      return false;
    }
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return false;
    }
    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  @override
  Widget build(BuildContext context) {
    final valid = isValidNetworkUrl(imageUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child:
            valid
                ? Image.network(
                  imageUrl!.trim(),
                  width: width,
                  height: height,
                  fit: fit,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }
                    return _Placeholder(
                      child: const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const _Placeholder(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Color(0xFF5F6C68),
                      ),
                    );
                  },
                )
                : const _Placeholder(
                  child: Icon(
                    Icons.local_cafe_outlined,
                    color: Color(0xFF5F6C68),
                  ),
                ),
      ),
    );
  }
}

final class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: SmartCoffeeTokens.warmSurface,
      child: Center(child: child),
    );
  }
}
