import 'package:flutter/material.dart';

import '../models/promo_slide.dart';

/// Builds the appropriate content widget based on slide configuration
class PromoSlideContent extends StatelessWidget {
  /// The slide to display
  final PromoSlide slide;

  /// Creates a new [PromoSlideContent]
  const PromoSlideContent({super.key, required this.slide});

  @override
  Widget build(BuildContext context) {
    // Custom content takes precedence
    if (slide.customContentBuilder != null) {
      return slide.customContentBuilder!(context);
    }

    // Fall back to built-in visual types
    switch (slide.visualType) {
      case PromoVisualType.image:
        return _buildImageContent(context);
      case PromoVisualType.searchBar:
        return _buildSearchBarContent(context);
      case PromoVisualType.featureHighlight:
        return _buildFeatureHighlight(context);
      case PromoVisualType.animation:
        return _buildAnimationContent(context);
      case PromoVisualType.custom:
        return _buildDefaultContent(context);
    }
  }

  Widget _buildImageContent(BuildContext context) {
    if (slide.imageAsset == null) {
      return _buildDefaultContent(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(slide.imageAsset!, height: 200, fit: BoxFit.cover),
    );
  }

  Widget _buildSearchBarContent(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search, color: Colors.grey[400], size: 20),
              const SizedBox(width: 8),
              Text(
                'your search history is loading...',
                style: TextStyle(color: Colors.grey[400], fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureHighlight(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.purple[700]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(
          Icons.star,
          size: 80,
          color: Colors.white.withValues(alpha: 0.9),
        ),
      ),
    );
  }

  Widget _buildAnimationContent(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildDefaultContent(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(
          Icons.info_outline,
          size: 64,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
