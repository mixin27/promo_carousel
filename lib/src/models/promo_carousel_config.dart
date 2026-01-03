import 'package:flutter/material.dart';

/// Configuration for the appearance and behavior of the carousel
class PromoCarouselConfig {
  /// Card border radius
  final double borderRadius;

  /// Card elevation
  final double elevation;

  /// Overlay barrier color
  final Color barrierColor;

  /// Whether the modal is dismissible by tapping outside
  final bool barrierDismissible;

  /// Card padding
  final EdgeInsets cardPadding;

  /// Whether to show the close button
  final bool showCloseButton;

  /// Whether to show "Don't show again" option
  final bool showDontShowAgain;

  /// Animation duration for page transitions
  final Duration transitionDuration;

  /// Creates a new [PromoCarouselConfig]
  const PromoCarouselConfig({
    this.borderRadius = 24.0,
    this.elevation = 8.0,
    this.barrierColor = const Color(0x80000000),
    this.barrierDismissible = true,
    this.cardPadding = const EdgeInsets.all(24.0),
    this.showCloseButton = true,
    this.showDontShowAgain = false,
    this.transitionDuration = const Duration(milliseconds: 300),
  });
}
