import 'package:flutter/material.dart';

import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../models/voice.dart';
import '../services/tts_service.dart';
import '../themes/app_colors.dart';
import '../themes/app_themes.dart';
import '../themes/app_typography.dart';

class VoiceListScreen extends StatefulWidget {
  final String language;

  const VoiceListScreen({Key? key, required this.language}) : super(key: key);

  @override
  _VoiceListScreenState createState() => _VoiceListScreenState();
}

class _VoiceListScreenState extends State<VoiceListScreen> {
  final TTSService _ttsService = TTSService();
  late Future<List<Voice>> _voices;
  String? _selectedVoiceIdentifier;

  @override
  void initState() {
    super.initState();
    _voices = _ttsService.getVoices(language: widget.language);
    _loadSelectedVoice();
  }

  Future<void> _loadSelectedVoice() async {
    final identifier = await _ttsService.getSelectedVoice(widget.language);
    if (mounted) {
      setState(() {
        _selectedVoiceIdentifier = identifier;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final visuals = theme.extension<FaithVisuals>()!;
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? warmStone : sanctuaryBrown;

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        if (details.delta.dx > 0 && details.globalPosition.dx < 30) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            localizations.selectVoice,
            style: theme.textTheme.headlineMedium,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          elevation: 0,
          backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.9),
        ),
        body: FutureBuilder<List<Voice>>(
          future: _voices,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(
                  color: theme.colorScheme.primary,
                ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Text(
                  localizations.errorWithDetails(snapshot.error.toString()),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              );
            } else {
              final voices = snapshot.data ?? [];
              return ListView.builder(
                itemCount: voices.length,
                itemBuilder: (context, index) {
                  final voice = voices[index];
                  final isSelected =
                      _selectedVoiceIdentifier == voice.identifier;

                  return Container(
                    height: 72,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primaryColor.withValues(alpha: 0.1)
                          : null,
                      border: Border(
                        left: BorderSide(
                          color: isSelected ? primaryColor : Colors.transparent,
                          width: 4,
                        ),
                      ),
                    ),
                    child: ListTile(
                      title: Text(
                        voice.name,
                        style: bodyMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${voice.languageLocale} - ${voice.gender}',
                        style: bodySmall.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected)
                            Icon(Icons.check, color: visuals.success, size: 24),
                          const SizedBox(width: spacingS),
                          IconButton(
                            icon: const Icon(Icons.play_arrow, size: 32),
                            onPressed: () {
                              _ttsService.speak(
                                AppLocalizations.of(context)!.voicePreviewText,
                                language: voice.languageLocale,
                              );
                            },
                          ),
                        ],
                      ),
                      onTap: () async {
                        await _ttsService.saveSelectedVoice(
                          widget.language,
                          voice.identifier,
                        );
                        setState(() {
                          _selectedVoiceIdentifier = voice.identifier;
                        });
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppLocalizations.of(
                                  context,
                                )!.voicePreferenceSaved,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}
