import 'package:flutter/material.dart';
import 'package:promo_carousel/promo_carousel.dart';

/// Examples showing how to use videos in promo carousels
class VideoExamplesPage extends StatelessWidget {
  const VideoExamplesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video Examples')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildButton(
            context,
            'Local Video (Asset)',
            () => _showLocalVideoCarousel(context),
          ),
          _buildButton(
            context,
            'Network Video (HTTP)',
            () => _showNetworkVideoCarousel(context),
          ),
          _buildButton(
            context,
            'Mixed: Local + Network Videos',
            () => _showMixedVideoCarousel(context),
          ),
          _buildButton(
            context,
            'Video with Custom Controls',
            () => _showCustomControlsCarousel(context),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    String text,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
        child: Text(text),
      ),
    );
  }

  void _showLocalVideoCarousel(BuildContext context) {
    PromoCarousel.show(
      context: context,
      slides: [
        PromoSlide(
          id: 'local_video_1',
          title: 'Welcome Tutorial',
          subtitle: 'Learn the basics in 30 seconds',
          visualType: PromoVisualType.video,
          videoAsset: 'assets/videos/promo_video.mp4',
          cta: PromoCTA(text: 'Continue', action: PromoAction.close),
          rules: const PromoRules(showOnce: true),
          semanticLabel: 'Welcome tutorial video',
        ),
        PromoSlide(
          id: 'local_video_2',
          title: 'Advanced Features',
          subtitle: 'Discover what you can do',
          visualType: PromoVisualType.video,
          videoAsset: 'assets/videos/promo_video.mp4',
          cta: PromoCTA(
            text: 'Get Started',
            action: PromoAction.navigate,
            target: '/home',
          ),
          rules: const PromoRules(),
        ),
      ],
      config: const PromoCarouselConfig(
        showProgressBar: true,
        autoAdvance: false, // Don't auto-advance during video
      ),
      onAction: (action, target) {
        print('Action: $action -> $target');
      },
    );
  }

  void _showNetworkVideoCarousel(BuildContext context) {
    PromoCarousel.show(
      context: context,
      slides: [
        PromoSlide(
          id: 'network_video_1',
          title: 'Latest Product Demo',
          subtitle: 'Streamed directly from our servers',
          visualType: PromoVisualType.video,
          videoAsset:
              'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
          cta: PromoCTA(
            text: 'Watch Now',
            action: PromoAction.openFeature,
            target: 'video_player',
          ),
          rules: const PromoRules(),
          metadata: {'video_type': 'network', 'cdn': 'google_cloud'},
        ),
        PromoSlide(
          id: 'network_video_2',
          title: 'Customer Testimonial',
          subtitle: 'Hear from our users',
          visualType: PromoVisualType.video,
          showVideoControls: false,
          videoAsset:
              'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
          cta: PromoCTA(
            text: 'Learn More',
            action: PromoAction.navigate,
            target: '/testimonials',
          ),
          rules: const PromoRules(),
        ),
      ],
      config: const PromoCarouselConfig(
        showProgressBar: true,
        backdropBlur: 5.0,
      ),
      analytics: PromoCarouselAnalytics(
        onSlideViewed: (slideId, index) {
          print('📹 Video viewed: $slideId');
        },
      ),
      onAction: (action, target) {
        print('Action: $action -> $target');
      },
    );
  }

  void _showMixedVideoCarousel(BuildContext context) {
    PromoCarousel.show(
      context: context,
      slides: [
        PromoSlide(
          id: 'welcome',
          title: 'Welcome!',
          subtitle: 'Let us show you around',
          visualType: PromoVisualType.featureHighlight,
          cta: PromoCTA(
            text: 'Start Tour',
            action: PromoAction.navigate,
            target: '/tour',
          ),
          rules: const PromoRules(),
        ),
        PromoSlide(
          id: 'local_demo',
          title: 'Quick Tour',
          subtitle: 'Local asset video',
          visualType: PromoVisualType.video,
          videoAsset: 'assets/videos/promo_video.mp4',
          cta: PromoCTA(
            text: 'Next',
            action: PromoAction.navigate,
            target: '/next',
          ),
          rules: const PromoRules(),
        ),
        PromoSlide(
          id: 'network_promo',
          title: 'Latest Updates',
          subtitle: 'Streamed live from our CDN',
          visualType: PromoVisualType.video,
          videoAsset:
              'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
          cta: PromoCTA(
            text: 'Watch Full Video',
            action: PromoAction.openFeature,
            target: 'video_library',
          ),
          rules: const PromoRules(),
        ),
        PromoSlide(
          id: 'upgrade',
          title: 'Upgrade to Premium',
          subtitle: 'Get access to exclusive content',
          visualType: PromoVisualType.featureHighlight,
          cta: PromoCTA(text: 'Upgrade Now', action: PromoAction.openPaywall),
          rules: const PromoRules(userSegments: ['free_tier']),
        ),
      ],
      config: PromoCarouselConfig.announcement(),
      onAction: (action, target) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Action: $action → $target')));
      },
    );
  }

  void _showCustomControlsCarousel(BuildContext context) {
    PromoCarousel.show(
      context: context,
      slides: [
        PromoSlide(
          id: 'custom_video',
          title: 'Product Showcase',
          subtitle: 'With custom playback controls',
          visualType: PromoVisualType.custom,
          cta: PromoCTA(
            text: 'Explore Product',
            action: PromoAction.navigate,
            target: '/product',
          ),
          rules: const PromoRules(),
          customContentBuilder: (context) {
            // Custom video widget with your own controls
            return PromoVideoPlayer(
              videoSource:
                  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
              isNetwork: true,
              autoPlay: false, // Manual play
              loop: true,
              showControls: true,
            );
          },
        ),
      ],
      config: const PromoCarouselConfig(
        autoAdvance: false,
        enableTapToAdvance: false,
      ),
      onAction: (action, target) {
        print('Action: $action -> $target');
      },
    );
  }
}

