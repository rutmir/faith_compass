import 'package:flutter/material.dart';

/// A widget that applies a subtle "breathing" effect (opacity and scale oscillation).
///
/// This is used to make background symbols feel alive and contemplative,
/// enhancing the spiritual atmosphere of the application.
class BreathingWidget extends StatefulWidget {
  /// The widget to apply the breathing effect to.
  final Widget child;

  /// The duration of one full breathing cycle (inhale and exhale).
  final Duration duration;

  /// The minimum opacity during the cycle.
  final double minOpacity;

  /// The maximum opacity during the cycle.
  final double maxOpacity;

  /// The minimum scale during the cycle.
  final double minScale;

  /// The maximum scale during the cycle.
  final double maxScale;

  const BreathingWidget({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 5),
    this.minOpacity = 0.02,
    this.maxOpacity = 0.05,
    this.minScale = 1.0,
    this.maxScale = 1.05,
  });

  @override
  State<BreathingWidget> createState() => _BreathingWidgetState();
}

class _BreathingWidgetState extends State<BreathingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);

    _opacityAnimation =
        Tween<double>(begin: widget.minOpacity, end: widget.maxOpacity).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
        );

    _scaleAnimation =
        Tween<double>(begin: widget.minScale, end: widget.maxScale).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.scale(scale: _scaleAnimation.value, child: child),
        );
      },
      child: widget.child,
    );
  }
}
