import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/spacing.dart';
import '../themes/app_themes.dart';
import '../themes/app_typography.dart';

/// Christian-themed loading indicator with dove animation.
///
/// This component displays a full-screen overlay with a dove icon that
/// scales between 0.8 and 1.2 over 2 seconds, creating a reverent,
/// contemplative loading experience.
///
/// Example usage:
/// ```dart
/// ChristianLoading(
///   message: 'Seeking Wisdom...',
/// )
/// ```
class AdviceLoading extends StatefulWidget {
  /// The optional message to display below the dove icon.
  final String? message;

  /// The size of the dove icon. Defaults to 100px.
  final double iconSize;

  /// The animation duration. Defaults to 2 seconds.
  final Duration animationDuration;

  /// The minimum scale value. Defaults to 0.8.
  final double minScale;

  /// The maximum scale value. Defaults to 1.2.
  final double maxScale;

  /// The overlay opacity. Defaults to 0.3 (30%).
  final double overlayOpacity;

  /// Creates a Christian-themed loading indicator.
  const AdviceLoading({
    super.key,
    this.message,
    this.iconSize = 100.0,
    this.animationDuration = const Duration(seconds: 2),
    this.minScale = 0.8,
    this.maxScale = 1.2,
    this.overlayOpacity = 0.3,
  });

  @override
  State<AdviceLoading> createState() => _AdviceLoadingState();
}

class _AdviceLoadingState extends State<AdviceLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: widget.minScale,
      end: widget.maxScale,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;

    // Get appropriate colors based on theme
    final primaryColor = isDark ? visuals.warmStone : visuals.sanctuaryBrown;

    return Semantics(
      label: 'Loading',
      excludeSemantics: true,
      child: Container(
        color: theme.colorScheme.onSurface.withValues(
          alpha: widget.overlayOpacity,
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) => Transform.scale(
                    scale: _scaleAnimation.value,
                    child: SvgPicture.asset(
                      'assets/symbols/dove.svg',
                      width: widget.iconSize,
                      height: widget.iconSize,
                      colorFilter: ColorFilter.mode(
                        primaryColor,
                        BlendMode.srcIn,
                      ),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                if (widget.message != null) ...[
                  const SizedBox(height: spacingL),
                  Text(
                    widget.message!,
                    style: headlineSmall.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
