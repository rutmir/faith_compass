import 'package:faith_compass/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'localization/app_localizations.dart';
import 'providers/health_check_provider.dart';
import 'providers/subscription_provider.dart';
import 'providers/tts_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/subscription_prompt_screen.dart';
import 'services/connectivity_service.dart';
import 'services/health_check_service.dart';
import 'services/input_state_manager.dart';
import 'services/preference_service.dart';
import 'services/question_reuse_service.dart';
import 'services/subscription_service.dart';
import 'services/tts_service.dart';
import 'themes/app_themes.dart';
import 'utils/health_guard.dart';
// import 'utils/subscription_guard.dart';

void main() async {
  await dotenv.load(fileName: '.env');
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize services
  final preferenceService = PreferenceService();
  await preferenceService.initialize();
  final ttsService = TTSService();
  await ttsService.initialize();

  // Initialize ConnectivityService
  final connectivityService = ConnectivityService();
  await connectivityService.initialize();

  // Initialize HealthCheckService
  final healthCheckService = HealthCheckService();
  // await healthCheckService.initialize();
  // Reset version update dismissed flag on app startup
  await healthCheckService.removeVersionUpdateDismissed();
  await healthCheckService.checkHealth();

  final subscriptionService = SubscriptionService();
  await subscriptionService.initialize();

  final settingsProvider = SettingsProvider();
  await settingsProvider.initialize();
  final ttsProvider = TTSProvider();
  await ttsProvider.initialize();
  final inputStateManager = InputStateManager();
  await inputStateManager.initialize();
  final healthCheckProvider = HealthCheckProvider(healthCheckService);
  final subscriptionProvider = SubscriptionProvider(subscriptionService);
  await subscriptionProvider.checkStatus();

  await QuestionReuseService().clearRecentQuestion();

  runApp(
    MultiProvider(
      providers: [
        // ChangeNotifierProvider(create: (_) => AlarmProvider()),
        // ChangeNotifierProvider(create: (_) => ScheduleProvider()),
        // ChangeNotifierProvider(create: (_) => ContentProvider()),
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: ttsProvider),
        ChangeNotifierProvider.value(value: inputStateManager),
        ChangeNotifierProvider.value(value: connectivityService),
        ChangeNotifierProvider.value(value: subscriptionProvider),
        ChangeNotifierProvider.value(value: healthCheckProvider),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) =>
      Consumer3<SubscriptionProvider, HealthCheckProvider, SettingsProvider>(
        builder:
            (
              context,
              subscriptionProvider,
              healthCheckProvider,
              settingsProvider,
              child,
            ) {
              // Show loading state during initial status check
              if (subscriptionProvider.isUnknown &&
                  healthCheckProvider.isHealthy) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Future.delayed(const Duration(seconds: 60), () {
                    subscriptionProvider.checkStatus();
                  });
                });
              }

              // Show main dashboard for subscribers
              return MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: Locale(settingsProvider.settings.language),
                onGenerateTitle: (context) =>
                    AppLocalizations.of(context)!.appTitle,
                theme: AppThemes.lightTheme,
                darkTheme: AppThemes.darkTheme,
                themeMode: settingsProvider.settings.themeMode,
                builder: (context, child) {
                  // Apply global font size scaling using TextScaler
                  final fontSizePercentage =
                      settingsProvider.settings.fontSizePercentage;
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(fontSizePercentage),
                    ),
                    child: child!,
                  );
                },
                home:
                    healthCheckProvider.healthStatus != null &&
                        HealthGuard.shouldBlockAdviceRequests(
                          healthCheckProvider.healthStatus!,
                          hasActiveSubscription: subscriptionProvider.isActive,
                        )
                    ? const SubscriptionPromptScreen()
                    : const DashboardScreen(),
                debugShowCheckedModeBanner: false, // Add this line
                // navigatorKey: navigatorKey,
              );
            },
      );
}
