import 'package:flutter/material.dart';

import '../controllers/promo_carousel_controller.dart';
import '../models/promo_carousel_config.dart';
import '../models/promo_slide.dart';
import 'promo_slide_content.dart';

/// The main carousel modal widget
class PromoCarouselModal extends StatefulWidget {
  /// The slides to display
  final List<PromoSlide> slides;

  /// The configuration for the carousel
  final PromoCarouselConfig config;

  /// The callback to invoke when a CTA is triggered
  final Function(PromoAction action, String? target)? onAction;

  /// The callback to invoke when the modal is dismissed
  final VoidCallback? onDismiss;

  /// Creates a new [PromoCarouselModal]
  const PromoCarouselModal({
    super.key,
    required this.slides,
    this.config = const PromoCarouselConfig(),
    this.onAction,
    this.onDismiss,
  });

  @override
  State<PromoCarouselModal> createState() => _PromoCarouselModalState();
}

class _PromoCarouselModalState extends State<PromoCarouselModal> {
  late PromoCarouselController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PromoCarouselController(slides: widget.slides);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleCTA(PromoCTA cta) async {
    // Mark current slide as seen if required
    final currentSlide = widget.slides[_controller.currentPage];
    if (currentSlide.rules.showOnce) {
      await _controller.markSlideAsSeen(currentSlide.id);
    }

    // Handle action
    if (cta.action == PromoAction.close) {
      if (mounted) Navigator.of(context).pop();
    } else {
      widget.onAction?.call(cta.action, cta.target);
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _handleClose() async {
    if (_controller.dontShowAgain) {
      // Mark all slides as seen
      for (final slide in widget.slides) {
        await _controller.markSlideAsSeen(slide.id);
      }
    }
    widget.onDismiss?.call();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button
            if (widget.config.showCloseButton)
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _handleClose,
                  padding: const EdgeInsets.all(16),
                ),
              ),

            // Content area
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  return PageView.builder(
                    controller: _controller.pageController,
                    itemCount: widget.slides.length,
                    itemBuilder: (context, index) {
                      final slide = widget.slides[index];
                      return Padding(
                        padding: widget.config.cardPadding,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Visual content
                            PromoSlideContent(slide: slide),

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
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) {
                      return Text(
                        '${_controller.currentPage + 1} / ${_controller.totalPages}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      );
                    },
                  ),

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
                          child: Text(
                            slide.cta.text,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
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
                          onChanged: (value) =>
                              _controller.setDontShowAgain(value ?? false),
                          title: Text(
                            "Don't show again",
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
          ],
        ),
      ),
    );
  }
}
