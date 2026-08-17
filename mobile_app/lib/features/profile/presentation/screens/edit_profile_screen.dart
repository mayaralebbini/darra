import 'package:darra_app/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/edit_profile_models.dart';
import '../../domain/models/profile_models.dart';
import '../providers/edit_profile_provider.dart';
import '../providers/profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  bool _didInitialize = false;
  String _initialFullName = '';
  String _initialUsername = '';

  bool get _isDirty {
    if (!_didInitialize) {
      return false;
    }

    final EditProfileRequest request = _currentRequest;

    return request.normalizedFullName != _initialFullName ||
        request.normalizedUsername != _initialUsername;
  }

  EditProfileRequest get _currentRequest {
    return EditProfileRequest(
      fullName: _fullNameController.text,
      username: _usernameController.text,
    );
  }

  @override
  void initState() {
    super.initState();
    _fullNameController.addListener(_onFormChanged);
    _usernameController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    ref.read(editProfileProvider.notifier).clearFailure();

    if (mounted) {
      setState(() {});
    }
  }

  void _initializeFromProfile(DarraProfileSummary profile) {
    if (_didInitialize) {
      return;
    }

    _initialFullName = profile.normalizedFullName;
    _initialUsername = profile.normalizedUsername;

    _fullNameController.text = _initialFullName;
    _usernameController.text = _initialUsername;
    _didInitialize = true;
  }

  String? _validateFullName(String? value) {
    final String normalized = (value ?? '').trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );

    if (normalized.isEmpty) {
      return 'Enter your full name.';
    }

    if (normalized.length < 2) {
      return 'Full name must be at least 2 characters.';
    }

    if (normalized.length > 80) {
      return 'Full name must be 80 characters or fewer.';
    }

    return null;
  }

  String? _validateUsername(String? value) {
    String normalized = (value ?? '').trim().toLowerCase();

    if (normalized.startsWith('@')) {
      normalized = normalized.substring(1);
    }

    if (normalized.isEmpty) {
      return 'Enter a username.';
    }

    if (normalized.length < 3) {
      return 'Username must be at least 3 characters.';
    }

    if (normalized.length > 30) {
      return 'Username must be 30 characters or fewer.';
    }

    if (!RegExp(r'^[a-z0-9._]+$').hasMatch(normalized)) {
      return 'Use letters, numbers, periods, or underscores only.';
    }

    return null;
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final bool isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid || !_isDirty) {
      return;
    }

    final bool saved = await ref
        .read(editProfileProvider.notifier)
        .save(_currentRequest);

    if (!mounted || !saved) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully.')),
    );

    context.go(AppRoutes.profile);
  }

  Future<bool> _confirmDiscardChanges() async {
    final bool? discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your unsaved profile changes will be lost.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Editing'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    return discard == true;
  }

  Future<void> _requestExit({required bool isSaving}) async {
    if (isSaving) {
      return;
    }

    if (!_isDirty) {
      if (mounted) {
        context.go(AppRoutes.profile);
      }
      return;
    }

    final bool discard = await _confirmDiscardChanges();

    if (!mounted || !discard) {
      return;
    }

    context.go(AppRoutes.profile);
  }

  @override
  void dispose() {
    _fullNameController
      ..removeListener(_onFormChanged)
      ..dispose();
    _usernameController
      ..removeListener(_onFormChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<DarraProfileSummary> profileAsync = ref.watch(
      profileProvider,
    );

    return profileAsync.when(
      loading: () => const _EditProfileLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        final DarraProfileFailure failure = error is DarraProfileFailure
            ? error
            : DarraProfileFailure.unknown();

        return _EditProfileLoadFailure(
          failure: failure,
          onRetry: failure.canRetry
              ? () {
                  ref.read(profileProvider.notifier).refresh();
                }
              : null,
        );
      },
      data: (DarraProfileSummary profile) {
        if (!profile.permissions.canEditProfile) {
          return const _EditProfileForbiddenView();
        }

        _initializeFromProfile(profile);

        final AsyncValue<void> saveState = ref.watch(editProfileProvider);
        final bool isSaving = saveState.isLoading;

        final EditProfileFailure? saveFailure = saveState.hasError
            ? _asEditFailure(saveState.error)
            : null;

        return PopScope(
          canPop: !_isDirty && !isSaving,
          onPopInvokedWithResult: (bool didPop, Object? result) async {
            if (didPop || isSaving || !_isDirty) {
              return;
            }

            await _requestExit(isSaving: isSaving);
          },
          child: Form(
            key: _formKey,
            child: ListView(
              key: const Key('edit-profile-content'),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: <Widget>[
                _IdentityPreview(
                  fullName: _fullNameController.text,
                  username: _usernameController.text,
                ),
                const SizedBox(height: 28),
                TextFormField(
                  key: const Key('edit-profile-full-name-field'),
                  controller: _fullNameController,
                  enabled: !isSaving,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.name],
                  validator: _validateFullName,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'Enter your full name',
                    helperText: 'Shown across your DARRA account.',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const Key('edit-profile-username-field'),
                  controller: _usernameController,
                  enabled: !isSaving,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.none,
                  textInputAction: TextInputAction.done,
                  validator: _validateUsername,
                  onFieldSubmitted: (_) {
                    if (_isDirty && !isSaving) {
                      _save();
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'username',
                    helperText:
                        '3–30 characters. Letters, numbers, periods, and underscores.',
                    prefixText: '@',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                _AccountIdentifierNotice(),
                if (saveFailure != null) ...<Widget>[
                  const SizedBox(height: 18),
                  _SaveFailureMessage(failure: saveFailure),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    key: const Key('edit-profile-save-button'),
                    onPressed: !_isDirty || isSaving ? null : _save,
                    child: isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.3,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save Changes'),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  key: const Key('edit-profile-cancel-button'),
                  onPressed: isSaving
                      ? null
                      : () {
                          _requestExit(isSaving: isSaving);
                        },
                  child: const Text('Cancel'),
                ),
                const SizedBox(height: 20),
                Text(
                  'Training mode — profile changes are simulated and do not update a real account.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  EditProfileFailure _asEditFailure(Object? error) {
    if (error is EditProfileFailure) {
      return error;
    }

    return EditProfileFailure.unknown();
  }
}

class _IdentityPreview extends StatelessWidget {
  const _IdentityPreview({required this.fullName, required this.username});

  final String fullName;
  final String username;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String normalizedName = fullName.trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );

    final List<String> nameParts = normalizedName
        .split(RegExp(r'\s+'))
        .where((String value) => value.isNotEmpty)
        .toList(growable: false);

    final String initials = switch (nameParts.length) {
      0 => '?',
      1 =>
        nameParts.first.length == 1
            ? nameParts.first.toUpperCase()
            : nameParts.first.substring(0, 2).toUpperCase(),
      _ => '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase(),
    };

    String normalizedUsername = username.trim();

    if (normalizedUsername.startsWith('@')) {
      normalizedUsername = normalizedUsername.substring(1);
    }

    return Column(
      children: <Widget>[
        Container(
          key: const Key('edit-profile-avatar-preview'),
          width: 92,
          height: 92,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primaryContainer.withValues(alpha: 0.14),
            border: Border.all(
              color: colors.primary.withValues(alpha: 0.18),
              width: 3,
            ),
          ),
          child: Text(
            initials,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          normalizedName.isEmpty ? 'Your Name' : normalizedName,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          normalizedUsername.isEmpty ? '@username' : '@$normalizedUsername',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _AccountIdentifierNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Email and mobile number are sign-in identifiers and are not editable in this training version.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveFailureMessage extends StatelessWidget {
  const _SaveFailureMessage({required this.failure});

  final EditProfileFailure failure;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.errorContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Icon(Icons.error_outline_rounded, color: colors.error),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  failure.message,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileLoadingView extends StatelessWidget {
  const _EditProfileLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      key: const Key('edit-profile-loading'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: <Widget>[
        Center(
          child: Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surfaceContainerHighest,
            ),
          ),
        ),
        const SizedBox(height: 28),
        for (int index = 0; index < 2; index++) ...<Widget>[
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class _EditProfileLoadFailure extends StatelessWidget {
  const _EditProfileLoadFailure({required this.failure, required this.onRetry});

  final DarraProfileFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool authenticationRequired =
        failure.type == DarraProfileFailureType.authenticationRequired;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              authenticationRequired
                  ? Icons.lock_clock_outlined
                  : Icons.manage_accounts_outlined,
              size: 52,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              authenticationRequired
                  ? 'Session Required'
                  : 'Could Not Load Profile',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            if (authenticationRequired)
              FilledButton(
                onPressed: () {
                  context.go(AppRoutes.login);
                },
                child: const Text('Sign In'),
              )
            else if (onRetry != null)
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              )
            else
              OutlinedButton(
                onPressed: () {
                  context.go(AppRoutes.profile);
                },
                child: const Text('Back to Profile'),
              ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileForbiddenView extends StatelessWidget {
  const _EditProfileForbiddenView();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.lock_outline_rounded,
              size: 52,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Profile Editing Unavailable',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'You are not allowed to edit this profile.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton(
              onPressed: () {
                context.go(AppRoutes.profile);
              },
              child: const Text('Back to Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
