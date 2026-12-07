import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../data/product_lookup_repository.dart';

final productLookupRepositoryProvider = Provider<ProductLookupRepository>(
  (ref) => Env.isSupabaseConfigured
      ? SupabaseProductLookupRepository(Supabase.instance.client)
      : const UnavailableProductLookupRepository(),
);
