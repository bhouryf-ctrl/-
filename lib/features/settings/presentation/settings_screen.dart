import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../auth/application/auth_providers.dart';
import '../../voice/application/voice_providers.dart';
import '../../voice/data/voice_repository.dart';

/// Réglages : compte pour l'instant ; foyer, notifications, export et
/// suppression arrivent en phase 7.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final user = ref.watch(authStateProvider).value;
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
            onTap: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}
