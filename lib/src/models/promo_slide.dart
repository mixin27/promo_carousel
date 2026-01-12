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

  /// Display a video
  video,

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

  /// Next slide
  next,

  /// Close the carousel
  close,

  /// Custom action
  custom,
}

/// Device types for conditional display
enum DeviceType {
  /// Mobile devices (e.g., smartphones)
  mobile,

  /// Tablet devices (e.g., tablets)
  tablet,

  /// Desktop devices (e.g., laptops, desktops)
  desktop,

  /// Web devices (e.g., browsers)
  web,
}

/// Transition types for slide animations
enum TransitionType {
  /// Slide transition
  slide,

  /// Fade transition
  fade,

  /// Scale transition
  scale,

  /// Rotate transition
  rotate,

  /// Cube transition
  cube,

  /// 3D flip transition
  flip3D,

  /// No transition
  none,
}

/// Display modes for the carousel
enum DisplayMode {
  /// Dialog mode
  dialog,

  /// Bottom sheet mode
  bottomSheet,

  /// Fullscreen mode
  fullscreen,
}

/// Progress bar position
enum ProgressPosition {
  /// Top progress bar
  top,

  /// Bottom progress bar
  bottom,
}

/// Call-to-action configuration for a promo slide
class PromoCTA {
  /// The text displayed on the CTA button
  final String text;

  /// The action to perform when tapped
  final PromoAction action;

  /// Optional target identifier (e.g., route name, feature ID)
  final String? target;

  /// Semantic label for accessibility
  final String? semanticLabel;

  /// Custom callback for custom actions
  final VoidCallback? onCustomAction;

  /// Creates a new [PromoCTA]
  const PromoCTA({
    required this.text,
    required this.action,
    this.target,
    this.semanticLabel,
    this.onCustomAction,
  });

  /// Converts this [PromoCTA] to a JSON map
  Map<String, dynamic> toJson() => {
    'text': text,
    'action': action.name,
    'target': target,
    'semanticLabel': semanticLabel,
  };

  /// Creates a new [PromoCTA] from a JSON map
  factory PromoCTA.fromJson(Map<String, dynamic> json) {
    return PromoCTA(
      text: json['text'] as String,
      action: PromoAction.values.firstWhere(
        (e) => e.name == json['action'],
        orElse: () => PromoAction.close,
      ),
      target: json['target'] as String?,
      semanticLabel: json['semanticLabel'] as String?,
    );
  }
}

/// Rules governing when and how a promo slide should be displayed
class PromoRules {
  /// Whether to show this slide only once per user
  final bool showOnce;

  /// Minimum app version required to show this slide (e.g., "1.2.0")
  final String? minAppVersion;

  /// Maximum app version (exclusive) to show this slide
  final String? maxAppVersion;

  /// Show only after this date
  final DateTime? showAfterDate;

  /// Show only before this date
  final DateTime? showBeforeDate;

  /// User segments that should see this slide (e.g., ['premium', 'beta'])
  final List<String>? userSegments;

  /// Device types that should see this slide
  final List<DeviceType>? deviceTypes;

  /// Countries that should see this slide (ISO code, e.g., ['US', 'GB'])
  final List<String>? countries;

  /// Regions that should see this slide (e.g., ['California', 'London'])
  final List<String>? regions;

  /// Custom condition evaluator
  final bool Function()? customCondition;

  /// Creates a new [PromoRules]
  const PromoRules({
    this.showOnce = false,
    this.minAppVersion,
    this.maxAppVersion,
    this.showAfterDate,
    this.showBeforeDate,
    this.userSegments,
    this.deviceTypes,
    this.countries,
    this.regions,
    this.customCondition,
  });

  /// Checks if the slide should be shown based on all rules
  bool shouldShow({
    String? currentVersion,
    List<String>? currentUserSegments,
    DeviceType? currentDeviceType,
    String? currentCountry,
    String? currentRegion,
  }) {
    // Date range check
    final now = DateTime.now();
    if (showAfterDate != null && now.isBefore(showAfterDate!)) {
      return false;
    }
    if (showBeforeDate != null && now.isAfter(showBeforeDate!)) {
      return false;
    }

    // User segment check
    if (userSegments != null &&
        userSegments!.isNotEmpty &&
        currentUserSegments != null) {
      final hasMatchingSegment = userSegments!.any(
        (segment) => currentUserSegments.contains(segment),
      );
      if (!hasMatchingSegment) return false;
    }

    // Device type check
    if (deviceTypes != null &&
        deviceTypes!.isNotEmpty &&
        currentDeviceType != null) {
      if (!deviceTypes!.contains(currentDeviceType)) return false;
    }

    // Geolocation check
    if (countries != null &&
        countries!.isNotEmpty &&
        currentCountry != null &&
        !countries!.contains(currentCountry)) {
      return false;
    }
    if (regions != null &&
        regions!.isNotEmpty &&
        currentRegion != null &&
        !regions!.contains(currentRegion)) {
      return false;
    }

    // Custom condition
    if (customCondition != null && !customCondition!()) {
      return false;
    }

    return true;
  }

