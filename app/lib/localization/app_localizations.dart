import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'es.dart';
import 'fr.dart';
import 'ru.dart';

/// Localization helper class for the Faith Compass application.
class AppLocalizations {
  /// The locale for this localization instance.
  final Locale locale;

  /// Creates an instance of [AppLocalizations] for the specified locale.
  AppLocalizations(this.locale);

  /// Retrieves the [AppLocalizations] instance from the given context.
  static AppLocalizations? of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations);

  /// The localization delegate for this app.
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// List of localization delegates used by the app.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'), // English
    Locale('es'), // Spanish
    Locale('fr'), // French
    Locale('ru'), // Russian
  ];

  /// Checks if the given language code is supported.
  static bool isSupported(String languageCode) =>
      ['en', 'es', 'fr', 'ru'].contains(languageCode);

  /// Gets the localized string for the specified key.
  ///
  /// If the key is not found, returns the key itself.
  String get(String key) {
    final localizationMap = _getLocalizationMap();
    return localizationMap[key] ?? key;
  }

  /// Returns the localization map for the current locale.
  Map<String, String> _getLocalizationMap() {
    switch (locale.languageCode) {
      case 'es':
        return esLocalization;
      case 'fr':
        return frLocalization;
      case 'ru':
        return ruLocalization;
      default:
        // English is the default
        return {
          'appTitle': 'Faith Compass',
          'enterQuestion': 'Enter your question',
          'listen': 'Listen',
          'stopListening': 'Stop listening',
          'speechNotAvailable': 'Speech recognition is not available',
          'speechPermissionDenied': 'Microphone permission denied',
          'errorGeneratingAdvice': 'Error generating biblical advice',
          'generatingAdvice': 'Seeking Wisdom...',
          'navigationFailed': 'Failed to navigate to advice detail screen',
          'retry': 'Retry',
          'language': 'Language',
          'submit': 'Submit',
          'play': 'Play',
          'pause': 'Pause',
          'stop': 'Stop',
          'speechRate': 'Speech Rate',
          'speechRateDescription': 'Adjust the speed of speech playback',
          'close': 'Close',
          'historyEmptyTitle': 'No History Yet',
          'historyEmptyMessage':
              'Your biblical advice history will appear here once you ask '
              'your first question.',
          'historyListTitle': 'Advice History',
          'deleteConfirmationTitle': 'Delete Advice',
          'deleteConfirmationMessage':
              'Are you sure you want to delete this advice?',
          'deleteConfirmationCancel': 'Cancel',
          'deleteConfirmationDelete': 'Delete',
          'deleteSuccessMessage': 'Advice deleted',
          'undoButtonText': 'Undo',
          'switchToSpeech': 'Speech input',
          'switchToText': 'Text input',
          'offlineMessage':
              'There is no internet connection. Please check your network '
              'settings and try again.',
          'errorCheckingConnectivity':
              'Error checking the Internet connection. Please try again.',
          'duplicateQuestionWarning': 'Duplicate Question Detected',
          'duplicateQuestionMessage':
              'This question is identical to one you recently asked. Would you '
              'like to submit it anyway?',
          'submitAnyway': 'Submit Anyway',
          'recentQuestionsTitle': 'Recent Questions',
          'recentQuestionsTooltip': 'Select a recent question',
          'confirmSwitchToTextTitle': 'Switch to Text Input?',
          'confirmSwitchToTextMessage':
              'You have dictated text. Switching to text input will clear your '
              'current dictation. Do you want to proceed?',
          'confirmSwitchToSpeechTitle': 'Switch to Speech Mode?',
          'confirmSwitchToSpeechMessage':
              'Your written text will be lost. Do you want to continue?',
          'confirmSwitch': 'Switch',
          'cancel': 'Cancel',
          // Language names
          'languageEnglish': 'English',
          'languageSpanish': 'Spanish',
          'languageFrench': 'French',
          'languageRussian': 'Russian',
          'emptyQuestionError': 'Please enter a question before submitting',
          'rateLimitExceeded':
              'You can only request advice once every 5 minutes. Please wait '
              'before submitting another request.',
          // Settings
          'settings': 'Settings',
          'theme': 'Theme',
          'lightTheme': 'Light',
          'darkTheme': 'Dark',
          'systemTheme': 'System Default',
          'voicePreviewText': 'This is a preview of the voice.',
          'voicePreferenceSaved': 'Voice preference saved',
          'errorWithDetails': 'Error: {error}',
          'selectVoice': 'Select Voice',
          'textToSpeech': 'Text-to-Speech',
          'voiceSelection': 'Voice Selection',
          // Subscription
          'subscriptionPromptTitle': 'Subscription Required',
          'subscriptionPromptMessage':
              'A subscription is required to create new questions.',
          'subscriptionPromptBenefits': 'Subscription Benefits:',
          'subscriptionPromptBenefit1': 'Unlimited question creation',
          'subscriptionPromptBenefit2': 'Access to all features',
          'subscriptionPromptPurchaseButton': 'Purchase Subscription',
          'subscriptionPromptRestoreButton': 'Restore Purchases',
          'subscriptionPromptViewHistoryButton': 'View Advice History',
          'subscriptionNetworkWarning':
              'Unable to verify subscription. Using last known status.',
          'subscriptionRetryButton': 'Retry',
          'subscriptionPurchaseFailed': 'Purchase failed. Please try again.',
          'subscriptionRestoreFailed': 'Failed to restore purchases.',
          // Health Check
          'healthCheckServerUnavailable':
              'Server is currently unavailable. Some features may not work.',
          'healthCheckRetryButton': 'Retry',
          // Version Update
          'versionUpdateAvailable': 'New Version Available',
          'versionUpdateDetails': 'Current: {current} → New: {new}',
          'versionUpdateButton': 'Update',
          // Dismiss
          'dismiss': 'Dismiss',
          // Font Size
          'settingsFontSize': 'Font Size',
          'settingsFontSizeDescription': 'Text size',
          'faqTutorialTitle': 'FAQ & Tutorial',
          'faqTutorialButton': 'How to Use',
          'faqContent': '''
# How to Use Faith Compass

Welcome to Faith Compass, your companion for biblical wisdom and guidance.

## Asking a Question
You can ask questions in two ways:
1. **Text Input**: Type your question in the text field and press the submit button.
2. **Speech Input**: Tap the microphone icon to switch to speech mode, then speak your question.

## Text-to-Speech and Speech-to-Text
These features are available only if your device supports them. Availability depends on your device's capabilities.

## Viewing History
All your previous questions and the advice you received are saved in the **History** section. Access it by tapping the history icon in the top right corner of the main screen.

## Customizing the App
Visit the **Settings** (gear icon) to:
- Change the app theme (Light/Dark).
- Select your preferred language.
- Choose a different voice for text-to-speech.

## Subscription
To ask unlimited questions and support the app, you can subscribe through the Google Play Store.

## How Advice is Generated
Your privacy is important to us. Here's how advice generation works:

- **Anonymous Process**: The entire advice generation process is completely anonymous.
- **No Server Storage**: We do not save any information about you or your questions on our servers.
- **Local History Only**: Only successful advice is saved on your device for later review.
- **You're in Control**: You can delete your advice history at any time.
- **AI-Powered**: Advice is generated by artificial intelligence, not by humans.
- **Christian Perspective**: The AI is configured to provide guidance from a Christian ethics perspective, supporting its responses with biblical quotations and writings from the Church Fathers.
''',
        };
    }
  }

  // Translations for different languages
  /// Gets the localized app title.
  String get appTitle => get('appTitle');

  /// Gets the localized enter question text.
  String get enterQuestion => get('enterQuestion');

  /// Gets the localized listen text.
  String get listen => get('listen');

  /// Gets the localized stop listening text.
  String get stopListening => get('stopListening');

  /// Gets the localized speech not available text.
  String get speechNotAvailable => get('speechNotAvailable');

  /// Gets the localized speech permission denied text.
  String get speechPermissionDenied => get('speechPermissionDenied');

  /// Gets the localized error generating advice text.
  String get errorGeneratingAdvice => get('errorGeneratingAdvice');

  /// Gets the localized generating advice text.
  String get generatingAdvice => get('generatingAdvice');

  /// Gets the localized language text.
  String get language => get('language');

  /// Gets the localized submit text.
  String get submit => get('submit');

  /// Gets the localized play text.
  String get play => get('play');

  /// Gets the localized pause text.
  String get pause => get('pause');

  /// Gets the localized stop text.
  String get stop => get('stop');

  /// Gets the localized speech rate text.
  String get speechRate => get('speechRate');

  /// Gets the localized speech rate description text.
  String get speechRateDescription => get('speechRateDescription');

  /// Gets the localized close text.
  String get close => get('close');

  /// Gets the localized history list title text.
  String get historyListTitle => get('historyListTitle');

  /// Gets the localized history empty title text.
  String get historyEmptyTitle => get('historyEmptyTitle');

  /// Gets the localized history empty message text.
  String get historyEmptyMessage => get('historyEmptyMessage');

  /// Gets the localized delete confirmation title text.
  String get deleteConfirmationTitle => get('deleteConfirmationTitle');

  /// Gets the localized delete confirmation message text.
  String get deleteConfirmationMessage => get('deleteConfirmationMessage');

  /// Gets the localized delete confirmation cancel text.
  String get deleteConfirmationCancel => get('deleteConfirmationCancel');

  /// Gets the localized delete confirmation delete text.
  String get deleteConfirmationDelete => get('deleteConfirmationDelete');

  /// Gets the localized delete success message text.
  String get deleteSuccessMessage => get('deleteSuccessMessage');

  /// Gets the localized undo button text.
  String get undoButtonText => get('undoButtonText');

  /// Gets the localized navigation failed text.
  String get navigationFailed => get('navigationFailed');

  /// Gets the localized retry text.
  String get retry => get('retry');

  /// Gets the localized switch to speech text.
  String get switchToSpeech => get('switchToSpeech');

  /// Gets the localized switch to text text.
  String get switchToText => get('switchToText');

  /// Gets the localized offline message text.
  String get offlineMessage => get('offlineMessage');

  /// Gets the localized error checking connectivity text.
  String get errorCheckingConnectivity => get('errorCheckingConnectivity');

  /// Gets the localized duplicate question warning text.
  String get duplicateQuestionWarning => get('duplicateQuestionWarning');

  /// Gets the localized duplicate question message text.
  String get duplicateQuestionMessage => get('duplicateQuestionMessage');

  /// Gets the localized submit anyway text.
  String get submitAnyway => get('submitAnyway');

  /// Gets the localized recent questions title text.
  String get recentQuestionsTitle => get('recentQuestionsTitle');

  /// Gets the localized recent questions tooltip text.
  String get recentQuestionsTooltip => get('recentQuestionsTooltip');

  /// Gets the localized confirm switch to text title.
  String get confirmSwitchToTextTitle => get('confirmSwitchToTextTitle');

  /// Gets the localized confirm switch to text message.
  String get confirmSwitchToTextMessage => get('confirmSwitchToTextMessage');

  /// Gets the localized confirm switch to speech title.
  String get confirmSwitchToSpeechTitle => get('confirmSwitchToSpeechTitle');

  /// Gets the localized confirm switch to speech message.
  String get confirmSwitchToSpeechMessage =>
      get('confirmSwitchToSpeechMessage');

  /// Gets the localized confirm switch button text.
  String get confirmSwitch => get('confirmSwitch');

  /// Gets the localized cancel button text.
  String get cancel => get('cancel');

  /// Gets the localized English language name.
  String get languageEnglish => get('languageEnglish');

  /// Gets the localized Spanish language name.
  String get languageSpanish => get('languageSpanish');

  /// Gets the localized French language name.
  String get languageFrench => get('languageFrench');

  /// Gets the localized Russian language name.
  String get languageRussian => get('languageRussian');

  /// Gets the localized empty question error message.
  String get emptyQuestionError => get('emptyQuestionError');

  /// Gets the localized settings title.
  String get settings => get('settings');

  /// Gets the localized theme label.
  String get theme => get('theme');

  /// Gets the localized light theme label.
  String get lightTheme => get('lightTheme');

  /// Gets the localized dark theme label.
  String get darkTheme => get('darkTheme');

  /// Gets the localized system theme label.
  String get systemTheme => get('systemTheme');

  /// Gets the localized rate limit exceeded message.
  String get rateLimitExceeded => get('rateLimitExceeded');

  /// Gets the localized voice preview text.
  String get voicePreviewText => get('voicePreviewText');

  /// Gets the localized voice preference saved message.
  String get voicePreferenceSaved => get('voicePreferenceSaved');

  /// Gets the localized error with details message.
  String errorWithDetails(String error) =>
      get('errorWithDetails').replaceAll('{error}', error);

  /// Gets the localized select voice text.
  String get selectVoice => get('selectVoice');

  /// Gets the localized text-to-speech text.
  String get textToSpeech => get('textToSpeech');

  /// Gets the localized voice selection text.
  String get voiceSelection => get('voiceSelection');

  // Subscription localization

  /// Gets the localized subscription prompt title.
  String get subscriptionPromptTitle => get('subscriptionPromptTitle');

  /// Gets the localized subscription prompt message.
  String get subscriptionPromptMessage => get('subscriptionPromptMessage');

  /// Gets the localized subscription prompt benefits label.
  String get subscriptionPromptBenefits => get('subscriptionPromptBenefits');

  /// Gets the localized subscription prompt benefit 1.
  String get subscriptionPromptBenefit1 => get('subscriptionPromptBenefit1');

  /// Gets the localized subscription prompt benefit 2.
  String get subscriptionPromptBenefit2 => get('subscriptionPromptBenefit2');

  /// Gets the localized subscription prompt purchase button text.
  String get subscriptionPromptPurchaseButton =>
      get('subscriptionPromptPurchaseButton');

  /// Gets the localized subscription prompt restore button text.
  String get subscriptionPromptRestoreButton =>
      get('subscriptionPromptRestoreButton');

  /// Gets the localized subscription prompt view history button text.
  String get subscriptionPromptViewHistoryButton =>
      get('subscriptionPromptViewHistoryButton');

  /// Gets the localized subscription network warning message.
  String get subscriptionNetworkWarning => get('subscriptionNetworkWarning');

  /// Gets the localized subscription retry button text.
  String get subscriptionRetryButton => get('subscriptionRetryButton');

  /// Gets the localized subscription purchase failed message.
  String get subscriptionPurchaseFailed => get('subscriptionPurchaseFailed');

  /// Gets the localized subscription restore failed message.
  String get subscriptionRestoreFailed => get('subscriptionRestoreFailed');

  /// Gets the localized FAQ/Tutorial title.
  String get faqTutorialTitle => get('faqTutorialTitle');

  /// Gets the localized FAQ/Tutorial button text.
  String get faqTutorialButton => get('faqTutorialButton');

  /// Gets the localized FAQ content.
  String get faqContent => get('faqContent');

  // Health Check localization

  /// Gets the localized health check server unavailable message.
  String get healthCheckServerUnavailable =>
      get('healthCheckServerUnavailable');

  /// Gets the localized health check retry button text.
  String get healthCheckRetryButton => get('healthCheckRetryButton');

  // Version Update localization

  /// Gets the localized version update available message.
  String get versionUpdateAvailable => get('versionUpdateAvailable');

  /// Gets the localized version update details message with version numbers.
  String versionUpdateDetails(String current, String newVersion) => get(
    'versionUpdateDetails',
  ).replaceAll('{current}', current).replaceAll('{new}', newVersion);

  /// Gets the localized version update button text.
  String get versionUpdateButton => get('versionUpdateButton');

  // Dismiss localization

  /// Gets the localized dismiss button text.
  String get dismiss => get('dismiss');

  // Font Size localization

  /// Gets the localized font size setting label.
  String get settingsFontSize => get('settingsFontSize');

  /// Gets the localized font size setting description.
  String get settingsFontSizeDescription => get('settingsFontSizeDescription');
}

/// Localization delegate for the Faith Compass application.
class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  /// Creates an instance of [_AppLocalizationsDelegate].
  const _AppLocalizationsDelegate();

  /// Checks if the given locale is supported.
  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.isSupported(locale.languageCode);

  /// Loads the localization for the given locale.
  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  /// Determines if the delegate should be reloaded.
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
