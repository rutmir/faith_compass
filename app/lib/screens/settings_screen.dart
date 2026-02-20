import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../components/section_header.dart';
import '../components/symbol_background.dart';
import '../constants/border_radius.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../providers/tts_provider.dart';
import 'voice_list_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
            localizations.settings,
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
            // Background Symbol (Anchor at bottom right)
            const Positioned.fill(
              child: SymbolBackground(
                symbol: SymbolType.crossCompass, // SymbolType.anchor,
                position: SymbolPosition.bottomRight,
                size: 400,
                opacity: 0.05,
                offset: 120,
                offset2: -100,
              ),
            ),
            Consumer<SettingsProvider>(
              builder: (context, settingsProvider, child) => ListView(
                padding: const EdgeInsets.all(spacingM),
                children: [
                  SectionHeader(
                    icon: Icons.palette_outlined,
                    title: localizations.theme,
                  ),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(radiusS),
                    ),
                    elevation: 0,
                    child: Column(
                      children: [
                        RadioListTile<ThemeMode>(
                          title: Text(localizations.lightTheme),
                          secondary: Icon(
                            Icons.light_mode_outlined,
                            color:
                                settingsProvider.settings.themeMode ==
                                    ThemeMode.light
                                ? theme.colorScheme.secondary
                                : null,
                          ),
                          activeColor: theme.colorScheme.secondary,
                          value: ThemeMode.light,
                          groupValue: settingsProvider.settings.themeMode,
                          onChanged: (ThemeMode? value) {
                            if (value != null) {
                              settingsProvider.setThemeMode(value);
                            }
                          },
                        ),
                        RadioListTile<ThemeMode>(
                          title: Text(localizations.darkTheme),
                          secondary: Icon(
                            Icons.dark_mode_outlined,
                            color:
                                settingsProvider.settings.themeMode ==
                                    ThemeMode.dark
                                ? theme.colorScheme.secondary
                                : null,
                          ),
                          activeColor: theme.colorScheme.secondary,
                          value: ThemeMode.dark,
                          groupValue: settingsProvider.settings.themeMode,
                          onChanged: (ThemeMode? value) {
                            if (value != null) {
                              settingsProvider.setThemeMode(value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: spacingL),
                  SectionHeader(
                    icon: Icons.language_outlined,
                    title: localizations.language,
                  ),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(radiusS),
                    ),
                    elevation: 0,
                    child: Column(
                      children: [
                        _buildLanguageOption(
                          context,
                          settingsProvider,
                          'en',
                          localizations.languageEnglish,
                        ),
                        _buildLanguageOption(
                          context,
                          settingsProvider,
                          'es',
                          localizations.languageSpanish,
                        ),
                        _buildLanguageOption(
                          context,
                          settingsProvider,
                          'fr',
                          localizations.languageFrench,
                        ),
                        _buildLanguageOption(
                          context,
                          settingsProvider,
                          'ru',
                          localizations.languageRussian,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: spacingL),
                  SectionHeader(
                    icon: Icons.format_size_outlined,
                    title: localizations.settingsFontSize,
                  ),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(radiusS),
                    ),
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(spacingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                localizations.settingsFontSizeDescription,
                                style: theme.textTheme.bodyLarge,
                              ),
                              Text(
                                '${(settingsProvider.settings.fontSizePercentage * 100).toInt()}%',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: spacingM),
                          Slider(
                            value: settingsProvider.settings.fontSizePercentage,
                            min: 0.5,
                            max: 1.2,
                            divisions: 36,
                            label:
                                '${(settingsProvider.settings.fontSizePercentage * 100).toInt()}%',
                            activeColor: theme.colorScheme.secondary,
                            onChanged: (double value) {
                              settingsProvider.updateFontSizePercentage(value);
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '50%',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                              Text(
                                '120%',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: spacingL),
                  Consumer<TTSProvider>(
                    builder: (context, ttsProvider, child) => FutureBuilder(
                      future: ttsProvider.isLanguageAvailable(
                        settingsProvider.settings.language,
                      ),
                      builder: (context, asyncSnapshot) {
                        if (asyncSnapshot.hasData &&
                            asyncSnapshot.data == true) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionHeader(
                                icon: Icons.record_voice_over_outlined,
                                title: localizations.textToSpeech,
                              ),
                              Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(radiusS),
                                ),
                                elevation: 0,
                                child: ListTile(
                                  title: Text(localizations.voiceSelection),
                                  trailing: const Icon(Icons.arrow_forward_ios),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => VoiceListScreen(
                                          language: settingsProvider
                                              .settings
                                              .language,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    SettingsProvider provider,
    String code,
    String label,
  ) {
    return RadioListTile<String>(
      title: Text(label),
      value: code,
      groupValue: provider.settings.language,
      onChanged: (String? value) {
        if (value != null) {
          provider.updateLanguage(value);
        }
      },
    );
  }
}
