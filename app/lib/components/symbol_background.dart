import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/opacity.dart';
import '../themes/app_themes.dart';

/// Christian symbol types available for background decoration.
///
/// Each symbol carries spiritual significance:
/// - Cross: Represents sacrifice, redemption, and faith foundation
/// - Dove: Symbolizes the Holy Spirit, peace, and divine guidance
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

/// Position options for the symbol background.
///
/// Positions the symbol in corners with negative offset to create
/// a subtle watermark effect that extends beyond the visible area.
enum SymbolPosition {
  /// Top left corner with negative offset
  topLeft,

  /// Top right corner with negative offset
  topRight,

  /// Bottom left corner with negative offset
  bottomLeft,

  /// Bottom right corner with negative offset
  bottomRight,
}

/// A subtle Christian symbol background component.
///
/// This component displays a Christian symbol as a background watermark,
/// positioned in a corner with negative offset to create a subtle,
/// reverent atmosphere without interfering with content readability.
///
/// Example usage:
/// ```dart
/// SymbolBackground(
///   symbol: SymbolType.cross,
///   position: SymbolPosition.topRight,
///   opacity: 0.05,
/// )
/// ```
class SymbolBackground extends StatelessWidget {
  /// The type of Christian symbol to display.
  final SymbolType symbol;

  /// The position of the symbol in the layout.
  final SymbolPosition position;

  /// The size of the symbol. Defaults to 250px.
  final double size;

  /// The opacity of the symbol. Defaults to [opacitySymbol] (0.05 or 5%).
  final double opacity;

  /// The offset from the corner. Defaults to -40px.
  final double offset;

  /// The offset2 from the corner. Defaults to -40px.
  final double? offset2;

  /// The semantic label for accessibility.
  final String? semanticLabel;

  /// Creates a Christian symbol background.
  const SymbolBackground({
    super.key,
    required this.symbol,
    required this.position,
    this.size = 250.0,
    this.opacity = opacitySymbol,
    this.offset = -40.0,
    this.semanticLabel,
    this.offset2,
  });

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

  /// Returns the semantic label for the given symbol type.
  String _getSymbolLabel(SymbolType type) {
    switch (type) {
      case SymbolType.cross:
        return 'Cross symbol';
      case SymbolType.dove:
        return 'Dove symbol';
      case SymbolType.ichthys:
        return 'Ichthys symbol';
      case SymbolType.anchor:
        return 'Anchor symbol';
      case SymbolType.crossCompass:
        return 'Cross in Compass';
    }
  }

  /// Returns the alignment for the given position.
  Alignment _getAlignment(SymbolPosition pos) {
    switch (pos) {
      case SymbolPosition.topLeft:
        return Alignment.topLeft;
      case SymbolPosition.topRight:
        return Alignment.topRight;
      case SymbolPosition.bottomLeft:
        return Alignment.bottomLeft;
      case SymbolPosition.bottomRight:
        return Alignment.bottomRight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;

    // Get appropriate colors based on theme
    final primaryColor = isDark ? visuals.warmStone : visuals.sanctuaryBrown;

    return Align(
      alignment: _getAlignment(position),
      child: Transform.translate(
        offset: Offset(offset, offset2 ?? offset),
        child: Semantics(
          label: semanticLabel ?? _getSymbolLabel(symbol),
          excludeSemantics: true,
          child: Opacity(
            opacity: opacity,
            child: SizedBox(
              width: size,
              height: size,
              child: SvgPicture.asset(
                _getSymbolPath(symbol),
                colorFilter: ColorFilter.mode(primaryColor, BlendMode.srcIn),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
