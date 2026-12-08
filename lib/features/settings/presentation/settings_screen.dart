import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../account/application/account_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../households/application/household_providers.dart';
import '../../households/data/household_repository.dart';
import '../../lists/application/lists_providers.dart';
import '../../notifications/application/push_providers.dart';
import '../../notifications/data/push_service.dart';
import '../../shopping/application/shopping_providers.dart';

/// Réglages : compte, foyer, notifications, sons, export et suppression des données.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  AppLocalizations get t => AppLocalizations.of(context);

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _guard(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) _say(t.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askText({required String title, required String? initial, required String fieldKey}) =>
      showDialog<String>(
        context: context,
        builder: (_) => _TextDialog(title: title, initial: initial ?? '', fieldKey: fieldKey),
      );

  Future<void> _editName() async {
    final name = await _askText(
      title: t.displayNameLabel,
      initial: ref.read(displayNameProvider).value,
      fieldKey: 'displayNameField',
    );
    if (name == null) return;
    await _guard(() async {
      await ref.read(accountRepositoryProvider).setDisplayName(name);
      ref.invalidate(displayNameProvider);
      ref.invalidate(membersProvider);
    });
  }

  Future<void> _renameHousehold() async {
    final name = await _askText(
      title: t.householdNameLabel,
      initial: ref.read(householdNameProvider).value,
      fieldKey: 'householdNameField',
    );
    final householdId = ref.read(householdIdProvider).value;
    if (name == null || householdId == null) return;
    await _guard(() async {
      await ref.read(accountRepositoryProvider).renameHousehold(householdId, name);
      ref.invalidate(householdNameProvider);
    });
  }

  String _languageName(AppLanguage? language) => switch (language) {
    null => t.languageSystem,
    AppLanguage.tunisian => t.languageTunisian,
    AppLanguage.french => t.languageFrench,
    AppLanguage.english => t.languageEnglish,
  };

  Future<void> _chooseLanguage() async {
    final current = ref.read(appLanguageProvider);
    final picked = await showDialog<(AppLanguage?,)>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(t.languageSetting),
        children: [
          for (final option in <AppLanguage?>[null, ...AppLanguage.values])
            ListTile(
              key: Key('language_${option?.name ?? 'system'}'),
              title: Text(_languageName(option)),
              trailing: option == current ? const Icon(Icons.check_rounded) : null,
              onTap: () => Navigator.of(context).pop((option,)),
            ),
        ],
      ),
    );
    if (picked != null) await ref.read(appLanguageProvider.notifier).set(picked.$1);
  }

  Future<void> _setNotifications(bool on) async {
    await ref.read(notificationsEnabledProvider.notifier).set(on);
    final result = await ref.read(pushRegistrationProvider).sync();
    if (result == PushPermission.denied && mounted) _say(t.notificationsDenied);
  }

  Future<void> _setDelay(int minutes) async {
    final householdId = await ref.read(householdIdProvider.future);
    if (householdId == null) return;
    await ref.read(householdRepositoryProvider).setSubstitutionDelay(householdId, minutes);
    ref.invalidate(substitutionDelayProvider);
  }

  Future<void> _export() async {
    if (!ref.read(onlineProvider)) return _say(t.offlineUnavailable);
    await _guard(() async {
      final json = await ref.read(accountRepositoryProvider).exportJson();
      await ref.read(exportSharerProvider).share(json, subject: t.exportSubject);
    });
  }

  /// Oublie ce téléphone : plus de notifications, plus de données locales.
  Future<void> _leaveDevice() async {
    await ref.read(pushRegistrationProvider).forget();
    await ref.read(listsRepositoryProvider).clearLocal();
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {
      // Compte déjà supprimé sur le serveur : la session locale part quand même.
    }
  }

  /// Se déconnecter, après confirmation : on prévient s'il reste des changements pas encore envoyés.
  Future<void> _signOut() async {
    final pending = ref.read(syncStateProvider).value?.pending ?? 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.signOutConfirmTitle),
        content: Text(pending > 0 ? t.signOutPendingBody(pending) : t.signOutConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.cancel)),
          FilledButton(
            key: const Key('confirmSignOut'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.signOutConfirm),
          ),
        ],
      ),
    );
    if (ok == true) await _guard(_leaveDevice);
  }

  Future<void> _delete() async {
    if (!ref.read(onlineProvider)) return _say(t.offlineUnavailable);
    final alone = (ref.read(membersProvider).value?.length ?? 1) <= 1;
    final first = await _confirm(
      key: 'deleteConfirm1',
      title: t.deleteConfirmTitle,
      body: alone ? t.deleteConfirmBodyAlone : t.deleteConfirmBodyShared,
      action: t.continueLabel,
    );
    if (first != true) return;
    final second = await _confirm(
      key: 'deleteConfirm2',
      title: t.deleteFinalTitle,
      body: t.deleteFinalBody,
      action: t.deleteFinalConfirm,
    );
    if (second != true) return;
    await _guard(() async {
      await ref.read(accountRepositoryProvider).deleteAccount();
      await _leaveDevice();
    });
  }

  Future<bool?> _confirm({required String key, required String title, required String body, required String action}) =>
      showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.cancel)),
            FilledButton(
              key: Key(key),
              style: FilledButton.styleFrom(backgroundColor: AppColors.coralDark),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(action),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value ?? ref.read(authRepositoryProvider).currentUser;
    final pushAvailable = ref.watch(pushServiceProvider).available;
    final delay = ref.watch(substitutionDelayProvider).value ?? defaultSubstitutionDelay;
    final name = ref.watch(displayNameProvider).value;
    final members = ref.watch(membersProvider).value ?? const [];
    final theme = Theme.of(context);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: AppColors.greenDark)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(t.settingsTitle)),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            if (_busy) const LinearProgressIndicator(),
            section(t.accountSection),
            ListTile(
              key: const Key('displayName'),
              leading: const Icon(Icons.badge_outlined),
              title: Text((name ?? '').isEmpty ? t.displayNameEmpty : name!),
              subtitle: Text(t.displayNameHint),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _editName,
            ),
            if (user?.email != null)
              ListTile(
                leading: const Icon(Icons.alternate_email),
                title: Text(user!.email!, textDirection: TextDirection.ltr),
              ),

            section(t.householdSection),
            ListTile(
              key: const Key('householdName'),
              leading: const Icon(Icons.home_outlined),
              title: Text(ref.watch(householdNameProvider).value ?? ''),
              subtitle: Text(t.householdNameLabel),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _renameHousehold,
            ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: Text(t.householdMembers),
              subtitle: Text(
                [
                  for (final m in members)
                    m.id == user?.id
                        ? t.memberYou((m.name ?? '').isEmpty ? t.memberUnnamed : m.name!)
                        : ((m.name ?? '').isEmpty ? t.memberUnnamed : m.name!),
                ].join(t.listSeparator),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt_1_outlined),
              title: Text(t.inviteTitle),
              onTap: () => context.push(Routes.invite),
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: Text(t.settingsSubstitutionDelay),
              subtitle: Text(t.settingsSubstitutionDelayHint),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SegmentedButton<int>(
                key: const Key('substitutionDelay'),
                segments: [
                  for (final m in substitutionDelays)
                    ButtonSegment(
                      value: m,
                      label: Text(t.delayOption(m), key: Key('delay-$m')),
                    ),
                ],
                selected: {delay},
                showSelectedIcon: false,
                onSelectionChanged: (s) => _setDelay(s.first),
              ),
            ),

            section(t.appSection),
            ListTile(
              key: const Key('languageSetting'),
              leading: const Icon(Icons.translate_rounded),
              title: Text(t.languageSetting),
              subtitle: Text(_languageName(ref.watch(appLanguageProvider))),
              onTap: _chooseLanguage,
            ),
            SwitchListTile(
              key: const Key('notificationsSwitch'),
              secondary: const Icon(Icons.notifications_none_rounded),
              title: Text(t.settingsNotifications),
              subtitle: Text(pushAvailable ? t.settingsNotificationsHint : t.settingsNotificationsUnavailable),
              value: pushAvailable && ref.watch(notificationsEnabledProvider),
              onChanged: pushAvailable ? _setNotifications : null,
            ),
            // Le moteur vocal reste un réglage technique : on garde le choix par défaut, sans l'afficher.
            SwitchListTile(
              key: const Key('soundsSwitch'),
              secondary: const Icon(Icons.volume_up_outlined),
              title: Text(t.soundsSetting),
              subtitle: Text(t.soundsSettingHint),
              value: ref.watch(soundsEnabledProvider),
              onChanged: (on) => ref.read(soundsEnabledProvider.notifier).set(on),
            ),

            section(t.dataSection),
            ListTile(
              key: const Key('exportData'),
              leading: const Icon(Icons.download_outlined),
              title: Text(t.exportData),
              subtitle: Text(t.exportDataHint),
              onTap: _export,
            ),
            ListTile(
              key: const Key('signOut'),
              leading: const Icon(Icons.logout),
              title: Text(t.signOut),
              onTap: _signOut,
            ),
            ListTile(
              key: const Key('deleteAccount'),
              leading: const Icon(Icons.delete_forever_outlined, color: AppColors.coralDark),
              title: Text(t.deleteAccount, style: const TextStyle(color: AppColors.coralDark)),
              subtitle: Text(t.deleteAccountHint),
              onTap: _delete,
            ),
          ],
        ),
      ),
    );
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.title, required this.initial, required this.fieldKey});
  final String title;
  final String initial;
  final String fieldKey;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    void submit() {
      final v = _controller.text.trim();
      if (v.isNotEmpty) Navigator.of(context).pop(v);
    }

    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: Key(widget.fieldKey),
        controller: _controller,
        autofocus: true,
        maxLength: 80,
        onSubmitted: (_) => submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.cancel)),
        FilledButton(key: const Key('textDialogSave'), onPressed: submit, child: Text(t.save)),
      ],
    );
  }
}
