import 'package:flutter/material.dart';

/// Defines the type of visual content for a promo slide
enum PromoVisualType {
  /// Display an image
  image,

  /// Display an animation
  animation,

  /// Display a search bar
  searchBar,

  /// Display a feature highlight
  featureHighlight,

  /// Display custom content
  custom,
}

/// Defines the action to be taken when a CTA is tapped
enum PromoAction {
  /// Open a feature
  openFeature,

  /// Navigate to a route
  navigate,

  /// Open a paywall
  openPaywall,

  /// Close the carousel
  close,
}

/// Call-to-action configuration for a promo slide
class PromoCTA {
  /// The text displayed on the CTA button
  final String text;

  /// The action to perform when tapped
  final PromoAction action;

  /// Optional target identifier (e.g., route name, feature ID)
  final String? target;

  /// Creates a new [PromoCTA]
  const PromoCTA({required this.text, required this.action, this.target});
}

/// Rules governing when and how a promo slide should be displayed
class PromoRules {
  /// Whether to show this slide only once per user
  final bool showOnce;

  /// Minimum app version required to show this slide (e.g., "1.2.0")
  final String? minAppVersion;

  /// Creates a new [PromoRules]
  const PromoRules({this.showOnce = false, this.minAppVersion});
}

/// Represents a single slide in the promotional carousel
class PromoSlide {
  /// Unique identifier for this slide
  final String id;

  /// Main title text
  final String title;

  /// Optional subtitle/description text
  final String? subtitle;

  /// The type of built-in visual to display
  final PromoVisualType visualType;

  /// Call-to-action button configuration
  final PromoCTA cta;

  /// Display rules for this slide
  final PromoRules rules;

  /// Optional custom widget builder for user-specific content
  ///
  /// When provided, this takes precedence over [visualType].
  /// Use this to inject personalized UI from the host app.
  final WidgetBuilder? customContentBuilder;

  /// Optional image asset path for image-type slides
  final String? imageAsset;

  /// Optional background color override
  final Color? backgroundColor;

  /// Creates a new [PromoSlide]
  const PromoSlide({
    required this.id,
    required this.title,
    this.subtitle,
    required this.visualType,
    required this.cta,
    required this.rules,
    this.customContentBuilder,
    this.imageAsset,
    this.backgroundColor,
  });
}