  /// Converts this [PromoRules] to a JSON map
  Map<String, dynamic> toJson() => {
    'showOnce': showOnce,
    'minAppVersion': minAppVersion,
    'maxAppVersion': maxAppVersion,
    'showAfterDate': showAfterDate?.toIso8601String(),
    'showBeforeDate': showBeforeDate?.toIso8601String(),
    'userSegments': userSegments,
    'deviceTypes': deviceTypes?.map((e) => e.name).toList(),
    'countries': countries,
    'regions': regions,
  };

  /// Creates a new [PromoRules] from a JSON map
  factory PromoRules.fromJson(Map<String, dynamic> json) {
    return PromoRules(
      showOnce: json['showOnce'] as bool? ?? false,
      minAppVersion: json['minAppVersion'] as String?,
      maxAppVersion: json['maxAppVersion'] as String?,
      showAfterDate: json['showAfterDate'] != null
          ? DateTime.parse(json['showAfterDate'] as String)
          : null,
      showBeforeDate: json['showBeforeDate'] != null
          ? DateTime.parse(json['showBeforeDate'] as String)
          : null,
      userSegments: (json['userSegments'] as List?)?.cast<String>(),
      deviceTypes: (json['deviceTypes'] as List?)
          ?.map(
            (e) => DeviceType.values.firstWhere(
              (dt) => dt.name == e,
              orElse: () => DeviceType.mobile,
            ),
          )
          .toList(),
      countries: (json['countries'] as List?)?.cast<String>(),
      regions: (json['regions'] as List?)?.cast<String>(),
    );
  }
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

  /// Optional image path (asset or URL) for image-type slides
  final String? imageAsset;

  /// Optional video asset path or URL for video-type slides
  /// Supports both local assets (e.g., 'assets/video.mp4')
  /// and network URLs (e.g., 'https://example.com/video.mp4')
  final String? videoAsset;

  /// Optional audio asset path for slide-specific feedback
  final String? audioAsset;

  /// Optional Hero animation tag
  final String? heroTag;

  /// Whether to show video controls
  final bool showVideoControls;

  /// Optional background color override
  final Color? backgroundColor;

  /// Semantic label for accessibility
  final String? semanticLabel;

  /// Additional metadata for analytics/A-B testing
  final Map<String, dynamic>? metadata;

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
    this.videoAsset,
    this.audioAsset,
    this.heroTag,
    this.showVideoControls = true,
    this.backgroundColor,
    this.semanticLabel,
    this.metadata,
  });

  /// Converts this [PromoSlide] to a JSON map
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'visualType': visualType.name,
    'cta': cta.toJson(),
    'rules': rules.toJson(),
    'imageAsset': imageAsset,
    'videoAsset': videoAsset,
    'audioAsset': audioAsset,
    'heroTag': heroTag,
    'showVideoControls': showVideoControls,
    'backgroundColor': backgroundColor?.toARGB32(),
    'semanticLabel': semanticLabel,
    'metadata': metadata,
  };

  /// Creates a new [PromoSlide] from a JSON map
  factory PromoSlide.fromJson(Map<String, dynamic> json) {
    return PromoSlide(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      visualType: PromoVisualType.values.firstWhere(
        (e) => e.name == json['visualType'],
        orElse: () => PromoVisualType.custom,
      ),
      cta: PromoCTA.fromJson(json['cta'] as Map<String, dynamic>),
      rules: PromoRules.fromJson(json['rules'] as Map<String, dynamic>),
      imageAsset: json['imageAsset'] as String?,
      videoAsset: json['videoAsset'] as String?,
      audioAsset: json['audioAsset'] as String?,
      heroTag: json['heroTag'] as String?,
      showVideoControls: json['showVideoControls'] as bool? ?? true,
      backgroundColor: json['backgroundColor'] != null
          ? Color(json['backgroundColor'] as int)
          : null,
      semanticLabel: json['semanticLabel'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Creates a list of slides from JSON array
  static List<PromoSlide> listFromJson(List<dynamic> jsonList) {
    return jsonList
        .map((json) => PromoSlide.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
