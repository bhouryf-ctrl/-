import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../data/product_lookup_repository.dart';
import '../presentation/barcode_scan_page.dart';

final productLookupRepositoryProvider = Provider<ProductLookupRepository>(
  (ref) => Env.isSupabaseConfigured
      ? SupabaseProductLookupRepository(Supabase.instance.client)
      : const UnavailableProductLookupRepository(),
);

/// Ouvre la caméra et renvoie le code-barres lu (remplaçable dans les tests).
typedef BarcodeScanner = Future<String?> Function(BuildContext context);

final barcodeScannerProvider = Provider<BarcodeScanner>(
  (ref) => (context) => Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const BarcodeScanPage()),
      ),
);
