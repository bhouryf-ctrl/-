import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/auth_providers.dart';
import 'sign_in_screen.dart' show minPasswordLength;

/// Nouveau mot de passe, après le lien « نسيت كلمة السر؟ » reçu par e-mail.
class NewPasswordScreen extends ConsumerStatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  ConsumerState<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends ConsumerState<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _show = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).updatePassword(_password.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.newPasswordSaved)));
      context.go(Routes.lists);
    } catch (_) {
      if (mounted) setState(() => _error = t.authErrorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.newPasswordTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.newPasswordBody, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 20),
                TextFormField(
                  key: const Key('newPassword'),
                  controller: _password,
                  obscureText: !_show,
                  autofocus: true,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: t.passwordLabel,
                    errorText: _error,
                    suffixIcon: IconButton(
                      tooltip: _show ? t.hidePassword : t.showPassword,
                      icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _show = !_show),
                    ),
                  ),
                  validator: (v) =>
                      (v?.length ?? 0) >= minPasswordLength ? null : t.passwordTooShort(minPasswordLength),
                  onFieldSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('saveNewPassword'),
                  onPressed: _busy ? null : _save,
                  child: Text(t.newPasswordSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ouvre l'écran du nouveau mot de passe quand on revient par le lien reçu.
class PasswordRecoveryListener extends ConsumerStatefulWidget {
  const PasswordRecoveryListener({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PasswordRecoveryListener> createState() => _PasswordRecoveryListenerState();
}

class _PasswordRecoveryListenerState extends ConsumerState<PasswordRecoveryListener> {
  StreamSubscription<void>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = ref
        .read(authRepositoryProvider)
        .passwordRecovery()
        .listen((_) => ref.read(routerProvider).go(Routes.newPassword));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
