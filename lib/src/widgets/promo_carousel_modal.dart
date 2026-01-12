import 'dart:ui';

import 'package:flutter/material.dart';

import '../controllers/promo_carousel_controller.dart';
import '../l10n/promo_localizations.dart';
import '../models/promo_carousel_config.dart';
import '../models/promo_slide.dart';
import 'promo_slide_content.dart';

/// The main carousel modal widget
class PromoCarouselModal extends StatefulWidget {
  /// The slides to display
  final List<PromoSlide> slides;

  /// The configuration for the carousel
  final PromoCarouselConfig config;

  /// The analytic for the carousel
  final PromoCarouselAnalytics? analytics;

  /// The callback to invoke when a CTA is triggered
  final Function(PromoAction action, String? target)? onAction;

  /// The callback to invoke when the modal is dismissed
  final VoidCallback? onDismiss;

  /// Creates a new [PromoCarouselModal]
  const PromoCarouselModal({
    super.key,
    required this.slides,
    this.analytics,
    this.config = const PromoCarouselConfig(),
    this.onAction,
    this.onDismiss,
  });

  @override
  State<PromoCarouselModal> createState() => _PromoCarouselModalState();
}

class _PromoCarouselModalState extends State<PromoCarouselModal>
    with SingleTickerProviderStateMixin {
  late PromoCarouselController _controller;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _controller = PromoCarouselController(
      slides: widget.slides,
      config: widget.config,
      analytics: widget.analytics,
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: widget.config.transitionDuration,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _handleCTA(PromoCTA cta) async {
    final currentSlide = widget.slides[_controller.currentPage];

    // Track CTA click
    _controller.trackCTAClick(currentSlide.id, cta.action, cta.target);

    // Mark current slide as seen if required
    if (currentSlide.rules.showOnce) {
      await _controller.markSlideAsSeen(currentSlide.id);
    }

    // Handle custom action
    if (cta.action == PromoAction.custom && cta.onCustomAction != null) {
      cta.onCustomAction!();
    }

    if (cta.action == PromoAction.next) {
      if (_controller.isLastPage) {
        _controller.completeCarousel();
        _handleClose();
      } else {
        _controller.nextPage();
      }
      return;
    }

    // Handle action
    if (cta.action == PromoAction.close) {
      if (_controller.isLastPage) {
        _controller.completeCarousel();
      }
      _handleClose();
    } else {
      widget.onAction?.call(cta.action, cta.target);
      if (_controller.isLastPage) {
        _controller.completeCarousel();
      }
      _handleClose();
    }
  }

  Future<void> _handleClose() async {
    if (_controller.dontShowAgain) {
      await _controller.markAllAsSeen();
    }

    _controller.dismissCarousel();
    widget.onDismiss?.call();

    await _fadeController.reverse();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleSkipAll() async {
    _controller.skipAll();
    await _controller.markAllAsSeen();
    _handleClose();
  }

  Widget _buildProgressBar() {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final progress = (_controller.currentPage + 1) / _controller.totalPages;
        return LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey.withValues(alpha: 0.2),
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary,
          ),
        );
      },
    );
  }

  Widget _buildPageIndicator() {
    if (widget.config.indicatorBuilder != null) {
      return ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return widget.config.indicatorBuilder!(
            context,
            _controller.currentPage,
            _controller.totalPages,
          );
        },
      );
    }

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Text(
          '${_controller.currentPage + 1} / ${_controller.totalPages}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    return GestureDetector(
      onTap: widget.config.enableTapToAdvance
          ? () {
              _controller.onUserInteraction();
              if (!_controller.isLastPage) {
                _controller.nextPage();
              }
            }
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress bar at top
          if (widget.config.showProgressBar &&
              widget.config.progressBarPosition == ProgressPosition.top)
            _buildProgressBar(),

          // Header with close and skip buttons
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Skip button
                if (widget.config.showSkipButton)
                  TextButton(
                    onPressed: _handleSkipAll,
                    child: Text(
                      widget.config.skipButtonText ??
                          PromoLocalizations.of(context).skip,
                    ),
                  )
                else
                  const SizedBox(width: 48),

                // Close button
                if (widget.config.showCloseButton)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _handleClose,
                    tooltip: PromoLocalizations.of(context).close,
                  )
                else
                  const SizedBox(width: 48),
              ],
            ),
          ),

          // Content area
          Expanded(
            child: PageView.builder(
              controller: _controller.pageController,
              physics: widget.config.enableSwipeGestures
                  ? const PageScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              onPageChanged: (_) => _controller.onUserInteraction(),
              itemCount: widget.slides.length,
              itemBuilder: (context, index) {
                final slide = widget.slides[index];
                final transitionType = widget.config.transitionType;

                return ListenableBuilder(
                  listenable: _controller.pageController,
                  builder: (context, _) {
                    double scrollOffset = 0.0;
                    if (_controller.pageController.hasClients) {
                      scrollOffset =
                          (_controller.pageController.page ?? 0.0) - index;
                    }

                    final Widget child = Padding(
                      padding: widget.config.cardPadding,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Visual content
                          PromoSlideContent(
                            slide: slide,
                            enableHeroAnimations:
                                widget.config.enableHeroAnimations,
                          ),

                          const SizedBox(height: 24),

                          // Title
                          Text(
                            slide.title,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),

                          // Subtitle
                          if (slide.subtitle != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              slide.subtitle!,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    );

                    // Apply advanced animations
                    if (transitionType == TransitionType.cube) {
                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(scrollOffset * (3.14159 / 2)),
                        alignment: scrollOffset > 0
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: child,
                      );
                    } else if (transitionType == TransitionType.flip3D) {
                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(scrollOffset * 3.14159),
                        alignment: Alignment.center,
                        child: child,
                      );
                    } else if (transitionType == TransitionType.scale) {
                      final scale = 1.0 - (scrollOffset.abs() * 0.3);
                      return Transform.scale(scale: scale, child: child);
                    } else if (transitionType == TransitionType.rotate) {
                      return Transform.rotate(
                        angle: scrollOffset * 0.5,
                        child: child,
                      );
                    } else if (transitionType == TransitionType.fade) {
                      return Opacity(
                        opacity: (1.0 - scrollOffset.abs()).clamp(0.0, 1.0),
                        child: child,
                      );
                    }

                    return child;
                  },
                );
              },
            ),
          ),

          // Bottom section
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Page indicator
                _buildPageIndicator(),

                const SizedBox(height: 16),

                // CTA Button
                ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final slide = widget.slides[_controller.currentPage];
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _handleCTA(slide.cta),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Semantics(
                          button: true,
                          label: slide.cta.semanticLabel ?? slide.cta.text,
                          child: Text(
                            slide.cta.text,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // Don't show again
                if (widget.config.showDontShowAgain) ...[
                  const SizedBox(height: 12),
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) {
                      return CheckboxListTile(
                        value: _controller.dontShowAgain,
                        onChanged: (value) {
                          _controller.setDontShowAgain(value ?? false);
                          _controller.onUserInteraction();
                        },
                        title: Text(
                          PromoLocalizations.of(context).dontShowAgain,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),

          // Progress bar at bottom
          if (widget.config.showProgressBar &&
              widget.config.progressBarPosition == ProgressPosition.bottom)
            _buildProgressBar(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Check for reduced motion
    final disableAnimations =
        widget.config.respectReducedMotion &&
        MediaQuery.of(context).disableAnimations;

    Widget content = Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(widget.config.borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: _buildContent(),
      ),
    );

    // Apply backdrop blur if needed
    if (widget.config.backdropBlur > 0) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(widget.config.borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: widget.config.backdropBlur,
            sigmaY: widget.config.backdropBlur,
          ),
          child: content,
        ),
      );
    }

    // Apply fade animation
    if (!disableAnimations) {
      content = FadeTransition(opacity: _fadeController, child: content);
    }

    // Wrap in display mode
    switch (widget.config.displayMode) {
      case DisplayMode.dialog:
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 40,
          ),
          child: content,
        );

      case DisplayMode.bottomSheet:
        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 0),
            child: content,
          ),
        );

      case DisplayMode.fullscreen:
        return Container(
          color: Theme.of(context).colorScheme.surface,
          child: SafeArea(child: content),
        );
    }
  }
}
