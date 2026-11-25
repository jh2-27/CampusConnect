import 'dart:ui';

import 'package:group_project_repo/features/auth/ui/controller/onboarding_controller.dart';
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
  late final OnboardingController _controller;
  double _transitionDirection = 1;

  @override
  void initState() {
    super.initState();
    _controller = OnboardingController(authService: widget.authService);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onNextPressed() async {
    FocusScope.of(context).unfocus();
    if (_controller.currentStep < _controller.totalSteps - 1) {
      _transitionDirection = 1;
      _controller.nextStep();
    } else {
      final success = await _controller.saveProfile(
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
    _transitionDirection = -1;
    _controller.previousStep();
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
              listenable: _controller,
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
                                'Step ${_controller.currentStep + 1} of ${_controller.totalSteps}',
                                style: AppTheme.caption(context).copyWith(
                                  color: colorScheme.mutedForeground,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: LinearProgressIndicator(
                              value: _controller.progress,
                              minHeight: 5,
                              color: colorScheme.primary,
                              backgroundColor: colorScheme.muted,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable Step Body with Horizontal Switcher
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              layoutBuilder: (currentChild, previousChildren) {
                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    ...previousChildren,
                                    if (currentChild != null) currentChild,
                                  ],
                                );
                              },
                              transitionBuilder: (child, animation) {
                                final curved = CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                  reverseCurve: Curves.easeInCubic,
                                );

                                final isIncoming =
                                    animation.status != AnimationStatus.reverse;

                                final beginOffset = isIncoming
                                    ? Offset(_transitionDirection, 0)
                                    : Offset.zero;

                                final endOffset = isIncoming
                                    ? Offset.zero
                                    : Offset(-_transitionDirection, 0);

                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: beginOffset,
                                    end: endOffset,
                                  ).animate(curved),
                                  child: FadeTransition(
                                    opacity: curved,
                                    child: child,
                                  ),
                                );
                              },
                              child: _buildStepContent(context, colorScheme),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Bottom Navigation Action Bar
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Row(
                          children: [
                            if (_controller.currentStep > 0)
                              Expanded(
                                child: ShadButton.raw(
                                  variant: ShadButtonVariant.outline,
                                  onPressed: _controller.isSaving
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
                                onPressed: _controller.isSaving
                                    ? null
                                    : _onNextPressed,
                                decoration: const ShadDecoration(
                                  border: ShadBorder(
                                    radius: BorderRadius.all(
                                      Radius.circular(14),
                                    ),
                                  ),
                                ),
                                child: _controller.isSaving
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colorScheme.primaryForeground,
                                        ),
                                      )
                                    : Text(
                                        _controller.currentStep ==
                                                _controller.totalSteps - 1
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

  Widget _buildStepContent(BuildContext context, ShadColorScheme colorScheme) {
    switch (_controller.currentStep) {
      case 0:
        return _buildIdentityStep(context, colorScheme);
      case 1:
        return _buildAboutStep(context, colorScheme);
      case 2:
        return _buildSocialsStep(context, colorScheme);
      default:
        return const SizedBox.shrink();
    }
  }

  // Step 1: Identity & Campus Info
  Widget _buildIdentityStep(BuildContext context, ShadColorScheme colorScheme) {
    return Column(
      key: const ValueKey('step_0_identity'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Let\'s set up your profile',
          style: AppTheme.headingLarge(context),
        ),
        const SizedBox(height: 6),
        Text(
          'Tell us how you\'ll appear on CampusConnect.',
          style: AppTheme.body(context)
              .copyWith(color: colorScheme.mutedForeground),
        ),
        const SizedBox(height: 24),
        _buildLabel(context, 'Display Name *'),
        const SizedBox(height: 6),
        ShadInput(
          controller: _controller.displayNameController,
          placeholder: const Text('e.g. Alex Chen'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          enabled: !_controller.isSaving,
          onChanged: (_) => _controller.clearError(),
        ),
        const SizedBox(height: 14),
        _buildLabel(context, 'Username *'),
        const SizedBox(height: 6),
        ShadInput(
          controller: _controller.usernameController,
          placeholder: const Text('e.g. alex_chen'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          enabled: !_controller.isSaving,
          onChanged: (_) => _controller.clearError(),
        ),
        const SizedBox(height: 14),
        _buildLabel(context, 'Program / Major *'),
        const SizedBox(height: 6),
        ShadInput(
          controller: _controller.programNameController,
          placeholder: const Text('e.g. Computer Programming'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          enabled: !_controller.isSaving,
          onChanged: (_) => _controller.clearError(),
        ),
        _buildErrorIfAny(colorScheme),
      ],
    );
  }

  // Step 2: About & Avatar
  Widget _buildAboutStep(BuildContext context, ShadColorScheme colorScheme) {
    return Column(
      key: const ValueKey('step_1_about'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Add a personal touch', style: AppTheme.headingLarge(context)),
        const SizedBox(height: 6),
        Text(
          'Share a quick bio so other students can get to know you.',
          style: AppTheme.body(context)
              .copyWith(color: colorScheme.mutedForeground),
        ),
        const SizedBox(height: 24),
        Center(
          child: Stack(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: colorScheme.muted,
                backgroundImage: _controller.selectedPhotoUrl != null
                    ? NetworkImage(_controller.selectedPhotoUrl!)
                    : null,
                child: _controller.selectedPhotoUrl == null
                    ? Icon(
                        Icons.person_outline,
                        size: 36,
                        color: colorScheme.mutedForeground,
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: colorScheme.primary,
                  child: Icon(
                    Icons.add_a_photo,
                    size: 14,
                    color: colorScheme.primaryForeground,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildLabel(context, 'Short Bio (Optional)'),
        const SizedBox(height: 6),
        ShadInput(
          controller: _controller.bioController,
          placeholder: const Text(
            'e.g. Into campus rec, basketball, and web dev!',
          ),
          maxLines: 3,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          enabled: !_controller.isSaving,
          onChanged: (_) => _controller.clearError(),
        ),
        _buildErrorIfAny(colorScheme),
      ],
    );
  }

  // Step 3: Social Links
  Widget _buildSocialsStep(BuildContext context, ShadColorScheme colorScheme) {
    return Column(
      key: const ValueKey('step_2_socials'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Connect your socials', style: AppTheme.headingLarge(context)),
        const SizedBox(height: 6),
        Text(
          'Optional. Make it easy for new campus friends to reach you.',
          style: AppTheme.body(context)
              .copyWith(color: colorScheme.mutedForeground),
        ),
        const SizedBox(height: 24),
        _buildLabel(context, 'Instagram Handle'),
        const SizedBox(height: 6),
        ShadInput(
          controller: _controller.instagramController,
          placeholder: const Text('@username'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: _inputDecoration(),
          enabled: !_controller.isSaving,
        ),
        const SizedBox(height: 14),
        _buildLabel(context, 'GitHub Username'),
        const SizedBox(height: 6),
        ShadInput(
          controller: _controller.githubController,
          placeholder: const Text('username'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: _inputDecoration(),
          enabled: !_controller.isSaving,
        ),
        const SizedBox(height: 14),
        _buildLabel(context, 'Discord Tag'),
        const SizedBox(height: 6),
        ShadInput(
          controller: _controller.discordController,
          placeholder: const Text('username'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: _inputDecoration(),
          enabled: !_controller.isSaving,
        ),
        _buildErrorIfAny(colorScheme),
      ],
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    return Text(
      text,
      style: AppTheme.caption(context).copyWith(fontWeight: FontWeight.w500),
    );
  }

  Widget _buildErrorIfAny(ShadColorScheme colorScheme) {
    if (_controller.errorMessage == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        _controller.errorMessage!,
        style: AppTheme.caption(context)
            .copyWith(color: colorScheme.destructive),
      ),
    );
  }

  ShadDecoration _inputDecoration() {
    return const ShadDecoration(
      border: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
      focusedBorder: ShadBorder(radius: BorderRadius.all(Radius.circular(14))),
    );
  }
}