class VideoSlideExamples {
  /// Example 1: Simple network video
  static PromoSlide networkVideoSlide() {
    return PromoSlide(
      id: 'network_video',
      title: 'Watch Our Story',
      subtitle: 'Streamed in HD',
      visualType: PromoVisualType.video,
      videoAsset:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      cta: PromoCTA(text: 'Continue', action: PromoAction.close),
      rules: const PromoRules(showOnce: true),
    );
  }

  /// Example 2: Local asset video
  static PromoSlide localVideoSlide() {
    return PromoSlide(
      id: 'local_video',
      title: 'Tutorial',
      subtitle: 'Learn in 60 seconds',
      visualType: PromoVisualType.video,
      videoAsset: 'assets/videos/promo_video.mp4',
      cta: PromoCTA(
        text: 'Start Learning',
        action: PromoAction.navigate,
        target: '/lessons',
      ),
      rules: const PromoRules(),
    );
  }

  /// Example 3: Video with analytics tracking
  static PromoSlide analyticsVideoSlide() {
    return PromoSlide(
      id: 'tracked_video',
      title: 'Premium Features',
      subtitle: 'See what you\'re missing',
      visualType: PromoVisualType.video,
      videoAsset: 'https://cdn.example.com/premium_demo.mp4',
      cta: PromoCTA(text: 'Upgrade', action: PromoAction.openPaywall),
      rules: const PromoRules(userSegments: ['free_tier', 'trial']),
      metadata: {
        'video_type': 'promo',
        'campaign': 'premium_q1_2025',
        'tracking_id': 'vid_001',
      },
    );
  }

  /// Example 4: Custom video player with user data
  static PromoSlide customVideoSlideWithUserData(String userName) {
    return PromoSlide(
      id: 'personalized_video',
      title: 'Your Personal Journey',
      subtitle: 'Created just for you',
      visualType: PromoVisualType.custom,
      cta: PromoCTA(
        text: 'View My Stats',
        action: PromoAction.openFeature,
        target: 'user_stats',
      ),
      rules: const PromoRules(showOnce: true),
      customContentBuilder: (context) {
        return Column(
          children: [
            PromoVideoPlayer(
              videoSource: 'https://api.example.com/users/video?name=$userName',
              isNetwork: true,
              autoPlay: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Your personalized highlights, $userName!',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        );
      },
    );
  }

  /// Example 5: Conditional video based on network quality
  static PromoSlide adaptiveVideoSlide({required bool hasGoodConnection}) {
    final videoUrl = hasGoodConnection
        ? 'https://cdn.example.com/video_hd.mp4'
        : 'https://cdn.example.com/video_sd.mp4';

    return PromoSlide(
      id: 'adaptive_video',
      title: 'New Feature Demo',
      subtitle: hasGoodConnection
          ? 'Streaming in HD'
          : 'Streaming in SD (slow connection)',
      visualType: PromoVisualType.video,
      videoAsset: videoUrl,
      cta: PromoCTA(
        text: 'Try Now',
        action: PromoAction.openFeature,
        target: 'new_feature',
      ),
      rules: const PromoRules(),
      metadata: {'quality': hasGoodConnection ? 'hd' : 'sd'},
    );
  }
}
