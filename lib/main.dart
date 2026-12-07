import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/locale/app_language.dart';
import 'features/notifications/application/push_providers.dart';
import 'features/notifications/data/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Env.isSupabaseConfigured) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
  }
  final push = await FirebasePushService.init();
  final language = await loadAppLanguage();
  runApp(ProviderScope(
    overrides: [
      if (push != null) pushServiceProvider.overrideWithValue(push),
      initialAppLanguageProvider.overrideWithValue(language),
    ],
    child: const AlQadhiyaApp(),
  ));
}
