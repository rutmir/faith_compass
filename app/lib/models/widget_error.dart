import 'dart:ui';

/// Represents the type of error that can occur in a widget.
enum WidgetErrorType {
  /// Error related to network connectivity.
  connectivity,

  /// Error indicating that the rate limit has been exceeded.
  rateLimit,

  /// Error occurring within the advice service.
  adviceService,

  /// Any other unspecified error.
  other,
}

/// A model representing an error to be displayed in a widget.
class WidgetError {
  /// The type of the error.
  final WidgetErrorType type;

  /// A human-readable description of the error.
  final String description;

  /// An optional background color for the error display.
  final Color? backgroundColor;

  /// Creates a new [WidgetError] instance.
  WidgetError({
    required this.type,
    required this.description,
    this.backgroundColor,
  });
}
