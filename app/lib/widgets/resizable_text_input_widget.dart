import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../services/input_state_manager.dart';
import '../services/question_reuse_service.dart';
import '../models/recent_question.dart';
import '../themes/app_themes.dart';

class ResizableTextInputWidget extends StatefulWidget {
  final Function(String) onQuestionSubmitted;
  final bool iskeyboardHidden;

  const ResizableTextInputWidget({
    super.key,
    required this.onQuestionSubmitted,
    required this.iskeyboardHidden,
  });

  @override
  State<ResizableTextInputWidget> createState() =>
      _ResizableTextInputWidgetState();
}

class _ResizableTextInputWidgetState extends State<ResizableTextInputWidget> {
  final TextEditingController _controller = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitQuestion() async {
    if (_controller.text.trim().isEmpty) {
      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.emptyQuestionError),
            duration: const Duration(seconds: 5),
            backgroundColor: Theme.of(
              context,
            ).colorScheme.error.withValues(alpha: 0.7),
          ),
        );
      }
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      widget.onQuestionSubmitted(_controller.text.trim());
      _controller.clear();
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  /// Show a menu with recent questions
  Future<void> _showRecentQuestionsMenu(
    List<RecentQuestion> recentQuestions,
  ) async {
    if (recentQuestions.isEmpty || !mounted) return;

    final selectedQuestion = await showModalBottomSheet<RecentQuestion>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final visuals = Theme.of(context).extension<FaithVisuals>()!;
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: visuals.glassBlur,
              sigmaY: visuals.glassBlur,
            ),
            child: Container(
              color: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: visuals.glassOpacity * 7),
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    title: Text(
                      AppLocalizations.of(context)!.recentQuestionsTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...recentQuestions.map(
                    (question) => ListTile(
                      title: Text(question.content),
                      onTap: () => Navigator.of(context).pop(question),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (selectedQuestion != null && mounted) {
      _controller.text = selectedQuestion.content;
      // Update the input manager state
      Provider.of<InputStateManager>(
        context,
        listen: false,
      ).updateTextInputContent(selectedQuestion.content);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale =
        AppLocalizations.of(context) ?? AppLocalizations(const Locale('en'));
    final visuals = Theme.of(context).extension<FaithVisuals>()!;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Consumer<InputStateManager>(
        builder: (context, inputManager, child) {
          // Update controller text when state changes from external sources
          if (_controller.text != inputManager.textState.content) {
            _controller.text = inputManager.textState.content;
          }

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      Text(
                        locale.enterQuestion,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),

                      if (!widget.iskeyboardHidden)
                        IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: _isSubmitting ? null : _submitQuestion,
                        ),
                      const Spacer(),
                      if (QuestionReuseService().recentQuestions.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.preview),
                          onPressed: () => _showRecentQuestionsMenu(
                            QuestionReuseService().recentQuestions,
                          ),
                          tooltip: locale.recentQuestionsTooltip,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: visuals.glassBlur,
                      sigmaY: visuals.glassBlur,
                    ),
                    child: Container(
                      height: MediaQuery.of(context).size.height - 350,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface.withValues(
                          alpha: visuals.glassOpacity,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.1),
                        ),
                      ),
                      child: TextField(
                        controller: _controller,
                        maxLines: null,
                        expands: true,
                        style: Theme.of(context).textTheme.bodyLarge,
                        decoration: InputDecoration(
                          hintText: locale.enterQuestion,
                          contentPadding: const EdgeInsets.all(20),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (_controller.text.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _controller.clear();
                                      Provider.of<InputStateManager>(
                                        context,
                                        listen: false,
                                      ).clearTextInputContent();
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                        onChanged: (text) {
                          inputManager.updateTextInputContent(text);
                          setState(() {});
                        },
                        onSubmitted: (_) => _submitQuestion(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitQuestion,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                      child: Text(
                        locale.submit,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
