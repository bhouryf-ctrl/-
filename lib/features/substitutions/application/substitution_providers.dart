import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../data/substitutions_repository.dart';
import '../domain/substitution.dart';

final substitutionsRepositoryProvider = Provider<SubstitutionsRepository>(
  (ref) => Env.isSupabaseConfigured
      ? SupabaseSubstitutionsRepository(Supabase.instance.client)
      : const UnavailableSubstitutionsRepository(),
);

/// Propositions d'une liste, en temps réel.
final listSubstitutionsProvider = StreamProvider.family<List<Substitution>, String>(
  (ref, listId) => ref.watch(substitutionsRepositoryProvider).watchForList(listId),
);

/// Dernière proposition par article.
final latestSubstitutionsProvider = Provider.family<Map<String, Substitution>, String>(
  (ref, listId) => latestByItem(ref.watch(listSubstitutionsProvider(listId)).value ?? const []),
);
