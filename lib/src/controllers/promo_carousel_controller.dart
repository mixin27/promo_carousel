import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/promo_slide.dart';

/// Controller for managing carousel state and persistence
class PromoCarouselController extends ChangeNotifier {
  /// Page controller for carousel navigation
  final PageController pageController;

  /// List of slides to display
  final List<PromoSlide> slides;

  int _currentPage = 0;
  bool _dontShowAgain = false;

  /// Creates a new [PromoCarouselController]
  PromoCarouselController({required this.slides})
    : pageController = PageController() {
    pageController.addListener(_onPageChanged);
  }

  /// Current page index
  int get currentPage => _currentPage;

  /// Whether "Don't show again" is selected
  bool get dontShowAgain => _dontShowAgain;

  /// Total number of slides
  int get totalPages => slides.length;

  /// Whether the current page is the last slide
  bool get isLastPage => _currentPage == totalPages - 1;

  void _onPageChanged() {
    final page = pageController.page?.round() ?? 0;
    if (page != _currentPage) {
      _currentPage = page;
      notifyListeners();
    }
  }

  /// Navigates to the next slide
  void nextPage() {
    if (!isLastPage) {
      pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Navigates to the previous slide
  void previousPage() {
    if (_currentPage > 0) {
      pageController.animateToPage(
        _currentPage - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Sets the "Don't show again" state
  void setDontShowAgain(bool value) {
    _dontShowAgain = value;
    notifyListeners();
  }

  /// Marks a slide as seen in persistent storage
  Future<void> markSlideAsSeen(String slideId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('promo_seen_$slideId', true);
  }

  /// Checks if a slide has been seen before
  static Future<bool> hasSeenSlide(String slideId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('promo_seen_$slideId') ?? false;
  }

  /// Filters slides based on their rules
  static Future<List<PromoSlide>> filterSlides(List<PromoSlide> slides) async {
    final filtered = <PromoSlide>[];

    for (final slide in slides) {
      if (slide.rules.showOnce) {
        final seen = await hasSeenSlide(slide.id);
        if (seen) continue;
      }
      filtered.add(slide);
    }

    return filtered;
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
