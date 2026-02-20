import 'package:faith_compass/services/health_check_service.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../components/animated_bible_button.dart';
import '../components/breathing_widget.dart';
import '../components/glass_card.dart';
import '../components/primary_button.dart';
import '../components/secondary_button.dart';
import '../components/symbol_background.dart';
import '../constants/border_radius.dart';
import '../constants/spacing.dart';
import '../localization/app_localizations.dart';
import '../providers/health_check_provider.dart';
import '../screens/advice_history_list_screen.dart';
import '../screens/advice_screen.dart';
import '../screens/faq_tutorial_screen.dart';
import '../screens/settings_screen.dart';
import '../themes/app_colors.dart';
import '../utils/health_guard.dart';
import '../utils/logger.dart';
import '../widgets/health_banner.dart';
import '../widgets/version_update_notification.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _pulseController;
  late AnimationController _crossWatermarkController;
  late Animation<double> _welcomeFade;
  late Animation<Offset> _welcomeSlide;
  late Animation<double> _primaryButtonFade;
  late Animation<Offset> _primaryButtonSlide;
  late Animation<double> _secondaryButtonFade;
  late Animation<Offset> _secondaryButtonSlide;
  late Animation<double> _backgroundFade;
  late Animation<double> _pulseAnimation;

  // Version update notification state
  String? _currentVersion;
  bool _isVersionUpdateDismissed = false;
  bool _isUnhealthyStatusDismissed = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentVersion();
    _checkVersionUpdateDismissed();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _crossWatermarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);

    _backgroundFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );

    _welcomeFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _welcomeSlide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
          ),
        );

    _primaryButtonFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
      ),
    );

    _primaryButtonSlide =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.2, 0.6, curve: Curves.easeOutCubic),
          ),
        );

    _secondaryButtonFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
      ),
    );

    _secondaryButtonSlide =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.4, 0.8, curve: Curves.easeOutCubic),
          ),
        );

    _pulseAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    _crossWatermarkController.dispose();
    super.dispose();
  }

  /// Load the current app version from package info.
  Future<void> _loadCurrentVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _currentVersion = packageInfo.version;
        });
      }
    } catch (e) {
      // If we can't get the version, we'll just not show the notification
      AppLogger.error('Error loading app version: $e');
    }
  }

  /// Check if the version update notification was previously dismissed.
  Future<void> _checkVersionUpdateDismissed() async {
    try {
      final dismissed = await HealthCheckService().isVersionUpdateDismissed();
      if (mounted) {
        setState(() {
          _isVersionUpdateDismissed = dismissed;
        });
      }
    } catch (e) {
      AppLogger.error('Error checking version update dismissed state: $e');
    }
  }

  /// Handle dismissing the version update notification.
  Future<void> _dismissVersionUpdate() async {
    try {
      await HealthCheckService().dismissVersionUpdate();
      if (mounted) {
        setState(() {
          _isVersionUpdateDismissed = true;
        });
      }
    } catch (e) {
      AppLogger.error('Error dismissing version update: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;

    return Consumer<HealthCheckProvider>(
      builder: (context, healthCheckProvider, child) {
        // Check if version update notification should be shown
        final healthStatus = healthCheckProvider.healthStatus;
        final shouldShowUpdate =
            healthStatus != null &&
            _currentVersion != null &&
            !_isVersionUpdateDismissed &&
            HealthGuard.shouldShowUpdateNotification(
              healthStatus,
              _currentVersion!,
            );

        return Scaffold(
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
                icon: const Icon(Icons.info_outline),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FaqTutorialScreen(),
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
              // Background Symbols with Enhanced Breathing Effects
              FadeTransition(
                opacity: _backgroundFade,
                child: const Stack(
                  children: [
                    // Top Left - Dove (Holy Spirit)
                    Positioned.fill(
                      child: BreathingWidget(
                        duration: Duration(seconds: 6),
                        minOpacity: 0.02,
                        maxOpacity: 0.06,
                        minScale: 1.0,
                        maxScale: 1.08,
                        child: SymbolBackground(
                          symbol: SymbolType.dove,
                          position: SymbolPosition.topLeft,
                          size: 220,
                          opacity: 1.0,
                          offset: -35,
                        ),
                      ),
                    ),
                    // Top Right - Cross (Faith Foundation)
                    Positioned.fill(
                      child: BreathingWidget(
                        duration: Duration(seconds: 8),
                        minOpacity: 0.015,
                        maxOpacity: 0.045,
                        minScale: 1.0,
                        maxScale: 1.06,
                        child: SymbolBackground(
                          symbol: SymbolType.cross,
                          position: SymbolPosition.topRight,
                          size: 200,
                          opacity: 1.0,
                          offset: -30,
                        ),
                      ),
                    ),
                    // Bottom Right - Ichthys (Early Christian Symbol)
                    Positioned.fill(
                      child: BreathingWidget(
                        duration: Duration(seconds: 5),
                        minOpacity: 0.025,
                        maxOpacity: 0.07,
                        minScale: 1.0,
                        maxScale: 1.1,
                        child: SymbolBackground(
                          symbol: SymbolType.ichthys,
                          position: SymbolPosition.bottomRight,
                          size: 250,
                          opacity: 1.0,
                          offset: -15,
                        ),
                      ),
                    ),
                    // Bottom Left - Anchor (Hope)
                    Positioned.fill(
                      child: BreathingWidget(
                        duration: Duration(seconds: 7),
                        minOpacity: 0.02,
                        maxOpacity: 0.055,
                        minScale: 1.0,
                        maxScale: 1.07,
                        child: SymbolBackground(
                          symbol: SymbolType.crossCompass, // SymbolType.anchor,
                          position: SymbolPosition.bottomLeft,
                          size: 480,
                          opacity: 1.0,
                          offset: -150,
                          offset2: 200,
                        ),
                      ),
                    ),
                    // Center Left - Small Dove (Additional Symbol)
                    Positioned.fill(
                      child: BreathingWidget(
                        duration: Duration(seconds: 9),
                        minOpacity: 0.01,
                        maxOpacity: 0.03,
                        minScale: 1.0,
                        maxScale: 1.05,
                        child: SymbolBackground(
                          symbol: SymbolType.dove,
                          position: SymbolPosition.bottomLeft,
                          size: 120,
                          opacity: 1.0,
                          offset: 80,
                        ),
                      ),
                    ),
                    // Center Right - Small Cross (Additional Symbol)
                    Positioned.fill(
                      child: BreathingWidget(
                        duration: Duration(seconds: 10),
                        minOpacity: 0.01,
                        maxOpacity: 0.035,
                        minScale: 1.0,
                        maxScale: 1.04,
                        child: SymbolBackground(
                          symbol: SymbolType.cross,
                          position: SymbolPosition.topRight,
                          size: 140,
                          opacity: 1.0,
                          offset: 100,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(spacingL),
                  child: Column(
                    children: [
                      // Version Update Notification
                      if (shouldShowUpdate &&
                          healthStatus.lastAppVersionForCurrentOS != null)
                        VersionUpdateNotification(
                          isVisible: true,
                          currentVersion: _currentVersion!,
                          newVersion: healthStatus.lastAppVersionForCurrentOS!,
                          onDismiss: _dismissVersionUpdate,
                        ),
                      const SizedBox(height: spacingXL),
                      // Welcome Card with Pulse Effect
                      FadeTransition(
                        opacity: _welcomeFade,
                        child: SlideTransition(
                          position: _welcomeSlide,
                          child: AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) => Transform.scale(
                              scale: _pulseAnimation.value,
                              child: child,
                            ),
                            child: GlassCard(
                              padding: const EdgeInsets.all(spacingXL),
                              borderRadius: radiusXL,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AnimatedBibleButton(
                                    size: 300,
                                    color: warmStone,
                                    onPressed: () {
                                      if (HealthGuard.shouldShowHealthWarning(
                                        healthStatus,
                                      )) {
                                        if (mounted) {
                                          setState(() {
                                            _isUnhealthyStatusDismissed = false;
                                          });
                                        }
                                      } else {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const AdviceScreen(),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: spacingXXL),
                      HealthBanner(
                        isVisible:
                            !_isUnhealthyStatusDismissed &&
                            HealthGuard.shouldShowHealthWarning(healthStatus),
                        onDismiss: () {
                          if (mounted) {
                            setState(() {
                              _isUnhealthyStatusDismissed = true;
                            });
                          }
                        },
                        onRetry: () {
                          if (!healthCheckProvider.isLoading) {
                            healthCheckProvider.retryHealthCheck();
                          }
                        },
                      ),
                      // Primary Button - Ask a Question with Interactive Animation
                      if (!HealthGuard.shouldShowHealthWarning(healthStatus))
                        FadeTransition(
                          opacity: _primaryButtonFade,
                          child: SlideTransition(
                            position: _primaryButtonSlide,
                            child: _AnimatedButtonWrapper(
                              child: PrimaryButton(
                                text: localizations.enterQuestion,
                                icon: Icons.chat_bubble_outline,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AdviceScreen(),
                                    ),
                                  );
                                },
                                height: 60,
                                borderRadius: radiusL,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: spacingL),
                      // Secondary Button - View Advice History with
                      //Interactive Animation
                      FadeTransition(
                        opacity: _secondaryButtonFade,
                        child: SlideTransition(
                          position: _secondaryButtonSlide,
                          child: _AnimatedButtonWrapper(
                            child: SecondaryButton(
                              text: localizations.historyListTitle,
                              icon: Icons.history,
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AdviceHistoryListScreen(),
                                  ),
                                );
                              },
                              height: 60,
                              borderRadius: radiusL,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A wrapper widget that adds interactive animations to buttons.
///
/// This widget provides subtle scale and opacity animations on press
/// to enhance the tactile feel of button interactions.
class _AnimatedButtonWrapper extends StatefulWidget {
  final Widget child;

  const _AnimatedButtonWrapper({required this.child});

  @override
  State<_AnimatedButtonWrapper> createState() => _AnimatedButtonWrapperState();
}

class _AnimatedButtonWrapperState extends State<_AnimatedButtonWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.96,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => _controller.forward(),
    onTapUp: (_) => _controller.reverse(),
    onTapCancel: () => _controller.reverse(),
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: Opacity(opacity: _opacityAnimation.value, child: child),
      ),
      child: widget.child,
    ),
  );
}
