/// Promo Carousel
///
/// A Flutter package for displaying promotional carousels with dynamic content.
library;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/controllers/promo_carousel_controller.dart';
import 'src/models/promo_carousel_config.dart';
import 'src/models/promo_slide.dart';
import 'src/widgets/promo_carousel_modal.dart';

// Controllers
export 'src/controllers/promo_carousel_controller.dart';

// Localizations
export 'src/l10n/promo_localizations.dart';

// Models
export 'src/models/promo_carousel_config.dart';
export 'src/models/promo_slide.dart';

// Widgets
export 'src/widgets/promo_carousel_modal.dart';
export 'src/widgets/promo_slide_content.dart';
export 'src/widgets/promo_video_player.dart';

/// Main entry point for the promo carousel package
class PromoCarousel {
  /// Global debug mode flag
  static bool debugMode = false;

  /// Shows the promotional carousel modal
  ///
  /// [context] - The build context
  ///
  /// [slides] - List of slides to display
  ///
  /// [config] - Optional configuration for appearance and behavior
  ///
  /// [analytics] - Optional analytics callbacks for tracking
  ///
  /// [onAction] - Callback when a CTA is tapped
  ///
  /// [onDismiss] - Callback when the modal is dismissed
  ///
  /// [respectRules] - Whether to filter slides based on their rules (default: true)
  ///
  /// [currentVersion] - Current app version for version-based filtering
  ///
  /// [currentUserSegments] - Current user segments for segment-based filtering
  ///
  /// [currentDeviceType] - Current device type for device-based filtering
  static Future<void> show({
    required BuildContext context,
    required List<PromoSlide> slides,
    PromoCarouselConfig config = const PromoCarouselConfig(),
    PromoCarouselAnalytics? analytics,
    Function(PromoAction action, String? target)? onAction,
    VoidCallback? onDismiss,
    bool respectRules = true,
    String? currentVersion,
    List<String>? currentUserSegments,
    DeviceType? currentDeviceType,
    String? currentCountry,
    String? currentRegion,
  }) async {
    // Apply global debug mode
    final effectiveConfig = config.copyWith(
      debugMode: debugMode || config.debugMode,
    );

    // Filter slides based on rules if needed
    final filteredSlides = respectRules
        ? await PromoCarouselController.filterSlides(
            slides,
            currentVersion: currentVersion,
            currentUserSegments: currentUserSegments,
            currentDeviceType: currentDeviceType,
            currentCountry: currentCountry,
            currentRegion: currentRegion,
            debugMode: effectiveConfig.debugMode,
          )
        : slides;

    // Don't show if no slides remain after filtering
    if (filteredSlides.isEmpty) {
      if (effectiveConfig.debugMode) {
        debugPrint('PromoCarousel: No slides to show after filtering');
      }
      return;
    }

    if (!context.mounted) return;

    return showDialog(
      context: context,
      barrierDismissible: effectiveConfig.barrierDismissible,
      barrierColor: effectiveConfig.barrierColor,
      builder: (context) => PromoCarouselModal(
        slides: filteredSlides,
        config: effectiveConfig,
        analytics: analytics,
        onAction: onAction,
        onDismiss: onDismiss,
      ),
    );
  }

  /// Shows the carousel in preview mode (ignores all rules)
  ///
  /// Useful for testing and debugging
  static Future<void> showPreview({
    required BuildContext context,
    required List<PromoSlide> slides,
    PromoCarouselConfig config = const PromoCarouselConfig(),
    PromoCarouselAnalytics? analytics,
    Function(PromoAction action, String? target)? onAction,
    VoidCallback? onDismiss,
  }) async {
    return show(
      context: context,
      slides: slides,
      config: config.copyWith(debugMode: true),
      analytics: analytics,
      onAction: onAction,
      onDismiss: onDismiss,
      respectRules: false,
    );
  }

