import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/promo_slide.dart';
import 'promo_video_player.dart';

/// Builds the appropriate content widget based on slide configuration
class PromoSlideContent extends StatelessWidget {
  /// The slide to display
  final PromoSlide slide;

  /// Whether to enable Hero animations
  final bool enableHeroAnimations;

  /// Creates a new [PromoSlideContent]
  const PromoSlideContent({
    super.key,
    required this.slide,
    this.enableHeroAnimations = false,
  });

  @override
  Widget build(BuildContext context) {
    // Custom content takes precedence
    if (slide.customContentBuilder != null) {
      return slide.customContentBuilder!(context);
    }

    // Fall back to built-in visual types
    Widget content;
    switch (slide.visualType) {
      case PromoVisualType.image:
        content = _buildImageContent(context);
        break;
      case PromoVisualType.video:
        content = _buildVideoContent(context);
        break;
      case PromoVisualType.searchBar:
        content = _buildSearchBarContent(context);
        break;
      case PromoVisualType.featureHighlight:
        content = _buildFeatureHighlight(context);
        break;
      case PromoVisualType.animation:
        content = _buildAnimationContent(context);
        break;
      case PromoVisualType.custom:
        content = _buildDefaultContent(context);
        break;
    }

    if (slide.heroTag != null && enableHeroAnimations) {
      return Hero(tag: slide.heroTag!, child: content);
    }

    return content;
  }

  Widget _buildImageContent(BuildContext context) {
    if (slide.imageAsset == null) {
      return _buildDefaultContent(context);
    }

    final isNetwork =
        slide.imageAsset!.startsWith('http://') ||
        slide.imageAsset!.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: isNetwork
          ? CachedNetworkImage(
              imageUrl: slide.imageAsset!,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                height: 200,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) =>
                  _buildErrorContent(context, 'Image failed to load'),
            )
          : Image.asset(
              slide.imageAsset!,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildErrorContent(context, 'Image failed to load');
              },
            ),
    );
  }

  Widget _buildVideoContent(BuildContext context) {
    if (slide.videoAsset == null) {
      return _buildDefaultContent(context);
    }

    // Detect if video is from network or local asset
    final isNetworkVideo =
        slide.videoAsset!.startsWith('http://') ||
        slide.videoAsset!.startsWith('https://');

    // Use the full video player widget
    return PromoVideoPlayer(
      videoSource: slide.videoAsset!,
      isNetwork: isNetworkVideo,
      autoPlay: true,
      loop: false,
      showControls: slide.showVideoControls,
    );
  }

  Widget _buildSearchBarContent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.scale(scale: 0.8 + (0.2 * value), child: child),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.search,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(width: 8),
                _buildTypingAnimation(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypingAnimation(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: 30),
      duration: const Duration(milliseconds: 2000),
      builder: (context, value, child) {
        final text = 'your search history is loading...'.substring(
          0,
          value.clamp(0, 30),
        );
        return Text(
          text,
          style: TextStyle(
            color: isDark ? Colors.grey[400] : Colors.grey[600],
            fontSize: 14,
          ),
        );
      },
    );
  }

  Widget _buildFeatureHighlight(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Container(
          height: 200,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.lerp(Colors.blue[700], Colors.blue[900], 1 - value)!,
                Color.lerp(Colors.purple[700], Colors.purple[900], 1 - value)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              transform: GradientRotation(value * 0.5),
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withValues(alpha: 0.3 * value),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: Transform.scale(
              scale: 0.5 + (0.5 * value),
              child: Opacity(
                opacity: value,
                child: const Icon(Icons.star, size: 80, color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimationContent(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(seconds: 2),
          builder: (context, value, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                // Outer ring
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: value * 0.3),
                      width: 2,
                    ),
                  ),
                ),
                // Middle ring
                Transform.scale(
                  scale: 0.7,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: value * 0.5),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                // Inner circle
                Transform.scale(
                  scale: 0.5 + (0.1 * value),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.2),
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      size: 40,
                      color: Theme.of(context).colorScheme.primary,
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

  Widget _buildDefaultContent(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color:
            slide.backgroundColor ??
            Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.info_outline,
              size: 64,
              color: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              slide.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorContent(BuildContext context, String message) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
