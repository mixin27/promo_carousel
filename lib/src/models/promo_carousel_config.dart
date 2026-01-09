import 'package:flutter/material.dart';

import 'promo_slide.dart';

/// Haptic feedback intensity
enum HapticType {
  /// Light haptic feedback
  light,

  /// Medium haptic feedback
  medium,

  /// Heavy haptic feedback
  heavy,

  /// No haptic feedback
  none,
}

/// Configuration for the appearance and behavior of the carousel
class PromoCarouselConfig {
  // ========== Appearance ==========

  /// Card border radius
  final double borderRadius;

  /// Card elevation
  final double elevation;

  /// Overlay barrier color
  final Color barrierColor;

  /// Card padding
  final EdgeInsets cardPadding;

  /// Backdrop blur intensity (0 = no blur)
  final double backdropBlur;

  /// Display mode
  final DisplayMode displayMode;

  // ========== Behavior ==========

  /// Whether the modal is dismissible by tapping outside
  final bool barrierDismissible;

  /// Whether to show the close button
  final bool showCloseButton;

  /// Whether to show "Don't show again" option
  final bool showDontShowAgain;

  /// Whether to show skip all button
  final bool showSkipButton;

  /// Text for skip button. If null, uses localized "Skip".
  final String? skipButtonText;

  /// Enable swipe gestures
  final bool enableSwipeGestures;

  /// Enable tap to advance to next slide
  final bool enableTapToAdvance;

  /// Swipe threshold (0.0 to 1.0)
  final double swipeThreshold;

  // ========== Animation ==========

  /// Animation duration for page transitions
  final Duration transitionDuration;

  /// Transition type
  final TransitionType transitionType;

  /// Transition curve
  final Curve transitionCurve;

  // ========== Auto-advance ==========

  /// Enable auto-advance
  final bool autoAdvance;

  /// Duration to show each slide before auto-advancing
  final Duration autoAdvanceDuration;

  /// Pause auto-advance on user interaction
  final bool pauseOnInteraction;

  // ========== Progress Indicators ==========

  /// Whether to show progress bar
  final bool showProgressBar;

  /// Progress bar position
  final ProgressPosition progressBarPosition;

  /// Custom page indicator builder
  final Widget Function(BuildContext context, int currentPage, int totalPages)?
  indicatorBuilder;

  // ========== Accessibility ==========

  /// Enable haptic feedback
  final bool enableHaptics;

  /// Haptic feedback type
  final HapticType hapticFeedbackType;

  /// Respect system reduced motion settings
  final bool respectReducedMotion;

  // ========== Debug ==========

  /// Show debug information
  final bool debugMode;

  // ========== Feedback & Advanced Animation ==========

  /// Global audio feedback for slide changes
  final String? slideChangeSound;

  /// Global audio feedback for CTA clicks
  final String? ctaClickSound;

  /// Whether to enable hero animations between slides
  final bool enableHeroAnimations;

  /// Creates a new [PromoCarouselConfig]
  const PromoCarouselConfig({
    // Appearance
    this.borderRadius = 24.0,
    this.elevation = 8.0,
    this.barrierColor = const Color(0x80000000),
    this.cardPadding = const EdgeInsets.all(24.0),
    this.backdropBlur = 0.0,
    this.displayMode = DisplayMode.dialog,

    // Behavior
    this.barrierDismissible = true,
    this.showCloseButton = true,
    this.showDontShowAgain = false,
    this.showSkipButton = false,
    this.skipButtonText,
    this.enableSwipeGestures = true,
    this.enableTapToAdvance = false,
    this.swipeThreshold = 0.3,

    // Animation
    this.transitionDuration = const Duration(milliseconds: 300),
    this.transitionType = TransitionType.slide,
    this.transitionCurve = Curves.easeInOut,

    // Auto-advance
    this.autoAdvance = false,
    this.autoAdvanceDuration = const Duration(seconds: 5),
    this.pauseOnInteraction = true,

    // Progress
    this.showProgressBar = false,
    this.progressBarPosition = ProgressPosition.top,
    this.indicatorBuilder,

    // Accessibility
    this.enableHaptics = true,
    this.hapticFeedbackType = HapticType.light,
    this.respectReducedMotion = true,

    // Debug
    this.debugMode = false,

    // Feedback
    this.slideChangeSound,
    this.ctaClickSound,
    this.enableHeroAnimations = true,
  });

  /// Creates a config optimized for onboarding flows
  factory PromoCarouselConfig.onboarding() {
    return const PromoCarouselConfig(
      displayMode: DisplayMode.fullscreen,
      showCloseButton: false,
      showSkipButton: true,
      autoAdvance: false,
      showProgressBar: true,
      enableSwipeGestures: true,
    );
  }

