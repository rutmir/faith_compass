import 'package:flutter/material.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:provider/provider.dart';
import '../components/advice_loading.dart';
import '../components/glass_card.dart';
import '../components/symbol_background.dart';
import '../constants/border_radius.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../models/question.dart';
import '../models/response.dart';
import '../models/user_input_mode.dart';
import '../models/widget_error.dart';
import '../providers/health_check_provider.dart';
import '../providers/subscription_provider.dart';
import '../repositories/question_repository.dart';
import '../screens/subscription_prompt_screen.dart';
import '../services/advice_history_service.dart';
import '../services/advice_service.dart';
import '../services/connectivity_service.dart';
import '../services/input_state_manager.dart';
import '../services/question_reuse_service.dart';
import '../themes/app_themes.dart';
import '../utils/exceptions.dart';
import '../utils/health_guard.dart';
import '../utils/logger.dart';
import '../widgets/resizable_speech_input_widget.dart';
import '../widgets/resizable_text_input_widget.dart';
import 'advice_history_list_screen.dart';
import 'advice_view_screen.dart';
import 'settings_screen.dart';

class AdviceScreen extends StatefulWidget {
  const AdviceScreen({super.key});

  @override
  State<AdviceScreen> createState() => _AdviceScreenState();
}

class _AdviceScreenState extends State<AdviceScreen>
    with SingleTickerProviderStateMixin {
  final AdviceService _adviceService = AdviceService();
  final QuestionRepository _questionRepository = QuestionRepository();
  final QuestionReuseService _questionReuseService = QuestionReuseService();
  bool _isLoading = false;
  bool _isSpeechAvailable = false;
  bool _iskeyboardHidden = true;
  WidgetError? _errorMessage;
  late AnimationController _loadingController;
  InputStateManager? _inputManager;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Save reference to InputStateManager for safe access in dispose()
    _inputManager = Provider.of<InputStateManager>(context, listen: false);
    // Check speech availability after dependencies are ready
    _checkSpeechAvailability();
  }

  @override
  void dispose() {
    // Stop listening and save state when leaving the screen
    if (_inputManager != null && _inputManager!.isListening) {
      _inputManager!.stopListening();
    }

    _loadingController.dispose();
    super.dispose();
  }

  /// Check if speech-to-text functionality is available on the device
  Future<void> _checkSpeechAvailability() async {
    if (_inputManager == null) return;
    final isAvailable = await _inputManager!.isAvailable();
    if (mounted) {
      setState(() {
        _isSpeechAvailable = isAvailable;
      });
    }
  }

  /// Show a confirmation dialog when a duplicate question is detected
  Future<bool> _showDuplicateConfirmationDialog() async {
    if (!mounted) return false;

    final locale =
        AppLocalizations.of(context) ?? AppLocalizations(const Locale('en'));

    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(locale.duplicateQuestionWarning),
        content: Text(locale.duplicateQuestionMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(locale.deleteConfirmationCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(locale.submitAnyway),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  /// Show a confirmation dialog when switching from speech to text mode with content
  Future<bool> _showSwitchToTextConfirmationDialog() async {
    if (!mounted) return false;

    final locale =
        AppLocalizations.of(context) ?? AppLocalizations(const Locale('en'));

    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(locale.confirmSwitchToTextTitle),
        content: Text(locale.confirmSwitchToTextMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(locale.deleteConfirmationCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(locale.confirmSwitch),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  /// Show a confirmation dialog when switching from text to speech mode with content
  Future<bool> _showSwitchToSpeechConfirmationDialog() async {
    if (!mounted) return false;

    final locale =
        AppLocalizations.of(context) ?? AppLocalizations(const Locale('en'));

    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(locale.confirmSwitchToSpeechTitle),
        content: Text(locale.confirmSwitchToSpeechMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(locale.deleteConfirmationCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(locale.confirmSwitch),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;

    return Consumer3<
      InputStateManager,
      ConnectivityService,
      HealthCheckProvider
    >(
      builder:
          (
            context,
            inputManager,
            connectivityService,
            healthCheckProvider,
            child,
          ) {
            if (_errorMessage?.type == WidgetErrorType.connectivity &&
                connectivityService.isConnected) {
              // Check if the error message is related to connectivity
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _errorMessage = null;
                  });
                }
              });
            }

            return KeyboardDetection(
              controller: KeyboardDetectionController(
                onChanged: (value) {
                  setState(() {
                    _iskeyboardHidden = value == KeyboardState.hidden;
                  });
                },
              ),
              child: GestureDetector(
                onHorizontalDragUpdate: (details) {
                  if (details.delta.dx > 0 && details.globalPosition.dx < 30) {
                    Navigator.of(context).pop();
                  }
                },
                child: Scaffold(
                  appBar: AppBar(
                    title: Text(
                      localizations.appTitle,
                      style: theme.textTheme.headlineMedium,
                    ),
                    leading: IconButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.history),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AdviceHistoryListScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                  ),
                  body: Stack(
                    children: [
                      // Background Symbol (Cross at top right)
                      const Positioned.fill(
                        child: SymbolBackground(
                          symbol: SymbolType.cross,
                          position: SymbolPosition.topRight,
                          size: 250,
                          opacity: 0.05,
                          offset: -40,
                        ),
                      ),
                      // Background Symbol (Ichthys at bottom left)
                      const Positioned.fill(
                        child: SymbolBackground(
                          symbol: SymbolType.ichthys,
                          position: SymbolPosition.bottomLeft,
                          size: 250,
                          opacity: 0.03,
                          offset: -40,
                        ),
                      ),

                      // Input section
                      ..._buildInputSection(inputManager, connectivityService),

                      // Loading State
                      if (_isLoading)
                        AdviceLoading(message: localizations.generatingAdvice)
                      else if (_errorMessage != null)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.all(spacingM),
                            child: GlassCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: spacingM,
                                vertical: spacingS,
                              ),
                              borderRadius: radiusS,
                              child: Text(
                                _errorMessage!.description,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
    );
  }

  List<Widget> _buildInputSection(
    InputStateManager inputManager,
    ConnectivityService connectivityService,
  ) {
    final theme = Theme.of(context);

    // Show offline indicator when not connected
    if (connectivityService.hasInitialized &&
        !connectivityService.isConnected) {
      return [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(
                Icons.wifi_off,
                size: 48,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.offlineMessage,
                style: TextStyle(
                  fontSize: 16,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Try to refresh connectivity status
                  _checkConnectivity(context);
                },
                child: Text(AppLocalizations.of(context)!.retry),
              ),
            ],
          ),
        ),
      ];
    }

    return [
      SingleChildScrollView(
        child: inputManager.currentMode == UserInputMode.text
            ? ResizableTextInputWidget(
                iskeyboardHidden: _iskeyboardHidden,
                onQuestionSubmitted: connectivityService.isConnected
                    ? _handleTextQuestion
                    : (question) {}, // Empty function when offline
              )
            : ResizableSpeechInputWidget(
                onQuestionReceived: connectivityService.isConnected
                    ? _handleSpeechQuestion
                    : (question) async => false, // Empty function when offline
              ),
      ),
      if (_isSpeechAvailable)
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: EdgeInsets.all(_iskeyboardHidden ? 24 : 8),
            child: _iskeyboardHidden
                ? ElevatedButton.icon(
                    onPressed: connectivityService.isConnected
                        ? () async {
                            if (inputManager.currentMode ==
                                UserInputMode.text) {
                              // Check if there is text before switching
                              if (inputManager.textState.content.isNotEmpty) {
                                final shouldSwitch =
                                    await _showSwitchToSpeechConfirmationDialog();
                                if (shouldSwitch) {
                                  inputManager.switchToSpeechMode();
                                }
                              } else {
                                inputManager.switchToSpeechMode();
                              }
                            } else {
                              // Check if there is dictated text before switching
                              if (inputManager
                                  .speechState
                                  .recognizedText
                                  .isNotEmpty) {
                                final shouldSwitch =
                                    await _showSwitchToTextConfirmationDialog();
                                if (shouldSwitch) {
                                  inputManager.switchToTextMode();
                                }
                              } else {
                                inputManager.switchToTextMode();
                              }
                            }
                          }
                        : null, // Disable when offline,
                    icon: Icon(
                      inputManager.currentMode == UserInputMode.text
                          ? Icons.mic
                          : Icons.text_fields,
                    ),
                    label: Text(
                      inputManager.currentMode == UserInputMode.text
                          ? (AppLocalizations.of(context)!.switchToSpeech)
                          : (AppLocalizations.of(context)!.switchToText),
                    ),
                  )
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(24),
                    ),
                    onPressed: connectivityService.isConnected
                        ? () async {
                            if (inputManager.currentMode ==
                                UserInputMode.text) {
                              // Check if there is text before switching
                              if (inputManager.textState.content.isNotEmpty) {
                                final shouldSwitch =
                                    await _showSwitchToSpeechConfirmationDialog();
                                if (shouldSwitch) {
                                  inputManager.switchToSpeechMode();
                                }
                              } else {
                                inputManager.switchToSpeechMode();
                              }
                            } else {
                              // Check if there is dictated text before switching
                              if (inputManager
                                  .speechState
                                  .recognizedText
                                  .isNotEmpty) {
                                final shouldSwitch =
                                    await _showSwitchToTextConfirmationDialog();
                                if (shouldSwitch) {
                                  inputManager.switchToTextMode();
                                }
                              } else {
                                inputManager.switchToTextMode();
                              }
                            }
                          }
                        : null,
                    child: Icon(
                      inputManager.currentMode == UserInputMode.text
                          ? Icons.mic
                          : Icons.text_fields,
                    ),
                  ),
          ),
        ),
    ];
  }

  Future<void> _handleTextQuestion(String questionText) async {
    if (!_iskeyboardHidden) {
      FocusScope.of(context).unfocus();
    }

    final question = Question(
      id: 'q_${DateTime.now().millisecondsSinceEpoch}',
      content: questionText,
      language: Localizations.localeOf(context).languageCode,
      inputMethod: 'text',
      createdAt: DateTime.now(),
    );

    await _processQuestion(question);
  }

  Future<bool> _handleSpeechQuestion(String questionText) async {
    final question = Question(
      id: 'q_${DateTime.now().millisecondsSinceEpoch}',
      content: questionText,
      language: Localizations.localeOf(context).languageCode,
      inputMethod: 'speech',
      createdAt: DateTime.now(),
    );

    return _processQuestion(question);
  }

  Future<bool> _processQuestion(Question question) async {
    final connectivityService = Provider.of<ConnectivityService>(
      context,
      listen: false,
    );
    final healthCheckProvider = Provider.of<HealthCheckProvider>(
      context,
      listen: false,
    );
    final subscriptionProvider = Provider.of<SubscriptionProvider>(
      context,
      listen: false,
    );
    final locale = AppLocalizations.of(context)!;

    // Check connectivity before processing
    if (!connectivityService.isConnected) {
      if (mounted) {
        setState(() {
          _errorMessage = WidgetError(
            description: locale.offlineMessage,
            type: WidgetErrorType.other,
          );
        });
      }
      return false;
    }

    // Check request limits before advice request
    final healthStatus = healthCheckProvider.healthStatus;
    if (healthStatus != null) {
      // Check if advice requests should be blocked
      if (HealthGuard.shouldBlockAdviceRequests(
        healthStatus,
        hasActiveSubscription: subscriptionProvider.isActive,
      )) {
        if (mounted) {
          Navigator.of(context).push(SubscriptionPromptScreen.route());
        }

        return false;
      }

      // Handle offline mode - show warning if using cached status or unhealthy
      if (HealthGuard.shouldShowNetworkWarning(healthStatus) ||
          healthStatus.isUnhealthy) {
        if (mounted) {
          final visuals = Theme.of(context).extension<FaithVisuals>()!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(locale.offlineMessage),
              duration: const Duration(seconds: 3),
              backgroundColor: visuals.warning,
            ),
          );
        }
      }
    }

    // Check for duplicate question
    final isDuplicate = await _questionReuseService.isDuplicateQuestion(
      question.content,
    );
    if (isDuplicate) {
      final shouldProceed = await _showDuplicateConfirmationDialog();
      if (!shouldProceed) {
        // User cancelled, stop processing
        return false;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Generate advice using the service
      final response = await _adviceService.generateAdvice(question);

      if (response != null) {
        // Save the question to the database
        await _questionRepository.saveQuestion(question);

        // Save to recent questions
        await _questionReuseService.saveRecentQuestion(question.content);

        // Save the response to the advice history
        // final adviceHistoryItem = response.toAdviceHistoryItem();
        await AdviceHistoryService().saveAdvice(response);

        // Navigate to the detail screen after successful advice receipt
        if (mounted) {
          await _navigateToAdviceDetail(response);
        }

        healthCheckProvider.increaseAdviceCount();
        return true;
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(locale.errorGeneratingAdvice),
              duration: const Duration(seconds: 5),
              backgroundColor: Theme.of(
                context,
              ).colorScheme.error.withValues(alpha: 0.7),
            ),
          );
        }
      }
    } on RateLimitExceededException {
      if (mounted) {
        final visuals = Theme.of(context).extension<FaithVisuals>()!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(locale.rateLimitExceeded),
            duration: const Duration(seconds: 5),
            backgroundColor: visuals.warning.withValues(alpha: 0.7),
          ),
        );
      }
    } catch (e, s) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${locale.errorGeneratingAdvice}: $e'),
            duration: const Duration(seconds: 5),
            backgroundColor: Theme.of(
              context,
            ).colorScheme.error.withValues(alpha: 0.7),
          ),
        );
      }

      AppLogger.fatal('error on call generate advic', e, s);

      await healthCheckProvider.checkHealth();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }

    return false;
  }

  Future<void> _checkConnectivity(BuildContext context) async {
    final connectivityService = Provider.of<ConnectivityService>(
      context,
      listen: false,
    );
    final locale =
        AppLocalizations.of(context) ?? AppLocalizations(const Locale('en'));

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final isConnected = await connectivityService.checkConnectivity();
      if (!isConnected) {
        setState(() {
          _errorMessage = WidgetError(
            description: locale.offlineMessage,
            type: WidgetErrorType.connectivity,
          );
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = WidgetError(
          description: locale.errorCheckingConnectivity,
          type: WidgetErrorType.connectivity,
        );
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _navigateToAdviceDetail(Response response) async {
    try {
      // Navigate to detail screen
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AdviceViewScreen(item: response),
        ),
      );

      // Handle any return data if needed
      if (result != null &&
          result is Map<String, dynamic> &&
          result['deleted'] == true) {
        // Handle deleted item if needed
        if (mounted) {
          setState(() {});
        }
      }
    } catch (e) {
      // Handle navigation error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context)!.navigationFailed}: $e',
            ),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: AppLocalizations.of(context)!.retry,
              onPressed: () => _navigateToAdviceDetail(response),
            ),
          ),
        );
      }
    }
  }
}