  /// Shows the carousel as a bottom sheet
  static Future<void> showBottomSheet({
    required BuildContext context,
    required List<PromoSlide> slides,
    PromoCarouselConfig? config,
    PromoCarouselAnalytics? analytics,
    Function(PromoAction action, String? target)? onAction,
    VoidCallback? onDismiss,
    bool respectRules = true,
    String? currentVersion,
    List<String>? currentUserSegments,
    DeviceType? currentDeviceType,
    String? currentCountry,
    String? currentRegion,
  }) async {
    final bottomSheetConfig = (config ?? const PromoCarouselConfig()).copyWith(
      displayMode: DisplayMode.bottomSheet,
    );

    return show(
      context: context,
      slides: slides,
      config: bottomSheetConfig,
      analytics: analytics,
      onAction: onAction,
      onDismiss: onDismiss,
      respectRules: respectRules,
      currentVersion: currentVersion,
      currentUserSegments: currentUserSegments,
      currentDeviceType: currentDeviceType,
      currentCountry: currentCountry,
      currentRegion: currentRegion,
    );
  }

  /// Shows the carousel in fullscreen mode
  static Future<void> showFullscreen({
    required BuildContext context,
    required List<PromoSlide> slides,
    PromoCarouselConfig? config,
    PromoCarouselAnalytics? analytics,
    Function(PromoAction action, String? target)? onAction,
    VoidCallback? onDismiss,
    bool respectRules = true,
    String? currentVersion,
    List<String>? currentUserSegments,
    DeviceType? currentDeviceType,
    String? currentCountry,
    String? currentRegion,
  }) async {
    final fullscreenConfig = (config ?? const PromoCarouselConfig()).copyWith(
      displayMode: DisplayMode.fullscreen,
    );

    return show(
      context: context,
      slides: slides,
      config: fullscreenConfig,
      analytics: analytics,
      onAction: onAction,
      onDismiss: onDismiss,
      respectRules: respectRules,
      currentVersion: currentVersion,
      currentUserSegments: currentUserSegments,
      currentDeviceType: currentDeviceType,
      currentCountry: currentCountry,
      currentRegion: currentRegion,
    );
  }

  /// Loads slides from JSON
  ///
  /// Useful for remote config integration
  static List<PromoSlide> fromJson(List<dynamic> jsonList) {
    return PromoSlide.listFromJson(jsonList);
  }

  /// Checks if any of the given slides should be shown
  static Future<bool> shouldShowAny(
    List<PromoSlide> slides, {
    String? currentVersion,
    List<String>? currentUserSegments,
    DeviceType? currentDeviceType,
    String? currentCountry,
    String? currentRegion,
  }) async {
    final filtered = await PromoCarouselController.filterSlides(
      slides,
      currentVersion: currentVersion,
      currentUserSegments: currentUserSegments,
      currentDeviceType: currentDeviceType,
      currentCountry: currentCountry,
      currentRegion: currentRegion,
    );
    return filtered.isNotEmpty;
  }

  /// Clears the "seen" state for a specific slide
  static Future<void> resetSlide(String slideId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('promo_seen_$slideId');

      if (debugMode) {
        debugPrint('PromoCarousel: Reset slide $slideId');
      }
    } catch (e) {
      if (debugMode) {
        debugPrint('PromoCarousel: Error resetting slide: $e');
      }
    }
  }

  /// Clears the "seen" state for multiple slides
  static Future<void> resetSlides(List<String> slideIds) async {
    for (final slideId in slideIds) {
      await resetSlide(slideId);
    }
  }

  /// Clears the "seen" state for all slides
  static Future<void> resetAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where(
        (key) => key.startsWith('promo_seen_'),
      );
      for (final key in keys) {
        await prefs.remove(key);
      }

      if (debugMode) {
        debugPrint('PromoCarousel: Reset all slides (${keys.length} total)');
      }
    } catch (e) {
      if (debugMode) {
        debugPrint('PromoCarousel: Error resetting all slides: $e');
      }
    }
  }

  /// Checks if a specific slide has been seen
  static Future<bool> hasSeenSlide(String slideId) async {
    return PromoCarouselController.hasSeenSlide(slideId);
  }

  /// Gets all seen slide IDs
  static Future<List<String>> getSeenSlides() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where(
        (key) => key.startsWith('promo_seen_'),
      );
      return keys.map((key) => key.replaceFirst('promo_seen_', '')).toList();
    } catch (e) {
      if (debugMode) {
        debugPrint('PromoCarousel: Error getting seen slides: $e');
      }
      return [];
    }
  }

  /// Exports analytics data for all seen slides
  static Future<Map<String, dynamic>> exportAnalytics() async {
    final seenSlides = await getSeenSlides();
    return {
      'seen_slides': seenSlides,
      'total_seen': seenSlides.length,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}
