import 'package:flutter/material.dart';

import '../constants/animation_durations.dart';
import '../constants/border_radius.dart';
import '../constants/opacity.dart';
import '../constants/spacing.dart';
import '../themes/app_themes.dart';
import '../themes/app_typography.dart';

/// Primary action button with Christian-themed styling.
///
/// This component is the main action button throughout the app, featuring
/// the sanctuaryBrown (light) / warmStone (dark) background color and
/// a press animation that scales to 0.95.
///
/// Example usage:
/// ```dart
/// PrimaryButton(
///   text: 'Submit',
///   icon: Icons.send,
///   onPressed: () {},
/// )
/// ```
class PrimaryButton extends StatefulWidget {
  /// The text to display on the button.
  final String text;

  /// The optional icon to display before the text.
  final IconData? icon;

  /// The callback when the button is pressed.
  final VoidCallback? onPressed;

  /// The height of the button. Defaults to 56px.
  final double? height;

  /// The border radius of the button. Defaults to [radiusM] (16px).
  final double borderRadius;

  /// The horizontal padding. Defaults to [spacingL] (24px).
  final double horizontalPadding;

  /// The vertical padding. Defaults to 14px.
  final double verticalPadding;

  /// The icon size. Defaults to 24px.
  final double iconSize;

  /// Whether the button is in a loading state.
  final bool isLoading;

  /// The semantic label for accessibility.
  final String? semanticLabel;

  /// Creates a primary action button.
  const PrimaryButton({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.height,
    this.borderRadius = radiusM,
    this.horizontalPadding = spacingL,
    this.verticalPadding = 14.0,
    this.iconSize = 24.0,
    this.isLoading = false,
    this.semanticLabel,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: durationFast, vsync: this);
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.92,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = true);
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (_isPressed) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    // Get appropriate colors based on theme
    final backgroundColor = isDark ? visuals.warmStone : visuals.sanctuaryBrown;
    final textColor = theme.colorScheme.onPrimary;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.semanticLabel ?? widget.text,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: isEnabled ? widget.onPressed : null,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(
                opacity: isEnabled ? 1.0 : opacityDisabled,
                child: Container(
                  height: widget.height ?? 56.0,
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    boxShadow: isEnabled
                        ? [
                            BoxShadow(
                              color: backgroundColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    child: InkWell(
                      onTap: isEnabled ? widget.onPressed : null,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      splashColor: textColor.withValues(alpha: 0.1),
                      highlightColor: textColor.withValues(alpha: 0.05),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: widget.horizontalPadding,
                          vertical: widget.verticalPadding,
                        ),
                        child: Center(
                          child: widget.isLoading
                              ? SizedBox(
                                  width: widget.iconSize,
                                  height: widget.iconSize,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      textColor,
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (widget.icon != null) ...[
                                      Icon(
                                        widget.icon,
                                        size: widget.iconSize,
                                        color: textColor,
                                      ),
                                      const SizedBox(width: spacingS),
                                    ],
                                    Text(
                                      widget.text,
                                      style: labelLarge.copyWith(
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
