import 'package:group_project_repo/core/widgets/navigation/create_event_button.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/models/user_model.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/auth/ui/widgets/avatar_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.authService});

  final AuthService authService;

  Future<void> _signOut(BuildContext context) async {
    try {
      await authService.signOut();
      if (!context.mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not sign out: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const CreateEventButton(),
      appBar: AppBar(title: const Text('Profile')),
      body: StreamBuilder<AuthSession>(
        stream: authService.watchAuthSession(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load your profile.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final profile = snapshot.data?.profile;
          if (profile == null) {
            return const Center(
              child: Text('Profile information is unavailable.'),
            );
          }

          return _ProfileContent(
            profile: profile,
            authService: authService,
            onSignOut: () => _signOut(context),
          );
        },
      ),
    );
  }
}

const _socialPlatforms = <String, String>{
  'instagram': 'Instagram',
  'github': 'GitHub',
  'discord': 'Discord',
};

String _normalizeHandle(String platform, String raw) {
  var value = raw.trim();
  final prefixes = switch (platform) {
    'instagram' => const [
      'https://www.instagram.com/',
      'https://instagram.com/',
      'http://instagram.com/',
    ],
    'github' => const ['https://github.com/', 'http://github.com/'],
    'discord' => const [
      'https://discord.com/users/',
      'https://discordapp.com/users/',
    ],
    _ => const <String>[],
  };
  for (final prefix in prefixes) {
    if (value.toLowerCase().startsWith(prefix)) {
      value = value.substring(prefix.length);
      break;
    }
  }
  return value.replaceFirst(RegExp(r'^@+'), '').replaceAll(RegExp(r'/+$'), '');
}

class _ProfileContent extends StatefulWidget {
  const _ProfileContent({
    required this.profile,
    required this.authService,
    required this.onSignOut,
  });

  final UserModel profile;
  final AuthService authService;
  final VoidCallback onSignOut;

