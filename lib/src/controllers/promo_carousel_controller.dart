import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/promo_carousel_config.dart';
import '../models/promo_slide.dart';

/// Controller for managing carousel state and persistence
class PromoCarouselController extends ChangeNotifier {
  /// Page controller for carousel navigation
  final PageController pageController;

  /// List of slides to display
  final List<PromoSlide> slides;

  /// Carousel configuration
  final PromoCarouselConfig config;

  /// Analytics callbacks
  final PromoCarouselAnalytics? analytics;

  int _currentPage = 0;
  bool _dontShowAgain = false;
  Timer? _autoAdvanceTimer;
  bool _isAutoAdvancePaused = false;
  final Set<String> _viewedSlideIds = {};
  final AudioPlayer _audioPlayer = AudioPlayer();

  /// Creates a new [PromoCarouselController]
  PromoCarouselController({
    required this.slides,
    required this.config,
    this.analytics,
  }) : pageController = PageController() {
    pageController.addListener(_onPageChanged);

    // Start auto-advance if enabled
    if (config.autoAdvance) {
      _startAutoAdvance();
    }

    // Track first slide view
    _trackSlideView(0);
  }

  /// Current page index
  int get currentPage => _currentPage;

  /// Whether "Don't show again" is selected
  bool get dontShowAgain => _dontShowAgain;

  /// Total number of slides
  int get totalPages => slides.length;

  /// Whether the current page is the last slide
  bool get isLastPage => _currentPage == totalPages - 1;

  /// Whether the current page is the first slide
  bool get isFirstPage => _currentPage == 0;

  /// List of viewed slide IDs
  List<String> get viewedSlideIds => _viewedSlideIds.toList();

  void _onPageChanged() {
    final page = pageController.page?.round() ?? 0;
    if (page != _currentPage) {
      _currentPage = page;
      _trackSlideView(page);

      // Trigger haptic feedback
      if (config.enableHaptics) {
        _triggerHaptic();
      }

      // Reset auto-advance timer
      if (config.autoAdvance) {
        _resetAutoAdvance();
      }

      // Play slide change sound
      if (config.slideChangeSound != null) {
        _playSound(config.slideChangeSound!);
      } else {
        final currentSlide = slides[_currentPage];
        if (currentSlide.audioAsset != null) {
          _playSound(currentSlide.audioAsset!);
        }
      }

      notifyListeners();
    }
  }

  void _trackSlideView(int index) {
    if (index >= 0 && index < slides.length) {
      final slide = slides[index];
      _viewedSlideIds.add(slide.id);
      analytics?.onSlideViewed?.call(slide.id, index);

      if (config.debugMode) {
        debugPrint('PromoCarousel: Viewed slide ${slide.id} at index $index');
      }
    }
  }

  /// Navigates to the next slide
  void nextPage() {
    if (!isLastPage) {
      if (config.enableHaptics) {
        _triggerHaptic();
      }

      pageController.animateToPage(
        _currentPage + 1,
        duration: config.transitionDuration,
        curve: config.transitionCurve,
      );
    }
  }

  /// Navigates to the previous slide
  void previousPage() {
    if (!isFirstPage) {
      if (config.enableHaptics) {
        _triggerHaptic();
      }

      pageController.animateToPage(
        _currentPage - 1,
        duration: config.transitionDuration,
        curve: config.transitionCurve,
      );
    }
  }

  /// Jumps to a specific slide
  void jumpToPage(int page) {
    if (page >= 0 && page < totalPages) {
      pageController.animateToPage(
        page,
        duration: config.transitionDuration,
        curve: config.transitionCurve,
      );
    }
  }

  /// Sets the "Don't show again" state
  void setDontShowAgain(bool value) {
    _dontShowAgain = value;
    notifyListeners();
  }

  /// Handles user interaction
  void onUserInteraction() {
    if (config.autoAdvance && config.pauseOnInteraction) {
      _pauseAutoAdvance();
    }
  }

  /// Skips all slides
  void skipAll() {
    analytics?.onSkipAll?.call();

    if (config.debugMode) {
      debugPrint('PromoCarousel: Skip all triggered');
    }
  }

  /// Tracks a CTA click
  void trackCTAClick(String slideId, PromoAction action, String? target) {
    analytics?.onCTAClicked?.call(slideId, action, target);

    if (config.debugMode) {
      debugPrint('PromoCarousel: CTA clicked - $slideId, $action, $target');
    }

    if (config.ctaClickSound != null) {
      _playSound(config.ctaClickSound!);
    }
  }

