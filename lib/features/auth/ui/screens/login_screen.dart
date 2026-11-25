import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/auth/ui/controller/login_controller.dart';

class LoginScreen extends StatefulWidget {
  final AuthService authService;

  const LoginScreen({super.key, required this.authService});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginController _controller;
  double _horizontalTransitionDirection = 1;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = LoginController(authService: widget.authService);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    await _controller.submit(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _setMode(AuthMode mode) {
    if (mode == _controller.mode) return;
    _horizontalTransitionDirection = mode == AuthMode.welcome ? -1 : 1;
    _controller.setMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Hero Image / Upper Graphic
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: MediaQuery.of(context).size.height * 0.35,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Replace with your local asset when ready (assets/images/auth_hero.jpg)
                Image.asset(
                  'assets/images/welcome-bg.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(color: colorScheme.muted);
                  },
                ),
                // Gradient Scrim for seamless transition into background
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.background.withValues(alpha: 0),
                        colorScheme.background.withValues(alpha: 0),
                        colorScheme.background.withValues(alpha: 0.4),
                        colorScheme.background,
                      ],
                      stops: const [0.0, 0.65, 0.75, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Interactive Form Container
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) {
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 500),
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              alignment: Alignment.bottomCenter,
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
                            return AnimatedBuilder(
                              animation: curved,
                              child: child,
                              builder: (context, child) {
                                final isCurrentChild =
                                    _controller.mode == AuthMode.welcome
                                    ? child?.key ==
                                          const ValueKey('welcome_view')
                                    : child?.key == ValueKey(_controller.mode);
                                final progress = curved.value;
                                final offsetX = isCurrentChild
                                    ? _horizontalTransitionDirection *
                                          (1 - progress)
                                    : _horizontalTransitionDirection *
                                          (progress - 1);

                                return FractionalTranslation(
                                  translation: Offset(offsetX, 0),
                                  child: FadeTransition(
                                    opacity: curved,
                                    child: child,
                                  ),
                                );
                              },
                            );
                          },
                          child: _buildCardContent(context, colorScheme),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardContent(BuildContext context, ShadColorScheme colorScheme) {
    switch (_controller.mode) {
      case AuthMode.welcome:
        return _buildWelcomeView(context, colorScheme);
      case AuthMode.login:
        return _buildFormView(
          context: context,
          colorScheme: colorScheme,
          title: 'Welcome Back',
          description: 'Sign in to access your campus events and friends.',
          submitLabel: 'Sign In',
        );
      case AuthMode.signUp:
        return _buildFormView(
          context: context,
          colorScheme: colorScheme,
          title: 'Create Account',
          description:
              'Join CampusConnect to discover campus rec & activities.',
          submitLabel: 'Get Started',
        );
    }
  }

  // Dual Button Welcome Landing
  Widget _buildWelcomeView(BuildContext context, ShadColorScheme colorScheme) {
    return Column(
      key: const ValueKey('welcome_view'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('CampusConnect', style: AppTheme.headingLarge(context)),
        const SizedBox(height: 6),
        Text(
          'Find student events, intramurals, and rec facilities all in one place.',
          style: AppTheme.body(context)
              .copyWith(color: colorScheme.mutedForeground),
        ),
        const SizedBox(height: 28),
        ShadButton.raw(
          variant: ShadButtonVariant.outline,
          onPressed: () => _setMode(AuthMode.signUp),
          child: const Text('Sign Up'),
        ),
        const SizedBox(height: 10),
        ShadButton(
          onPressed: () => _setMode(AuthMode.login),
          child: const Text('Log In'),
        ),
      ],
    );
  }

  // Reusable 3-Item Input Form (Email + Password + Submit)
  Widget _buildFormView({
    required BuildContext context,
    required ShadColorScheme colorScheme,
    required String title,
    required String description,
    required String submitLabel,
  }) {
    return Column(
      key: ValueKey(_controller.mode),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: _controller.isLoading
                  ? null
                  : () => _setMode(AuthMode.welcome),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title, style: AppTheme.headingMedium(context)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: AppTheme.body(context)
              .copyWith(color: colorScheme.mutedForeground),
        ),
        const SizedBox(height: 20),
        Text(
          'Student Email',
          style: AppTheme.caption(context)
              .copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        ShadInput(
          controller: _emailController,
          placeholder: const Text('name@dcmail.ca'),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          enabled: !_controller.isLoading,
          onChanged: (_) => _controller.clearError(),
        ),
        const SizedBox(height: 14),
        Text(
          'Password',
          style: AppTheme.caption(context)
              .copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        ShadInput(
          controller: _passwordController,
          placeholder: const Text('Enter your password'),
          obscureText: _controller.obscurePassword,
          textInputAction: TextInputAction.done,
          enabled: !_controller.isLoading,
          onSubmitted: (_) => _handleSubmit(),
          onChanged: (_) => _controller.clearError(),
          trailing: SizedBox(
            width: 24,
            height: 24,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(
                _controller.obscurePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                size: 16,
              ),
              onPressed: _controller.isLoading
                  ? null
                  : _controller.togglePasswordVisibility,
            ),
          ),
        ),
        if (_controller.errorMessage != null) ...[
          const SizedBox(height: 10),
          Text(
            _controller.errorMessage!,
            style: AppTheme.caption(context)
                .copyWith(color: colorScheme.destructive),
          ),
        ],
        const SizedBox(height: 20),
        ShadButton(
          onPressed: _controller.isLoading ? null : _handleSubmit,
          child: _controller.isLoading
              ? ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.2,
                  ),
                  child: const SizedBox(height: 4, child: ShadProgress()),
                )
              : Text(submitLabel),
        ),
      ],
    );
  }
}
