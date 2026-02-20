import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../providers/tts_provider.dart';
import '../utils/logger.dart';

class TTSControlsWidget extends StatelessWidget {
  final String text;
  final String? language;

  const TTSControlsWidget({super.key, required this.text, this.language});

  @override
  Widget build(BuildContext context) {
    //final ttsProvider = Provider.of<TTSProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Consumer<TTSProvider>(
      builder: (context, ttsProvider, child) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play/Pause button
          IconButton(
            icon: Icon(
              ttsProvider.isPlaying && ttsProvider.currentText == text
                  ? Icons.pause
                  : Icons.play_arrow,
            ),
            onPressed: () {
              AppLogger.info('TTS play/pause button pressed');
              ttsProvider.togglePlayPause(text, language: language);
            },
            tooltip: ttsProvider.isPlaying && ttsProvider.currentText == text
                ? localizations.pause
                : localizations.play,
          ),

          // Stop button
          IconButton(
            icon: const Icon(Icons.stop),
            onPressed: () {
              AppLogger.info('TTS stop button pressed');
              ttsProvider.stop();
            },
            tooltip: localizations.stop,
          ),

          // Speech rate slider (only when not playing)
          if (!ttsProvider.isPlaying)
            IconButton(
              icon: const Icon(Icons.speed),
              onPressed: () {
                _showSpeechRateDialog(context, ttsProvider);
              },
              tooltip: localizations.speechRate,
            ),
        ],
      ),
    );
  }

  /// Show dialog to adjust speech rate
  void _showSpeechRateDialog(BuildContext context, TTSProvider ttsProvider) {
    final localizations = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(localizations.speechRate),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(localizations.speechRateDescription),
              const SizedBox(height: 16),
              Slider(
                value: ttsProvider.settings.speechRate.clamp(0.5, 2.0),
                min: 0.5,
                max: 2.0,
                divisions: 15,
                label: '${ttsProvider.settings.speechRate.toStringAsFixed(1)}x',
                onChanged: (double value) {
                  final newSettings = ttsProvider.settings.copyWith(
                    speechRate: value,
                    updatedAt: DateTime.now(),
                  );
                  ttsProvider.updateSettings(newSettings);
                  setState(() {}); // Rebuild the dialog
                },
              ),
              Text(
                '${localizations.speechRate}: ${ttsProvider.settings.speechRate.toStringAsFixed(1)}x',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(localizations.close),
            ),
          ],
        ),
      ),
    );
  }
}