  @override
  State<_ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends State<_ProfileContent> {
  late final Map<String, TextEditingController> _controllers;
  late final TextEditingController _programNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _bioController;

  late Set<String> _selectedSocials;
  String? _selectedPhotoUrl;
  bool _hasChanges = false;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final platform in _socialPlatforms.keys)
        platform: TextEditingController(),
    };
    _programNameController = TextEditingController(
      text: widget.profile.programName,
    );
    _emailController = TextEditingController(text: widget.profile.email);
    _bioController = TextEditingController(text: widget.profile.bio ?? '');
    _loadProfileValues();
  }

  @override
  void didUpdateWidget(covariant _ProfileContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_hasChanges &&
        !_isSaving &&
        (oldWidget.profile.socials != widget.profile.socials ||
            oldWidget.profile.photoUrl != widget.profile.photoUrl ||
            oldWidget.profile.programName != widget.profile.programName ||
            oldWidget.profile.bio != widget.profile.bio)) {
      _loadProfileValues();
    }
  }

  void _loadProfileValues() {
    _selectedPhotoUrl = widget.profile.photoUrl;
    _programNameController.text = widget.profile.programName;
    _bioController.text = widget.profile.bio ?? '';
    final socials = widget.profile.socials ?? const <String, String>{};
    _selectedSocials = {
      for (final platform in _socialPlatforms.keys)
        if (socials[platform]?.trim().isNotEmpty == true) platform,
    };
    for (final platform in _socialPlatforms.keys) {
      _controllers[platform]!.text = socials[platform] ?? '';
    }
  }

  void _openAvatarPicker() {
    AvatarPicker.show(
      context: context,
      selectedPhotoUrl: _selectedPhotoUrl,
      onSelected: (photoUrl) {
        if (_selectedPhotoUrl == photoUrl) return;
        setState(() {
          _selectedPhotoUrl = photoUrl;
          _hasChanges = true;
          _saveError = null;
        });
      },
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _programNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _toggleSocial(String platform) {
    setState(() {
      if (_selectedSocials.contains(platform)) {
        _selectedSocials.remove(platform);
        _controllers[platform]!.clear();
      } else {
        _selectedSocials.add(platform);
      }
      _hasChanges = true;
      _saveError = null;
    });
  }

  Future<void> _saveProfileChanges() async {
    final programName = _programNameController.text.trim();
    final bio = _bioController.text.trim();
    if (programName.isEmpty) {
      setState(() {
        _saveError = 'Program cannot be empty.';
      });
      return;
    }

    final updatedSocials = Map<String, String>.from(
      widget.profile.socials ?? const <String, String>{},
    );
    for (final platform in _socialPlatforms.keys) {
      updatedSocials.remove(platform);
    }
    for (final platform in _selectedSocials) {
      final handle = _normalizeHandle(platform, _controllers[platform]!.text);
      if (handle.isEmpty) {
        setState(() {
          _saveError =
              'Enter a handle for ${_socialPlatforms[platform]} or remove it.';
        });
        return;
      }
      updatedSocials[platform] = handle;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      await widget.authService.updateProfile(
        updates: {
          'socials': updatedSocials.isEmpty ? null : updatedSocials,
          'photoUrl': _selectedPhotoUrl,
          'programName': programName,
          'bio': bio.isEmpty ? null : bio,
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Could not save profile changes: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveError = 'Could not save profile changes. Please try again.';
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _hasChanges = false;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile updated.')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 88),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _isSaving ? null : _openAvatarPicker,
                  child: Stack(
                    children: [
                      if (AvatarPicker.presetAvatars.contains(
                        _selectedPhotoUrl,
                      ))
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: colors.muted,
                          backgroundImage: AssetImage(_selectedPhotoUrl!),
                        )
                      else
                        ShadAvatar(
                          _selectedPhotoUrl,
                          size: const Size.square(88),
                          placeholder: const Icon(
                            LucideIcons.userRound,
                            size: 40,
                          ),
                        ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: colors.primary,
                          child: Icon(
                            Icons.add_a_photo,
                            size: 14,
                            color: colors.primaryForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.profile.displayName,
                textAlign: TextAlign.center,
                style: AppTheme.headingLarge(context),
              ),
              const SizedBox(height: 4),
              Text(
                '@${widget.profile.username}',
                textAlign: TextAlign.center,
                style: AppTheme.body(context)
                    .copyWith(color: colors.mutedForeground),
              ),
              const SizedBox(height: 32),
              Text('About', style: AppTheme.headingSmall(context)),
              const SizedBox(height: 18),

              _EditableProfileField(
                label: 'Email',
                controller: _emailController,
                enabled: false,
                onChanged: (_) => () {},
              ),
              _EditableProfileField(
                label: 'Program',
                controller: _programNameController,
                enabled: !_isSaving,
                onChanged: (_) => setState(() {
                  _hasChanges = true;
                  _saveError = null;
                }),
              ),
              _EditableProfileField(
                label: 'Bio',
                controller: _bioController,
                enabled: !_isSaving,
                placeholder: const Text('Add a short bio...'),
                maxLines: 3,
                onChanged: (_) => setState(() {
                  _hasChanges = true;
                  _saveError = null;
                }),
              ),
              const SizedBox(height: 18),
              ShadSeparator.horizontal(
                color: ShadTheme.of(context).colorScheme.mutedForeground,
              ),
              const SizedBox(height: 18),
              Text('Social media', style: AppTheme.headingSmall(context)),
              const SizedBox(height: 12),
              for (final entry in _socialPlatforms.entries) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(entry.value, style: AppTheme.body(context)),
                    ),
                    TextButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _toggleSocial(entry.key),
                      icon: Icon(
                        _selectedSocials.contains(entry.key)
                            ? Icons.remove_circle_outline
                            : Icons.add_circle_outline,
                      ),
                      label: Text(
                        _selectedSocials.contains(entry.key) ? 'Remove' : 'Add',
                      ),
                    ),
                  ],
                ),
                if (_selectedSocials.contains(entry.key)) ...[
                  const SizedBox(height: 4),
                  ShadInput(
                    controller: _controllers[entry.key],
                    placeholder: const Text('@username'),
                    enabled: !_isSaving,
                    onChanged: (_) => setState(() {
                      _hasChanges = true;
                      _saveError = null;
                    }),
                  ),
                ],
                const SizedBox(height: 12),
              ],
              if (_saveError != null) ...[
                Text(
                  _saveError!,
                  style: AppTheme.caption(context)
                      .copyWith(color: colors.destructive),
                ),
                const SizedBox(height: 12),
              ],
              ShadButton(
                onPressed: _hasChanges && !_isSaving
                    ? _saveProfileChanges
                    : null,
                child: Text(_isSaving ? 'Saving...' : 'Save profile changes'),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : widget.onSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditableProfileField extends StatelessWidget {
  const _EditableProfileField({
    required this.label,
    required this.controller,
    required this.enabled,
    required this.onChanged,
    this.placeholder,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final Widget? placeholder;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.caption(context)
                .copyWith(color: colors.mutedForeground),
          ),
          const SizedBox(height: 10),
          ShadInput(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            placeholder: placeholder,
            maxLines: maxLines,
          ),
        ],
      ),
    );
  }
}
