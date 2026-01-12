## 1.2.1

- Add `PromoAction.next` to move to next slide

## 1.2.0

- **Hero Animations** - Smooth transitions between the carousel and host app
- **Audio Feedback** - Global and per-slide sound effects
- **3D Transitions** - Cube and Flip 3D page transitions
- **Geolocation Rules** - Filter slides by country and region
- **Internationalization** - Built-in support for 14 languages (EN, MY, ES, FR, DE, JA, ZH, KO, HI, AR, PT, RU, TH, VI)
- **Enhanced Images** - Transparently handle local assets OR network images with caching
- doc: Update `README.md`

## 1.1.0

### 🎉 Major Feature Release

#### Added - Analytics & Tracking
- ✨ **Analytics Callbacks** - Comprehensive tracking system
  - `onSlideViewed` - Track when slides become visible
  - `onSlideSkipped` - Monitor slide skips
  - `onCTAClicked` - Track CTA interactions with action and target
  - `onCarouselCompleted` - Know when users complete the carousel
  - `onCarouselDismissed` - Track early dismissals
  - `onSkipAll` - Monitor skip-all button usage
- 📊 **Export Analytics** - Export analytics data as JSON via `PromoCarousel.exportAnalytics()`
- 🔍 **Viewed Slides Tracking** - Automatic tracking of which slides were viewed

#### Added - Auto-Advance
- ⏱️ **Auto-Advance Timer** - Automatically progress through slides
- ⏸️ **Pause on Interaction** - Smart pause when user interacts
- 🔄 **Auto-Reset** - Timer resets on manual page changes
- 🎬 **Configurable Duration** - Set custom advance timing per carousel

#### Added - Enhanced Display
- 🎭 **Multiple Display Modes** - Dialog, bottom sheet, and fullscreen
- 💨 **Backdrop Blur** - Add frosted glass effect to modal overlay
- 📏 **Progress Bar** - Linear progress indicator with top/bottom positioning
- 🎨 **Custom Indicators** - `indicatorBuilder` for custom page indicators
- 🎬 **Transition Types** - Slide, fade, scale, rotate, or no animation

#### Added - User Experience
- ⚡ **Skip All Button** - Let users bypass entire carousel
- 📱 **Tap to Advance** - Optional tap-anywhere to advance
- 🎯 **Swipe Threshold** - Configurable swipe sensitivity
- ♿ **Haptic Feedback** - Tactile response with configurable intensity
- 🌊 **Reduced Motion Support** - Respect system accessibility settings

#### Added - Advanced Rules
- 📅 **Date Range Rules** - `showAfterDate` and `showBeforeDate`
- 📱 **Device Type Filtering** - Show slides only on specific device types
- 👥 **User Segment Targeting** - Target specific user groups
- 🔢 **Version Range** - Both `minAppVersion` and `maxAppVersion`
- 🎯 **Custom Conditions** - `customCondition` callback for complex logic

#### Added - Developer Experience
- 🌍 **JSON Parsing** - Built-in JSON serialization for slides, CTAs, and rules
- 📦 **Remote Config Ready** - `PromoCarousel.fromJson()` for easy integration
- 🧪 **Preview Mode** - `showPreview()` to test all slides without rules
- 🐛 **Debug Mode** - Global `PromoCarousel.debugMode` flag
- 📝 **Semantic Labels** - Accessibility labels for slides and CTAs
- 🏷️ **Metadata Support** - Attach custom metadata to slides for A/B testing

#### Added - Display Variants
- 🆕 **showBottomSheet()** - Dedicated bottom sheet presentation
- 🆕 **showFullscreen()** - Dedicated fullscreen presentation
- 🏭 **Pre-built Configs** - Factory constructors for common scenarios:
  - `PromoCarouselConfig.onboarding()`
  - `PromoCarouselConfig.announcement()`
  - `PromoCarouselConfig.marketing()`

#### Added - State Management
- 📊 **shouldShowAny()** - Check if any slides should be shown
- 🔄 **resetSlides()** - Reset multiple slides at once
- 📋 **getSeenSlides()** - Get list of all seen slide IDs
- 💾 **exportAnalytics()** - Export complete analytics data

#### Enhanced
- 🎯 **PromoAction.custom** - New custom action type with callback
- 📱 **Device Type Detection** - Automatic device type detection support
- 🎨 **Visual Type Expansion** - Added `PromoVisualType.video`
- 🔧 **Controller Enhancements** - Improved controller with auto-advance logic
- 📦 **Config Enhancements** - 20+ new configuration options
- 🎭 **Modal Enhancements** - Backdrop blur, display modes, progress bar

#### Improved
- ♿ **Accessibility** - Better screen reader support with semantic labels
- 🎨 **Theming** - Enhanced Material 3 theme adaptation
- 📱 **Responsive Design** - Better handling of different screen sizes
- 🔄 **State Persistence** - More robust SharedPreferences error handling
- 📝 **Documentation** - Expanded docs with 20+ new examples

## 1.0.0

### 🎉 Initial Release

#### Added
- ✨ Modal promotional carousel with swipeable PageView
- 🎯 Five built-in visual types (image, animation, searchBar, featureHighlight, custom)
- 🔧 Custom widget injection via `customContentBuilder`
- 💾 Persistent state management with SharedPreferences
- 📊 Page indicator showing current position (e.g., "3 / 12")
- 🎬 Four built-in actions (navigate, openFeature, openPaywall, close)
- ⚙️ Configurable appearance via `PromoCarouselConfig`
- 🌗 Automatic light/dark theme adaptation
- 🔒 Privacy-focused: no user data in package
- 📱 Responsive dialog layout with Material 3 support
- ✅ "Don't show again" option (optional)
- 🎨 Customizable border radius, elevation, and colors
- 📏 Page rules (showOnce, minAppVersion)
- 🔄 Smooth page transition animations
- 🎯 Clean public API via `PromoCarousel.show()`
- 🧹 Utility methods: `resetSlide()`, `resetAll()`
- 📖 Comprehensive documentation and examples
- ♿ Semantic structure for accessibility
