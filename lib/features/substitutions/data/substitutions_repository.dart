import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/substitution.dart';

enum SubstitutionFailureKind { alreadyPending, alreadyDecided, unknown }

class SubstitutionFailure implements Exception {
  const SubstitutionFailure(this.kind);
  final SubstitutionFailureKind kind;
}

/// Ce que l'acheteur propose à la place d'un article.
class SubstitutionProposal {
  const SubstitutionProposal({required this.itemId, required this.label, this.productId, this.brand, this.photo});
  final String itemId;
  final String label;
  final String? productId;
  final String? brand;
  final String? photo;
}

abstract interface class SubstitutionsRepository {
  Stream<List<Substitution>> watchForList(String listId);
  Future<void> propose(SubstitutionProposal p);

  /// Réponse du demandeur ; [SubstitutionFailureKind.alreadyDecided] si la règle est passée avant.
  Future<void> decide(String substitutionId, {required bool accept});
}

class SupabaseSubstitutionsRepository implements SubstitutionsRepository {
  SupabaseSubstitutionsRepository(this._db);
  final SupabaseClient _db;

  @override
  Stream<List<Substitution>> watchForList(String listId) => _db
      .from('substitutions')
      .stream(primaryKey: ['id'])
      .eq('list_id', listId)
      .map((rows) => rows.map(Substitution.fromRow).toList());

  @override
  Future<void> propose(SubstitutionProposal p) async {
    try {
      // Statut, auteur, liste et échéance sont fixés par le serveur.
      await _db.from('substitutions').insert({
        'item_id': p.itemId,
        'proposed_label': p.label.trim(),
        'proposed_product_id': p.productId,
        'proposed_brand': p.brand,
        'photo_url': p.photo,
      });
    } on PostgrestException catch (e) {
      throw SubstitutionFailure(
          e.code == '23505' ? SubstitutionFailureKind.alreadyPending : SubstitutionFailureKind.unknown);
    }
  }

  @override
  Future<void> decide(String substitutionId, {required bool accept}) async {
    try {
      await _db.rpc('decide_substitution', params: {'p_id': substitutionId, 'p_accept': accept});
    } on PostgrestException catch (e) {
      throw SubstitutionFailure(e.message == 'substitution_already_decided'
          ? SubstitutionFailureKind.alreadyDecided
          : SubstitutionFailureKind.unknown);
    }
  }
}

/// Sans Supabase configuré.
class UnavailableSubstitutionsRepository implements SubstitutionsRepository {
  const UnavailableSubstitutionsRepository();
  @override
  Stream<List<Substitution>> watchForList(String listId) => Stream.value(const []);
  @override
  Future<void> propose(SubstitutionProposal p) async =>
      throw const SubstitutionFailure(SubstitutionFailureKind.unknown);
  @override
  Future<void> decide(String substitutionId, {required bool accept}) async =>
      throw const SubstitutionFailure(SubstitutionFailureKind.unknown);
}
