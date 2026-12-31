import 'package:flutter/material.dart';

import '../model/user_account.dart';
import '../service/auth_service.dart';
import '../theme/app_theme.dart';
import '../widget/civquiz_logo.dart';
import '../widget/tricolor_accent_bar.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.authService,
    required this.onAuthenticated,
  });

  final AuthService authService;
  final ValueChanged<UserAccount> onAuthenticated;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _switchMode(bool registerMode) {
    if (_isRegisterMode == registerMode) return;
    setState(() {
      _isRegisterMode = registerMode;
      _errorMessage = null;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSubmitting = true);
    final AuthResult result;
    if (_isRegisterMode) {
      result = await widget.authService.register(
        displayName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      result = await widget.authService.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.isSuccess) {
      widget.onAuthenticated(result.user!);
    } else {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  Future<void> _continueAsGuest() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final guest = await widget.authService.continueAsGuest();
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    widget.onAuthenticated(guest);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TricolorAccentBar(
              height: 4,
              borderRadius: BorderRadius.zero,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: CivQuizLogo(
                            size: 68,
                            onDarkBackground: isDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _isRegisterMode ? 'Create account' : 'Welcome back',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isRegisterMode
                              ? 'Register a private local account on this device.'
                              : 'Sign in locally or continue as a guest.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 22),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: false,
                              icon: Icon(Icons.login_rounded),
                              label: Text('Sign in'),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              icon: Icon(Icons.person_add_alt_1_rounded),
                              label: Text('Register'),
                            ),
                          ],
                          selected: {_isRegisterMode},
                          onSelectionChanged: _isSubmitting
                              ? null
                              : (selection) => _switchMode(selection.first),
                        ),
                        const SizedBox(height: 20),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              const TricolorAccentBar(
                                height: 4,
                                borderRadius: BorderRadius.zero,
                              ),
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (_errorMessage != null) ...[
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: colors.errorContainer,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.error_outline_rounded,
                                                size: 20,
                                                color: colors.onErrorContainer,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  _errorMessage!,
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    color:
                                                        colors.onErrorContainer,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                      ],
                                      if (_isRegisterMode) ...[
                                        TextFormField(
                                          controller: _nameController,
                                          enabled: !_isSubmitting,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          textInputAction: TextInputAction.next,
                                          autofillHints: const [
                                            AutofillHints.name,
                                          ],
                                          decoration: _inputDecoration(
                                            context: context,
                                            label: 'Full name',
                                            icon: Icons.badge_outlined,
                                          ),
                                          validator: (value) {
                                            if ((value ?? '').trim().length <
                                                2) {
                                              return 'Enter at least 2 characters.';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 14),
                                      ],
                                      TextFormField(
                                        controller: _emailController,
                                        enabled: !_isSubmitting,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.email,
                                        ],
                                        decoration: _inputDecoration(
                                          context: context,
                                          label: 'Email address',
                                          icon: Icons.email_outlined,
                                        ),
                                        validator: (value) {
                                          final trimmed = (value ?? '').trim();
                                          if (!_emailPattern
                                              .hasMatch(trimmed)) {
                                            return 'Enter a valid email address.';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 14),
                                      TextFormField(
                                        controller: _passwordController,
                                        enabled: !_isSubmitting,
                                        obscureText: _obscurePassword,
                                        textInputAction: _isRegisterMode
                                            ? TextInputAction.next
                                            : TextInputAction.done,
                                        autofillHints: [
                                          _isRegisterMode
                                              ? AutofillHints.newPassword
                                              : AutofillHints.password,
                                        ],
                                        onFieldSubmitted: (_) {
                                          if (!_isRegisterMode) _submit();
                                        },
                                        decoration: _inputDecoration(
                                          context: context,
                                          label: 'Password',
                                          icon: Icons.lock_outline_rounded,
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
                                            tooltip: _obscurePassword
                                                ? 'Show password'
                                                : 'Hide password',
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                      .visibility_off_outlined,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          final text = value ?? '';
                                          if (_isRegisterMode &&
                                              text.length < 6) {
                                            return 'Use at least 6 characters.';
                                          }
                                          if (!_isRegisterMode &&
                                              text.isEmpty) {
                                            return 'Enter your password.';
                                          }
                                          return null;
                                        },
                                      ),
                                      if (_isRegisterMode) ...[
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          controller:
                                              _confirmPasswordController,
                                          enabled: !_isSubmitting,
                                          obscureText: _obscureConfirmPassword,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) => _submit(),
                                          decoration: _inputDecoration(
                                            context: context,
                                            label: 'Confirm password',
                                            icon: Icons.verified_user_outlined,
                                            suffixIcon: IconButton(
                                              onPressed: () => setState(
                                                () => _obscureConfirmPassword =
                                                    !_obscureConfirmPassword,
                                              ),
                                              tooltip: _obscureConfirmPassword
                                                  ? 'Show password'
                                                  : 'Hide password',
                                              icon: Icon(
                                                _obscureConfirmPassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                        .visibility_off_outlined,
                                              ),
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value !=
                                                _passwordController.text) {
                                              return 'Passwords do not match.';
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                      const SizedBox(height: 20),
                                      FilledButton(
                                        onPressed:
                                            _isSubmitting ? null : _submit,
                                        child: _isSubmitting
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.5,
                                                  color: AppColors.navy,
                                                ),
                                              )
                                            : Text(
                                                _isRegisterMode
                                                    ? 'Create account'
                                                    : 'Sign in',
                                              ),
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: [
                                          const Expanded(child: Divider()),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            child: Text(
                                              'OR',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const Expanded(child: Divider()),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      OutlinedButton.icon(
                                        onPressed: _isSubmitting
                                            ? null
                                            : _continueAsGuest,
                                        icon: const Icon(
                                          Icons.person_outline_rounded,
                                        ),
                                        label: const Text('Continue as guest'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              size: 16,
                              color: colors.tertiary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Stored offline with salted PBKDF2-SHA256 hashing',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required BuildContext context,
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    final colors = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.primary, width: 1.6),
      ),
    );
  }
}
