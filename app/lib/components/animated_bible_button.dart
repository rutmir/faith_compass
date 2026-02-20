import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// An animated Bible SVG button that provides a gentle, inviting interaction.
///
/// This widget features:
/// - A subtle floating animation that makes the Bible feel alive
/// - A gentle pulse effect to draw attention
/// - Visual feedback on press (scale and opacity changes)
/// - A glowing effect on hover (desktop) or long press
class AnimatedBibleButton extends StatefulWidget {
  /// Callback when the button is tapped.
  final VoidCallback onPressed;

  /// The size of the Bible SVG.
  final double size;

  /// The color of the Bible SVG.
  final Color? color;

  /// Whether to show a label below the Bible.
  final String? label;

  /// The text style for the label.
  final TextStyle? labelStyle;

  const AnimatedBibleButton({
    super.key,
    required this.onPressed,
    this.size = 80,
    this.color,
    this.label,
    this.labelStyle,
  });

  @override
  State<AnimatedBibleButton> createState() => _AnimatedBibleButtonState();
}

class _AnimatedBibleButtonState extends State<AnimatedBibleButton>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late AnimationController _pressController;
  late AnimationController _glowController;

  late Animation<double> _floatAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _pressScaleAnimation;
  late Animation<double> _pressOpacityAnimation;
  late Animation<double> _glowAnimation;

  bool _isPressed = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    // Floating animation - gentle up and down movement
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -1, end: 1).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine),
    );

    // Pulse animation - subtle scale breathing
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );

    // Press animation - quick scale down and opacity change
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );

    _pressScaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );

    _pressOpacityAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );

    // Glow animation - subtle shadow pulsing
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.0, end: 0.3).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pulseController.dispose();
    _pressController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _handlePressDown() {
    setState(() => _isPressed = true);
    _pressController.forward();
  }

  void _handlePressUp() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  void _handlePressCancel() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = widget.color ?? theme.colorScheme.primary;

    return GestureDetector(
      onTapDown: (_) => _handlePressDown(),
      onTapUp: (_) {
        _handlePressUp();
        widget.onPressed();
      },
      onTapCancel: _handlePressCancel,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _floatController,
            _pulseController,
            _pressController,
            _glowController,
          ]),
          builder: (context, child) {
            // Combine animations
            final floatOffset = Offset(0, _floatAnimation.value);
            final pulseScale = _pulseAnimation.value;
            final pressScale = _pressScaleAnimation.value;
            final pressOpacity = _pressOpacityAnimation.value;
            final glowOpacity = _glowAnimation.value;

            return Transform.translate(
              offset: floatOffset,
              child: Transform.scale(
                scale: pulseScale * pressScale,
                child: Opacity(
                  opacity: pressOpacity,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        // Subtle glow effect
                        BoxShadow(
                          color: effectiveColor.withValues(
                            alpha: _isPressed
                                ? 0.4
                                : (_isHovered ? 0.35 : glowOpacity),
                          ),
                          blurRadius: _isPressed ? 20 : 15,
                          spreadRadius: _isPressed ? 2 : 0,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Bible SVG with container
                        SvgPicture.asset(
                          'assets/symbols/bible.svg',
                          width: widget.size,
                          height: widget.size,
                        ),
                        // Optional label
                        if (widget.label != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            widget.label!,
                            style:
                                widget.labelStyle ??
                                theme.textTheme.titleMedium?.copyWith(
                                  color: effectiveColor,
                                  fontWeight: FontWeight.w600,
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
          },
        ),
      ),
    );
  }
}
