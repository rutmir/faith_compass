import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../models/user_input_mode.dart';
import '../services/input_state_manager.dart';

class SpeechOptionsBar extends StatelessWidget {
  final Future<bool> Function(String) onSendDirectly;

  const SpeechOptionsBar({super.key, required this.onSendDirectly});

  @override
  Widget build(BuildContext context) => Consumer<InputStateManager>(
    builder: (context, inputManager, child) {
      // Only show the options bar when there's speech text and we're not
      // listening
      if (inputManager.currentMode != UserInputMode.speech ||
          inputManager.speechState.recognizedText.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                // Move speech text to text input
                inputManager.clearSpeechText();
              },
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // Move speech text to text input
                inputManager
                  ..stopListening()
                  ..moveSpeechTextToTextInput()
                  ..switchToTextMode();
              },
            ),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: () async {
                // Send speech text directly as question
                inputManager.stopListening();

                final text = inputManager.speechState.recognizedText.trim();

                if (text.isEmpty) {
                  // Show error message to user
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)!.emptyQuestionError,
                      ),
                      duration: const Duration(seconds: 5),
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.error.withValues(alpha: 0.7),
                    ),
                  );
                  return;
                }

                // Send the text as a question via callback
                final ok = await onSendDirectly(text);
                if (ok) inputManager.clearSpeechText();
              },
            ),
          ],
        ),
      );
    },
  );
}
