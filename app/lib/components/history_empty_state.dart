import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/animation_durations.dart';
import '../constants/border_radius.dart';
import '../constants/spacing.dart';
import '../themes/app_themes.dart';
import '../themes/app_typography.dart';
import 'glass_card.dart';

/// Empty state component with Christian symbol illustration.
///
/// This component displays a centered empty state with a dove symbol
/// in a glass card, title, and message. It includes a fade-in
/// animation for a smooth appearance.
///
/// Example usage:
/// ```dart
/// ChristianEmptyState(
///   title: 'No History Yet',
///   message: 'Your biblical advice history will appear here...',
/// )
/// ```
class HistoryEmptyState extends StatefulWidget {
  /// The title to display.
  final String title;

  /// The message to display below the title.
  final String message;

  /// The size of the symbol card. Defaults to 120px.
  final double symbolSize;

  /// The symbol type to display. Defaults to dove.
  final SymbolType symbolType;

  /// The animation duration. Defaults to 500ms.
  final Duration animationDuration;

  /// The semantic label for accessibility.
  final String? semanticLabel;

  /// Creates a Christian-themed empty state.
  const HistoryEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.symbolSize = 120.0,
    this.symbolType = SymbolType.dove,
    this.animationDuration = durationVerySlow,
    this.semanticLabel,
  });

  @override
  State<HistoryEmptyState> createState() => _HistoryEmptyState();
}

class _HistoryEmptyState extends State<HistoryEmptyState>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Returns the SVG asset path for the given symbol type.
  String _getSymbolPath(SymbolType type) {
    switch (type) {
      case SymbolType.cross:
        return 'assets/symbols/cross.svg';
      case SymbolType.dove:
        return 'assets/symbols/dove.svg';
      case SymbolType.ichthys:
        return 'assets/symbols/ichthys.svg';
      case SymbolType.anchor:
        return 'assets/symbols/anchor.svg';
      case SymbolType.crossCompass:
        return 'assets/symbols/cross_comp.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;

    // Get appropriate colors based on theme
    final primaryColor = isDark ? visuals.warmStone : visuals.sanctuaryBrown;

    return Semantics(
      label: widget.semanticLabel ?? 'Empty state',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _opacityAnimation,
        builder: (context, child) => Opacity(
          opacity: _opacityAnimation.value,
          child: Padding(
            padding: const EdgeInsets.all(spacingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Symbol in glass card
                GlassCard(
                  padding: EdgeInsets.zero,
                  borderRadius: radiusXL,
                  child: SizedBox(
                    width: widget.symbolSize,
                    height: widget.symbolSize,
                    child: Center(
                      child: SvgPicture.asset(
                        _getSymbolPath(widget.symbolType),
                        width: widget.symbolSize * 0.6,
                        height: widget.symbolSize * 0.6,
                        colorFilter: ColorFilter.mode(
                          primaryColor,
                          BlendMode.srcIn,
                        ),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: spacingL),
                // Title
                Text(
                  widget.title,
                  style: headlineMedium.copyWith(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: spacingS),
                // Message
                Text(
                  widget.message,
                  style: bodyLarge.copyWith(
                    color: primaryColor.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Christian symbol types available for empty state.
///
/// Each symbol carries spiritual significance:
/// - Cross: Represents sacrifice, redemption, and faith foundation
/// - Dove: Symbolizes Holy Spirit, peace, and divine guidance
/// - Ichthys: Early Christian symbol representing faith and community
/// - Anchor: Represents hope and steadfastness in faith
enum SymbolType {
  /// Cross symbol - sacrifice, redemption, and faith foundation
  cross,

  /// Dove symbol - Holy Spirit, peace, and divine guidance
  dove,

  /// Ichthys (fish) symbol - early Christian faith and community
  ichthys,

  /// Anchor symbol - hope and steadfastness in faith
  anchor,

  /// Cross in Compass
  crossCompass,
}
