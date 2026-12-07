import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sticker.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/household_providers.dart';
import '../data/household_repository.dart';

final _invitationProvider = FutureProvider.autoDispose<Invitation>(
  (ref) => ref.watch(householdRepositoryProvider).createInvitation(),
);

/// QR code et lien d'invitation du conjoint (F01).
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.inviteTitle)),
      body: AsyncView(
        value: ref.watch(_invitationProvider),
        onRetry: () => ref.invalidate(_invitationProvider),
        data: (inv) {
          final date = DateFormat.MMMd(Localizations.localeOf(context).languageCode).format(inv.expiresAt.toLocal());
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(t.inviteExplanation(date), textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 24),
              Center(
                child: StickerBox(
                  color: Colors.white,
                  padding: const EdgeInsets.all(18),
                  child: QrImageView(
                    data: inv.link.toString(),
                    size: 230,
                    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.circle, color: AppColors.ink),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.circle,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SelectableText(
                inv.code,
                key: const Key('inviteCodeText'),
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: 6, color: AppColors.greenDark),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () =>
                    SharePlus.instance.share(ShareParams(text: t.inviteShareMessage(inv.code, inv.link.toString()))),
                icon: const Icon(Icons.share),
                label: Text(t.inviteShareButton),
              ),
            ],
          );
        },
      ),
    );
  }
}
