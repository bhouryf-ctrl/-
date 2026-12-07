import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/widgets/sticker.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/household_providers.dart';
import '../data/household_repository.dart';
import 'household_texts.dart';

/// Créer un foyer ou en rejoindre un par code, lien ou QR code (F01).
class HouseholdScreen extends ConsumerStatefulWidget {
  const HouseholdScreen({super.key});

  @override
  ConsumerState<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends ConsumerState<HouseholdScreen> {
  final _nameForm = GlobalKey<FormState>();
  final _codeForm = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final pending = ref.read(pendingInviteCodeProvider);
    if (pending != null) _code.text = pending;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(HouseholdRepository repo) action) async {
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(ref.read(householdRepositoryProvider));
      ref.read(pendingInviteCodeProvider.notifier).clear();
      ref.invalidate(householdIdProvider); // le routeur passe aux listes
    } catch (e) {
      if (mounted) setState(() => _error = householdFailureText(t, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _create() {
    if (!_nameForm.currentState!.validate()) return;
    _run((r) => r.createHousehold(_name.text.trim()));
  }

  void _join() {
    if (!_codeForm.currentState!.validate()) return;
    _run((r) => r.acceptInvitation(parseInvitationCode(_code.text)!));
  }

  Future<void> _scan() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _QrScanPage()),
    );
    if (code == null) return;
    _code.text = code;
    _join();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.listen(pendingInviteCodeProvider, (_, code) {
      if (code != null) _code.text = code;
    });

    return Scaffold(
      appBar: AppBar(title: Text(t.householdTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Center(child: BrandLogo(size: 120)),
            Text(t.householdIntro, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, key: const Key('householdError'), textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            Form(
              key: _codeForm,
              child: StickerBox(
                padding: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(t.joinHouseholdTitle, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('inviteCode'),
                      controller: _code,
                      textDirection: TextDirection.ltr,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(labelText: t.inviteCodeLabel),
                      validator: (v) => parseInvitationCode(v ?? '') == null ? t.inviteCodeInvalid : null,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      key: const Key('joinButton'),
                      onPressed: _busy ? null : _join,
                      child: Text(t.joinHouseholdButton),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _scan,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(t.scanQrButton),
                    ),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Form(
              key: _nameForm,
              child: StickerBox(
                padding: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(t.createHouseholdTitle, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('householdName'),
                      controller: _name,
                      decoration: InputDecoration(labelText: t.householdNameLabel, hintText: t.householdNameHint),
                      validator: (v) => (v ?? '').trim().isEmpty ? t.fieldRequired : null,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      key: const Key('createHousehold'),
                      onPressed: _busy ? null : _create,
                      child: Text(t.createHouseholdButton),
                    ),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QrScanPage extends StatefulWidget {
  const _QrScanPage();

  @override
  State<_QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<_QrScanPage> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.scanQrTitle)),
      body: MobileScanner(
        onDetect: (capture) {
          if (_done) return;
          for (final b in capture.barcodes) {
            final code = parseInvitationCode(b.rawValue ?? '');
            if (code != null) {
              _done = true;
              Navigator.of(context).pop(code);
              return;
            }
          }
        },
      ),
    );
  }
}
