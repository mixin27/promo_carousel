import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/promo_carousel_controller.dart';
import 'models/promo_carousel_config.dart';
import 'models/promo_slide.dart';
import 'widgets/promo_carousel_modal.dart';

/// Main entry point for the promo carousel package
class PromoCarousel {
  /// Shows the promotional carousel modal
  ///
  /// [context] - The build context
  /// [slides] - List of slides to display
  /// [config] - Optional configuration for appearance and behavior
  /// [onAction] - Callback when a CTA is tapped
  /// [onDismiss] - Callback when the modal is dismissed
  /// [respectRules] - Whether to filter slides based on their rules (default: true)
  static Future<void> show({
    required BuildContext context,
    required List<PromoSlide> slides,
    PromoCarouselConfig config = const PromoCarouselConfig(),
    Function(PromoAction action, String? target)? onAction,
    VoidCallback? onDismiss,
    bool respectRules = true,
  }) async {
    // Filter slides based on rules if needed
    final filteredSlides = respectRules
        ? await PromoCarouselController.filterSlides(slides)
        : slides;

    // Don't show if no slides remain after filtering
    if (filteredSlides.isEmpty) {
      return;
    }

    if (!context.mounted) return;

    return showDialog(
      context: context,
      barrierDismissible: config.barrierDismissible,
      barrierColor: config.barrierColor,
      builder: (context) => PromoCarouselModal(
        slides: filteredSlides,
        config: config,
        onAction: onAction,
        onDismiss: onDismiss,
      ),
    );
  }

  /// Clears the "seen" state for a specific slide
  static Future<void> resetSlide(String slideId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('promo_seen_$slideId');
  }

  /// Clears the "seen" state for all slides
  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((key) => key.startsWith('promo_seen_'));
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}
