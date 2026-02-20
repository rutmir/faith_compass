import 'package:flutter/material.dart';
import 'package:markdown_widget/markdown_widget.dart';
import '../components/glass_card.dart';
import '../components/symbol_background.dart';
import '../constants/border_radius.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';

class FaqTutorialScreen extends StatelessWidget {
  const FaqTutorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        if (details.delta.dx > 0 && details.globalPosition.dx < 30) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            localizations.faqTutorialTitle,
            style: theme.textTheme.headlineMedium,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          elevation: 0,
          backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.9),
        ),
        body: Stack(
          children: [
            const Positioned.fill(
              child: SymbolBackground(
                symbol: SymbolType.crossCompass, // SymbolType.anchor,
                position: SymbolPosition.bottomRight,
                size: 480,
                opacity: 0.05,
                offset: -100,
                offset2: -10,
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.all(spacingM),
              child: GlassCard(
                padding: const EdgeInsets.all(spacingL),
                borderRadius: radiusXL,
                child: MarkdownWidget(
                  data: localizations.faqContent,
                  shrinkWrap: true,
                  config: MarkdownConfig(
                    configs: [
                      PConfig(textStyle: theme.textTheme.bodyLarge!),
                      H1Config(style: theme.textTheme.headlineLarge!),
                      H2Config(style: theme.textTheme.headlineMedium!),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