  /// Creates a config optimized for feature announcements
  factory PromoCarouselConfig.announcement() {
    return const PromoCarouselConfig(
      displayMode: DisplayMode.dialog,
      showCloseButton: true,
      showSkipButton: false,
      autoAdvance: true,
      autoAdvanceDuration: Duration(seconds: 6),
      backdropBlur: 5.0,
    );
  }

  /// Creates a config optimized for marketing promos
  factory PromoCarouselConfig.marketing() {
    return const PromoCarouselConfig(
      displayMode: DisplayMode.bottomSheet,
      showCloseButton: true,
      showDontShowAgain: true,
      autoAdvance: false,
      backdropBlur: 10.0,
      transitionType: TransitionType.fade,
    );
  }

  /// Creates a new [PromoCarouselConfig] with the specified properties
  PromoCarouselConfig copyWith({
    double? borderRadius,
    double? elevation,
    Color? barrierColor,
    EdgeInsets? cardPadding,
    double? backdropBlur,
    DisplayMode? displayMode,
    bool? barrierDismissible,
    bool? showCloseButton,
    bool? showDontShowAgain,
    bool? showSkipButton,
    String? skipButtonText,
    bool? enableSwipeGestures,
    bool? enableTapToAdvance,
    double? swipeThreshold,
    Duration? transitionDuration,
    TransitionType? transitionType,
    Curve? transitionCurve,
    bool? autoAdvance,
    Duration? autoAdvanceDuration,
    bool? pauseOnInteraction,
    bool? showProgressBar,
    ProgressPosition? progressBarPosition,
    Widget Function(BuildContext, int, int)? indicatorBuilder,
    bool? enableHaptics,
    HapticType? hapticFeedbackType,
    bool? respectReducedMotion,
    bool? debugMode,
    String? slideChangeSound,
    String? ctaClickSound,
    bool? enableHeroAnimations,
  }) {
    return PromoCarouselConfig(
      borderRadius: borderRadius ?? this.borderRadius,
      elevation: elevation ?? this.elevation,
      barrierColor: barrierColor ?? this.barrierColor,
      cardPadding: cardPadding ?? this.cardPadding,
      backdropBlur: backdropBlur ?? this.backdropBlur,
      displayMode: displayMode ?? this.displayMode,
      barrierDismissible: barrierDismissible ?? this.barrierDismissible,
      showCloseButton: showCloseButton ?? this.showCloseButton,
      showDontShowAgain: showDontShowAgain ?? this.showDontShowAgain,
      showSkipButton: showSkipButton ?? this.showSkipButton,
      skipButtonText: skipButtonText ?? this.skipButtonText,
      enableSwipeGestures: enableSwipeGestures ?? this.enableSwipeGestures,
      enableTapToAdvance: enableTapToAdvance ?? this.enableTapToAdvance,
      swipeThreshold: swipeThreshold ?? this.swipeThreshold,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      transitionType: transitionType ?? this.transitionType,
      transitionCurve: transitionCurve ?? this.transitionCurve,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      autoAdvanceDuration: autoAdvanceDuration ?? this.autoAdvanceDuration,
      pauseOnInteraction: pauseOnInteraction ?? this.pauseOnInteraction,
      showProgressBar: showProgressBar ?? this.showProgressBar,
      progressBarPosition: progressBarPosition ?? this.progressBarPosition,
      indicatorBuilder: indicatorBuilder ?? this.indicatorBuilder,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      hapticFeedbackType: hapticFeedbackType ?? this.hapticFeedbackType,
      respectReducedMotion: respectReducedMotion ?? this.respectReducedMotion,
      debugMode: debugMode ?? this.debugMode,
      slideChangeSound: slideChangeSound ?? this.slideChangeSound,
      ctaClickSound: ctaClickSound ?? this.ctaClickSound,
      enableHeroAnimations: enableHeroAnimations ?? this.enableHeroAnimations,
    );
  }
}

/// Analytics callbacks for tracking user interactions
class PromoCarouselAnalytics {
  /// Called when a slide becomes visible
  final void Function(String slideId, int index)? onSlideViewed;

  /// Called when user skips a slide
  final void Function(String slideId, int index)? onSlideSkipped;

  /// Called when user clicks a CTA
  final void Function(String slideId, PromoAction action, String? target)?
  onCTAClicked;

  /// Called when user completes the entire carousel
  final void Function(List<String> viewedSlideIds)? onCarouselCompleted;

  /// Called when user dismisses the carousel early
  final void Function(int lastViewedIndex, List<String> viewedSlideIds)?
  onCarouselDismissed;

  /// Called when carousel is skipped entirely
  final VoidCallback? onSkipAll;

  /// Creates a new [PromoCarouselAnalytics]
  const PromoCarouselAnalytics({
    this.onSlideViewed,
    this.onSlideSkipped,
    this.onCTAClicked,
    this.onCarouselCompleted,
    this.onCarouselDismissed,
    this.onSkipAll,
  });
}
