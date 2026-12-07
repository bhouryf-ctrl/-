import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../lists/domain/models.dart';

enum LookupFailureKind {
  /// Rien trouvé (code-barres inconnu, page sans produit, photo illisible).
  notFound,

  /// Lien refusé ou page illisible.
  badLink,

  /// Fonction absente ou serveur non configuré.
  unavailable,
  unknown,
}

class LookupFailure implements Exception {
  const LookupFailure(this.kind);
  final LookupFailureKind kind;

  static LookupFailure fromCode(String? code) => LookupFailure(switch (code) {
        'not_found' => LookupFailureKind.notFound,
        'bad_url' || 'url_not_allowed' || 'page_unreachable' || 'page_not_html' => LookupFailureKind.badLink,
        'photo_unavailable' || 'server_not_configured' => LookupFailureKind.unavailable,
        _ => LookupFailureKind.unknown,
      });

  @override
  String toString() => 'LookupFailure($kind)';
}

/// Ce que l'utilisateur a donné pour chercher un produit (F04, F05).
sealed class LookupQuery {
  const LookupQuery();
}

class NameQuery extends LookupQuery {
  const NameQuery(this.text);
  final String text;
}

class LinkQuery extends LookupQuery {
  const LinkQuery(this.url);
  final String url;
}

class PhotoQuery extends LookupQuery {
  const PhotoQuery(this.bytes);
  final Uint8List bytes;
}

/// Appels à l'Edge Function `lookup-product` : aucune clé externe dans l'application.
abstract interface class ProductLookupRepository {
  /// Fiche d'un code-barres (cache `products`, sinon Open Food Facts).
  Future<ProductDetails> byBarcode(String barcode);

  /// Jusqu'à trois propositions ; `exclude` contient celles déjà refusées.
  Future<List<ProductDetails>> propose(LookupQuery query, {List<ProductDetails> exclude = const []});

  /// Enregistre la proposition choisie et la renvoie avec son id.
  Future<ProductDetails> save(ProductDetails proposal);
}

class SupabaseProductLookupRepository implements ProductLookupRepository {
  SupabaseProductLookupRepository(this._db);
  final SupabaseClient _db;
  static const _function = 'lookup-product';

  Future<dynamic> _call(Map<String, dynamic> body) async {
    try {
      final res = await _db.functions.invoke(_function, body: body);
      return res.data;
    } on FunctionException catch (e) {
      final details = e.details;
      final code = details is Map ? details['error'] as String? : null;
      if (code == null && e.status == 404) throw const LookupFailure(LookupFailureKind.unavailable);
      throw LookupFailure.fromCode(code);
    }
  }

  List<ProductDetails> _products(dynamic data) {
    final list = data is Map ? data['products'] : null;
    if (list is! List) return const [];
    return [for (final p in list.whereType<Map>()) ProductDetails.fromRow(p.cast<String, dynamic>())];
  }

  @override
  Future<ProductDetails> byBarcode(String barcode) async {
    final products = _products(await _call({'mode': 'barcode', 'barcode': barcode}));
    if (products.isEmpty) throw const LookupFailure(LookupFailureKind.notFound);
    return products.first;
  }

  @override
  Future<List<ProductDetails>> propose(LookupQuery query, {List<ProductDetails> exclude = const []}) async {
    final body = switch (query) {
      NameQuery(:final text) => {'mode': 'name', 'query': text},
      LinkQuery(:final url) => {'mode': 'url', 'url': url},
      PhotoQuery(:final bytes) => {'mode': 'photo', 'image': base64Encode(bytes), 'media_type': 'image/jpeg'},
    };
    return _products(await _call({...body, 'exclude': [for (final p in exclude) p.describe()]}));
  }

  @override
  Future<ProductDetails> save(ProductDetails proposal) async {
    final data = await _call({'mode': 'save', 'product': proposal.toJson()});
    final row = data is Map ? data['product'] : null;
    if (row is! Map) throw const LookupFailure(LookupFailureKind.unknown);
    return ProductDetails.fromRow(row.cast<String, dynamic>());
  }
}

/// Sans Supabase configuré : la recherche n'est pas disponible.
class UnavailableProductLookupRepository implements ProductLookupRepository {
  const UnavailableProductLookupRepository();
  static const _failure = LookupFailure(LookupFailureKind.unavailable);

  @override
  Future<ProductDetails> byBarcode(String barcode) => Future.error(_failure);

  @override
  Future<List<ProductDetails>> propose(LookupQuery query, {List<ProductDetails> exclude = const []}) =>
      Future.error(_failure);

  @override
  Future<ProductDetails> save(ProductDetails proposal) => Future.error(_failure);
}