  /// Completes the carousel
  void completeCarousel() {
    analytics?.onCarouselCompleted?.call(viewedSlideIds);

    if (config.debugMode) {
      debugPrint('PromoCarousel: Completed. Viewed slides: $viewedSlideIds');
    }
  }

  /// Dismisses the carousel
  void dismissCarousel() {
    analytics?.onCarouselDismissed?.call(_currentPage, viewedSlideIds);

    if (config.debugMode) {
      debugPrint('PromoCarousel: Dismissed at page $_currentPage');
    }
  }

  // ========== Auto-advance ==========

  void _startAutoAdvance() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = Timer.periodic(config.autoAdvanceDuration, (timer) {
      if (!_isAutoAdvancePaused) {
        if (isLastPage) {
          timer.cancel();
        } else {
          nextPage();
        }
      }
    });
  }

  void _resetAutoAdvance() {
    if (!_isAutoAdvancePaused) {
      _startAutoAdvance();
    }
  }

  void _pauseAutoAdvance() {
    _isAutoAdvancePaused = true;
    _autoAdvanceTimer?.cancel();
  }

  // ignore: unused_element
  void _resumeAutoAdvance() {
    _isAutoAdvancePaused = false;
    _startAutoAdvance();
  }

  // ========== Haptic feedback ==========

  void _triggerHaptic() {
    switch (config.hapticFeedbackType) {
      case HapticType.light:
        HapticFeedback.lightImpact();
        break;
      case HapticType.medium:
        HapticFeedback.mediumImpact();
        break;
      case HapticType.heavy:
        HapticFeedback.heavyImpact();
        break;
      case HapticType.none:
        break;
    }
  }

  // ========== Audio feedback ==========

  void _playSound(String assetPath) async {
    try {
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (e) {
      if (config.debugMode) {
        debugPrint('PromoCarousel: Error playing sound $assetPath: $e');
      }
    }
  }

  // ========== Persistence ==========

  /// Marks a slide as seen in persistent storage
  Future<void> markSlideAsSeen(String slideId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('promo_seen_$slideId', true);

      if (config.debugMode) {
        debugPrint('PromoCarousel: Marked slide $slideId as seen');
      }
    } catch (e) {
      if (config.debugMode) {
        debugPrint('PromoCarousel: Error marking slide as seen: $e');
      }
    }
  }

  /// Marks all current slides as seen
  Future<void> markAllAsSeen() async {
    for (final slide in slides) {
      await markSlideAsSeen(slide.id);
    }
  }

  /// Checks if a slide has been seen before
  static Future<bool> hasSeenSlide(String slideId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('promo_seen_$slideId') ?? false;
    } catch (e) {
      debugPrint('PromoCarousel: Error checking if slide was seen: $e');
      return false;
    }
  }

  /// Filters slides based on their rules
  static Future<List<PromoSlide>> filterSlides(
    List<PromoSlide> slides, {
    String? currentVersion,
    List<String>? currentUserSegments,
    DeviceType? currentDeviceType,
    String? currentCountry,
    String? currentRegion,
    bool debugMode = false,
  }) async {
    final filtered = <PromoSlide>[];

    for (final slide in slides) {
      // Check if slide was already seen (if showOnce is true)
      if (slide.rules.showOnce) {
        final seen = await hasSeenSlide(slide.id);
        if (seen) {
          if (debugMode) {
            debugPrint(
              'PromoCarousel: Filtered out ${slide.id} (already seen)',
            );
          }
          continue;
        }
      }

      // Check other rules
      if (!slide.rules.shouldShow(
        currentVersion: currentVersion,
        currentUserSegments: currentUserSegments,
        currentDeviceType: currentDeviceType,
        currentCountry: currentCountry,
        currentRegion: currentRegion,
      )) {
        if (debugMode) {
          debugPrint('PromoCarousel: Filtered out ${slide.id} (rules not met)');
        }
        continue;
      }

      filtered.add(slide);
    }

    if (debugMode) {
      debugPrint(
        'PromoCarousel: Filtered ${slides.length} slides to ${filtered.length}',
      );
    }

    return filtered;
  }

  /// Exports analytics data as JSON
  Map<String, dynamic> exportAnalytics() {
    return {
      'viewed_slides': viewedSlideIds,
      'current_page': _currentPage,
      'total_pages': totalPages,
      'completed': isLastPage && _viewedSlideIds.length == totalPages,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    pageController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
}
