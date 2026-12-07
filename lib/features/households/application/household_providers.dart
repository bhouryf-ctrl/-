import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/application/auth_providers.dart';
import '../data/household_repository.dart';

final householdRepositoryProvider = Provider<HouseholdRepository>(
  (ref) => SupabaseHouseholdRepository(Supabase.instance.client),
);

/// Foyer de l'utilisateur connecté (null : pas encore de foyer).
/// À invalider après création ou acceptation d'une invitation.
final householdIdProvider = FutureProvider<String?>((ref) async {
  final user = ref.watch(authStateProvider).value ??
      ref.read(authRepositoryProvider).currentUser;
  if (user == null) return null;
  return ref.watch(householdRepositoryProvider).myHouseholdId();
});

/// Liens entrants (`tn.alqadhiya.app://join?code=…`), surchargeable en test.
final incomingLinksProvider = Provider<Stream<Uri>>((ref) => AppLinks().uriLinkStream);

/// Code d'invitation reçu par lien ou QR, en attente d'acceptation.
class PendingInviteCode extends Notifier<String?> {
  @override
  String? build() {
    final sub = ref.watch(incomingLinksProvider).listen((uri) {
      final code = uri.host == 'join' ? parseInvitationCode(uri.toString()) : null;
      if (code != null) state = code;
    });
    ref.onDispose(sub.cancel);
    return null;
  }

  void clear() => state = null;
}

final pendingInviteCodeProvider =
    NotifierProvider<PendingInviteCode, String?>(PendingInviteCode.new);

/// Délai de réponse aux remplacements du foyer (F09).
final substitutionDelayProvider = FutureProvider<int>((ref) async {
  final householdId = await ref.watch(householdIdProvider.future);
  if (householdId == null) return defaultSubstitutionDelay;
  return ref.watch(householdRepositoryProvider).substitutionDelay(householdId);
});
