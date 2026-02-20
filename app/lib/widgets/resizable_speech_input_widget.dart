import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../localization/app_localizations.dart';
import '../services/input_state_manager.dart';
import '../themes/app_themes.dart';
import '../widgets/speech_options_bar.dart';

class ResizableSpeechInputWidget extends StatefulWidget {
  final Future<bool> Function(String) onQuestionReceived;

  const ResizableSpeechInputWidget({
    super.key,
    required this.onQuestionReceived,
  });

  @override
  State<ResizableSpeechInputWidget> createState() =>
      _ResizableSpeechInputWidgetState();
}

class _ResizableSpeechInputWidgetState
    extends State<ResizableSpeechInputWidget> {
  bool _isInitializing = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeSpeechServiceManager();
  }

  Future<void> _initializeSpeechServiceManager() async {
    setState(() {
      _isInitializing = true;
    });

    try {
      // Get the InputStateManager instance
      final inputManager = Provider.of<InputStateManager>(
        context,
        listen: false,
      );

      // Add a timeout to prevent tests from hanging
      final available = await inputManager.initialize().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('Speech service initialization timed out');
          return false;
        },
      );

      if (!mounted) return;

      setState(() {
        _isInitializing = false;
        _isInitialized = available;
      });

      if (!available) {
        if (mounted) {
          // Check if we have a Scaffold before showing SnackBar
          final scaffold = Scaffold.maybeOf(context);
          if (scaffold != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.speechNotAvailable),
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isInitializing = false;
        _isInitialized = false;
      });

      if (mounted) {
        // Check if we have a Scaffold before showing SnackBar
        final scaffold = Scaffold.maybeOf(context);
        if (scaffold != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${AppLocalizations.of(context)!.speechNotAvailable}: $e',
              ),
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }

  void _toggleListening(InputStateManager inputManager) {
    if (!_isInitialized) return;

    if (inputManager.isListening) {
      _stopListening(inputManager);
    } else {
      _startListening(inputManager);
    }
  }

  void _startListening(InputStateManager inputManager) {
    inputManager.startListening(
      localeId: AppLocalizations.of(context)!.locale.languageCode,
      onError: (error) {
        if (mounted) {
          // Check if we have a Scaffold before showing SnackBar
          final scaffold = Scaffold.maybeOf(context);
          if (scaffold != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${AppLocalizations.of(context)!.speechPermissionDenied}: '
                  '$error',
                ),
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      },
    );
  }

  void _stopListening(InputStateManager inputManager) {
    inputManager.stopListening();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final local = AppLocalizations.of(context)!;
    final visuals = Theme.of(context).extension<FaithVisuals>()!;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Consumer<InputStateManager>(
        builder: (context, inputManager, child) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: visuals.glassBlur,
                    sigmaY: visuals.glassBlur,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(
                        alpha: visuals.glassOpacity,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Column(
                      children: [
                        if (_isInitializing)
                          const CircularProgressIndicator()
                        else if (!_isInitialized)
                          Text(
                            local.speechNotAvailable,
                            style: TextStyle(color: theme.colorScheme.error),
                          )
                        else
                          Column(
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Pulsing animation for active listening
                                  if (inputManager.isListening)
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 1.0, end: 1.5),
                                      duration: const Duration(seconds: 1),
                                      builder: (context, value, child) =>
                                          Container(
                                            width: 80 * value,
                                            height: 80 * value,
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme.primary
                                                  .withValues(
                                                    alpha: 0.2 * (2 - value),
                                                  ),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      onEnd:
                                          () {}, // Handled by repeat if using controller, but this is a simple pulse
                                    ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: inputManager.isListening
                                          ? theme.colorScheme.primary
                                                .withValues(alpha: 0.1)
                                          : null,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: Icon(
                                        inputManager.isListening
                                            ? Icons.mic_off
                                            : Icons.mic,
                                        size: 64,
                                      ),
                                      onPressed: () =>
                                          _toggleListening(inputManager),
                                      color: inputManager.isListening
                                          ? theme.colorScheme.primary
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Text(
                                inputManager.isListening
                                    ? local.stopListening
                                    : local.listen,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (inputManager
                                  .speechState
                                  .recognizedText
                                  .isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surface.withValues(
                                      alpha: 0.5,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    inputManager.speechState.recognizedText,
                                    style: theme.textTheme.bodyLarge,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              const SizedBox(height: 24),
                              SpeechOptionsBar(
                                onSendDirectly: widget.onQuestionReceived,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
