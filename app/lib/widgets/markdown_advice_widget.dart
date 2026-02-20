import 'package:flutter/material.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:provider/provider.dart';
import '../models/response.dart';
import '../providers/tts_provider.dart';
import 'tts_controls_widget.dart';

class MarkdownAdviceWidget extends StatelessWidget {
  final Response response;

  const MarkdownAdviceWidget({super.key, required this.response});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Consumer<TTSProvider>(
          builder: (context, ttsProvider, child) => FutureBuilder(
            future: ttsProvider.isLanguageAvailable(response.language),
            builder: (context, asyncSnapshot) {
              if (asyncSnapshot.hasData && asyncSnapshot.data == true) {
                // TTS Controls
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: TTSControlsWidget(
                    text: response.content,
                    language: response.language,
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
        // Markdown content
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: MarkdownWidget(
            data: response.content,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            config: MarkdownConfig(
              configs: [
                // Customize link appearance to match app theme
                LinkConfig(
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Customize heading styles
                H1Config(
                  style: theme.textTheme.headlineMedium!.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                H2Config(
                  style: theme.textTheme.headlineSmall!.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                H3Config(
                  style: theme.textTheme.titleLarge!.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Customize code block styling
                PreConfig(
                  textStyle: TextStyle(
                    backgroundColor: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    color: theme.textTheme.bodyMedium!.color,
                    fontFamily: 'monospace',
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                // P config for body text
                PConfig(
                  textStyle: theme.textTheme.bodyLarge!.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
