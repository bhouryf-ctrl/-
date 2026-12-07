import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/locale/app_language.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/offline_banner.dart';
import 'features/auth/presentation/new_password_screen.dart';
import 'features/notifications/presentation/push_listener.dart';
import 'l10n/gen/app_localizations.dart';

/// Langue par défaut : tunisien, alphabet arabe. Français et anglais se choisissent dans les réglages.
const appLocale = Locale('ar', 'TN');

class AlQadhiyaApp extends ConsumerWidget {
  const AlQadhiyaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      locale: ref.watch(appLanguageProvider).locale,
      supportedLocales: [for (final l in AppLanguage.values) l.locale],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => PasswordRecoveryListener(
        child: PushListener(child: OfflineBanner(child: child ?? const SizedBox.shrink())),
      ),
    );
  }
}
