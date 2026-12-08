import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/google_logo.dart';
import '../../../core/widgets/sticker.dart';
import '../../../core/config/env.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/auth_providers.dart';
import '../data/auth_repository.dart';

const minPasswordLength = 6;
final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String _failureText(AppLocalizations t, Object e) {
    if (e is AuthFailure) {
      return switch (e.kind) {
        AuthFailureKind.invalidCredentials => t.authInvalidCredentials,
        AuthFailureKind.notConfigured => t.backendNotConfigured,
        AuthFailureKind.unknown => t.authErrorGeneric,
      };
    }
    return t.authErrorGeneric;
  }

  Future<void> _run(Future<String?> Function(AuthRepository repo) action) async {
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _message = null;
    });
    String? message;
    try {
      message = await action(ref.read(authRepositoryProvider));
    } catch (e) {
      message = _failureText(t, e);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  Future<void> _submitEmail() async {
    if (!_formKey.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final email = _email.text.trim();
    final password = _password.text;
    await _run((repo) async {
      if (!_signUp) {
        await repo.signInWithEmail(email, password);
        return null;
      }
      final result = await repo.signUpWithEmail(email, password);
      return result == SignUpResult.needsEmailConfirmation ? t.checkEmailToConfirm : null;
    });
  }

  /// « نسيت كلمة السر؟ » : envoie le lien à l'adresse saisie.
  Future<void> _forgotPassword() async {
    final t = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _message = t.forgotPasswordNeedEmail);
      return;
    }
    await _run((repo) async {
      await repo.sendPasswordReset(email);
      return t.forgotPasswordSent;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: BrandLogo(size: 150)),
                    Text(
                      t.appTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(color: AppColors.greenDark),
                    ),
                    const SizedBox(height: 4),
                    Text(t.signInTitle, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      t.signInSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      key: const Key('email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(labelText: t.emailLabel),
                      validator: (v) => _emailPattern.hasMatch(v?.trim() ?? '') ? null : t.emailInvalid,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('password'),
                      controller: _password,
                      obscureText: !_showPassword,
                      textDirection: TextDirection.ltr,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: t.passwordLabel,
                        suffixIcon: IconButton(
                          key: const Key('togglePassword'),
                          tooltip: _showPassword ? t.hidePassword : t.showPassword,
                          icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _showPassword = !_showPassword),
                        ),
                      ),
                      validator: (v) =>
                          (v?.length ?? 0) >= minPasswordLength ? null : t.passwordTooShort(minPasswordLength),
                      onFieldSubmitted: (_) => _submitEmail(),
                    ),
                    if (!_signUp)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          key: const Key('forgotPassword'),
                          onPressed: _busy ? null : _forgotPassword,
                          child: Text(t.forgotPassword),
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton(
                      key: const Key('submit'),
                      onPressed: _busy ? null : _submitEmail,
                      child: Text(_signUp ? t.signUpButton : t.signInButton),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _signUp = !_signUp;
                              _message = null;
                            }),
                      child: Text(_signUp ? t.switchToSignIn : t.switchToSignUp),
                    ),
                    if (_message != null) ...[
                      const SizedBox(height: 8),
                      StickerBox(
                        color: AppColors.greenTint,
                        shadow: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Text(
                          _message!,
                          key: const Key('authMessage'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(t.orDivider)),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Apple demande un compte Apple Developer : bouton masqué tant qu'il n'est pas configuré.
                    if (Env.appleSignInEnabled) ...[
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _run((r) async {
                                await r.signInWithApple();
                                return null;
                              }),
                        icon: const Icon(Icons.apple),
                        label: Text(t.continueWithApple),
                      ),
                      const SizedBox(height: 12),
                    ],
                    OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _run((r) async {
                              await r.signInWithGoogle();
                              return null;
                            }),
                      icon: const GoogleLogo(),
                      label: Text(t.continueWithGoogle),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
