import 'dart:ui';

import 'package:group_project_repo/features/auth/ui/controller/onboarding_controller.dart';
import 'package:group_project_repo/features/auth/ui/widgets/onboarding/about_step.dart';
import 'package:group_project_repo/features/auth/ui/widgets/onboarding/identity_step.dart';
import 'package:group_project_repo/features/auth/ui/widgets/onboarding/social_step.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';

class OnboardingScreen extends StatefulWidget {
  final AuthService authService;
  final String userId;
  final String email;

  const OnboardingScreen({
    super.key,
    required this.authService,
    required this.userId,
    required this.email,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final OnboardingController _onboarding;
  late final PageController _pageController;
  static const _stepDuration = Duration(milliseconds: 350);
  static const _stepCurve = Curves.easeOutCubic;

  @override
  void initState() {
    super.initState();
    _onboarding = OnboardingController(
      authService: widget.authService,
      email: widget.email,
    );
    _pageController = PageController(initialPage: _onboarding.currentStep);
  }

  @override
  void dispose() {
    _onboarding.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onNextPressed() async {
    FocusScope.of(context).unfocus();
    if (_onboarding.currentStep < _onboarding.totalSteps - 1) {
      final before = _onboarding.currentStep;
      _onboarding.nextStep();

      if (_onboarding.currentStep != before) {
        _pageController.animateToPage(
          _onboarding.currentStep,
          duration: _stepDuration,
          curve: _stepCurve,
        );
      }
    } else {
      final success = await _onboarding.saveProfile(
        userId: widget.userId,
        email: widget.email,
      );
      if (success && mounted) {
        // AuthGate automatically transitions to Home on session/profile ready
      }
    }
  }

  void _onBackPressed() {
    FocusScope.of(context).unfocus();
    _onboarding.previousStep();
    _pageController.animateToPage(
      _onboarding.currentStep,
      duration: _stepDuration,
      curve: _stepCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Blurred Vibrant Orbs Background
          Positioned.fill(
            child: Stack(
              children: [
                Positioned(
                  top: -60,
                  left: -40,
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primary.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 100,
                  right: -50,
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.purpleAccent.withValues(alpha: 0.25),
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.4,
                  left: MediaQuery.of(context).size.width * 0.3,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.cyanAccent.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
                    child: Container(
                      color: colorScheme.background.withValues(alpha: 0.65),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Foreground Form Content & Controls
          SafeArea(
            child: ListenableBuilder(
              listenable: _onboarding,
              builder: (context, _) {
                return Column(
                  children: [
                    // Top Progress Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Step ${_onboarding.currentStep + 1} of ${_onboarding.totalSteps}',
                                style: AppTheme.caption(context).copyWith(
                                  color: colorScheme.mutedForeground,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TweenAnimationBuilder<double>(
                            tween: Tween(end: _onboarding.progress),
                            duration: _stepDuration,
                            curve: _stepCurve,
                            builder: (context, value, _) => ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 5,
                                color: colorScheme.primary,
                                backgroundColor: colorScheme.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable Step Body with Horizontal Switcher
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _stepPage(IdentityStep(controller: _onboarding)),
                          _stepPage(
                            AboutStep(
                              controller: _onboarding,
                              colorScheme: colorScheme,
                            ),
                          ),
                          _stepPage(
                            SocialStep(
                              controller: _onboarding,
                              colorScheme: colorScheme,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom Navigation Action Bar
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Row(
                          children: [
                            if (_onboarding.currentStep > 0)
                              Expanded(
                                child: ShadButton.raw(
                                  variant: ShadButtonVariant.outline,
                                  onPressed: _onboarding.isSaving
                                      ? null
                                      : _onBackPressed,
                                  decoration: const ShadDecoration(
                                    border: ShadBorder(
                                      radius: BorderRadius.all(
                                        Radius.circular(14),
                                      ),
                                    ),
                                  ),
                                  child: const Text('Back'),
                                ),
                              )
                            else
                              const Spacer(),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ShadButton(
                                onPressed: _onboarding.isSaving
                                    ? null
                                    : _onNextPressed,
                                decoration: const ShadDecoration(
                                  border: ShadBorder(
                                    radius: BorderRadius.all(
                                      Radius.circular(14),
                                    ),
                                  ),
                                ),
                                child: _onboarding.isSaving
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colorScheme.primaryForeground,
                                        ),
                                      )
                                    : Text(
                                        _onboarding.currentStep ==
                                                _onboarding.totalSteps - 1
                                            ? 'Finish'
                                            : 'Continue',
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepPage(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: child,
        ),
      ),
    );
  }
}
