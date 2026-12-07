import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../households/application/household_providers.dart';
import '../data/account_repository.dart';

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => SupabaseAccountRepository(Supabase.instance.client),
);

final exportSharerProvider = Provider<ExportSharer>((ref) => const FileExportSharer());

final displayNameProvider = FutureProvider<String?>((ref) => ref.watch(accountRepositoryProvider).displayName());

final householdNameProvider = FutureProvider<String?>((ref) async {
  final id = await ref.watch(householdIdProvider.future);
  return id == null ? null : ref.watch(accountRepositoryProvider).householdName(id);
});

final membersProvider = FutureProvider<List<Member>>((ref) async {
  final id = await ref.watch(householdIdProvider.future);
  return id == null ? const [] : ref.watch(accountRepositoryProvider).members(id);
});
