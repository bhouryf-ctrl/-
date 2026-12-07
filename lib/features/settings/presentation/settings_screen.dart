import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../auth/application/auth_providers.dart';
import '../../households/application/household_providers.dart';
import '../../households/data/household_repository.dart';
import '../../notifications/application/push_providers.dart';
import '../../notifications/data/push_service.dart';
import '../../voice/application/voice_providers.dart';
import '../../voice/data/voice_repository.dart';

/// Réglages : compte, notifications, délai des remplacements, moteur vocal.
/// Export et suppression du compte arrivent en phase 7.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final user = ref.watch(authStateProvider).value;
    final pushAvailable = ref.watch(pushServiceProvider).available;
    final delay = ref.watch(substitutionDelayProvider).value ?? defaultSubstitutionDelay;

    Future<void> setNotifications(bool on) async {
      await ref.read(notificationsEnabledProvider.notifier).set(on);
      final result = await ref.read(pushRegistrationProvider).sync();
      if (result == PushPermission.denied && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.notificationsDenied)));
      }
    }

    Future<void> setDelay(int minutes) async {
      final householdId = await ref.read(householdIdProvider.future);
      if (householdId == null) return;
      await ref.read(householdRepositoryProvider).setSubstitutionDelay(householdId, minutes);
      ref.invalidate(substitutionDelayProvider);
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            title: Text(t.accountSection),
            subtitle: user?.email == null
                ? null
                : Text(user!.email!, textDirection: TextDirection.ltr),
          ),
          ListTile(
            leading: const Icon(Icons.person_add_alt_1_outlined),
            title: Text(t.inviteTitle),
            onTap: () => context.push(Routes.invite),
          ),
          SwitchListTile(
            key: const Key('notificationsSwitch'),
            secondary: const Icon(Icons.notifications_none_rounded),
            title: Text(t.settingsNotifications),
            subtitle: Text(pushAvailable ? t.settingsNotificationsHint : t.settingsNotificationsUnavailable),
            value: pushAvailable && ref.watch(notificationsEnabledProvider),
            onChanged: pushAvailable ? setNotifications : null,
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
                  ButtonSegment(value: m, label: Text(t.delayOption(m), key: Key('delay-$m'))),
              ],
              selected: {delay},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setDelay(s.first),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.mic_none),
            title: Text(t.settingsVoiceEngine),
            subtitle: Text(t.settingsVoiceEngineHint),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<VoiceEngine>(
              key: const Key('voiceEngine'),
              segments: [
                ButtonSegment(value: VoiceEngine.google, label: Text(t.engineGoogle)),
                ButtonSegment(value: VoiceEngine.openai, label: Text(t.engineOpenai)),
              ],
              selected: {ref.watch(voiceEngineProvider)},
              showSelectedIcon: false,
              onSelectionChanged: (s) => ref.read(voiceEngineProvider.notifier).set(s.first),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(t.signOut),
            onTap: () async {
              await ref.read(pushRegistrationProvider).forget();
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
    );
  }
}
