import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/locale/app_language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sticker.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../households/application/household_providers.dart';
import '../../lists/application/lists_providers.dart';
import '../../lists/domain/models.dart';
import '../../lists/presentation/item_sheet_screen.dart' show parseDecimal;
import '../../lists/presentation/labels.dart';
import '../application/voice_providers.dart';
import '../data/voice_repository.dart';

/// Durée maximale d'une dictée (SPEC : 30 secondes).
const maxVoiceSeconds = 30;

enum _Phase { idle, recording, processing, review, error }

/// Article détecté, modifiable avant l'ajout.
class _Editable {
  _Editable(VoiceItem i, this.categoryId)
    : label = TextEditingController(text: i.label),
      quantity = TextEditingController(text: formatQuantity(i.quantity)),
      unit = i.unit,
      unitGuessed = i.unitGuessed;

  final TextEditingController label;
  final TextEditingController quantity;
  ItemUnit unit;
  bool unitGuessed;
  String? categoryId;

  void dispose() {
    label.dispose();
    quantity.dispose();
  }
}

/// Ajout vocal (F15) : enregistrement, transcription, articles à confirmer ou corriger.
class VoiceScreen extends ConsumerStatefulWidget {
  const VoiceScreen({super.key, required this.listId});
  final String listId;

  @override
  ConsumerState<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends ConsumerState<VoiceScreen> {
  final _form = GlobalKey<FormState>();
  _Phase _phase = _Phase.idle;
  String? _message;
  int _seconds = 0;
  Timer? _timer;
  VoiceResult? _result;
  List<_Editable> _items = [];
  bool _saving = false;

  @override
  void dispose() {
    _timer?.cancel();
    if (_phase == _Phase.recording) ref.read(voiceRecorderProvider).cancel();
    for (final i in _items) {
      i.dispose();
    }
    super.dispose();
  }

  Future<void> _start() async {
    final t = AppLocalizations.of(context);
    final recorder = ref.read(voiceRecorderProvider);
    try {
      if (!await recorder.hasPermission()) {
        setState(() {
          _phase = _Phase.error;
          _message = t.voiceMicDenied;
        });
        return;
      }
      await recorder.start();
    } catch (_) {
      setState(() {
        _phase = _Phase.error;
        _message = t.voiceError;
      });
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _phase = _Phase.recording;
      _seconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds++);
      if (_seconds >= maxVoiceSeconds) _stop();
    });
  }

  Future<void> _stop() async {
    if (_phase != _Phase.recording) return;
    final t = AppLocalizations.of(context);
    _timer?.cancel();
    setState(() => _phase = _Phase.processing);
    try {
      final wav = await ref.read(voiceRecorderProvider).stop();
      final engine = ref.read(voiceEngineProvider);
      final lang = ref.read(appLanguageProvider).code;
      final result = await ref.read(voiceRepositoryProvider).parse(wav, engine: engine, lang: lang);
      final categories = await ref.read(categoriesProvider.future);
      String? categoryOf(String slug) =>
          (categories.where((c) => c.slug == slug).firstOrNull ??
                  categories.where((c) => c.slug == Category.fallbackSlug).firstOrNull)
              ?.id;
      if (!mounted) return;
      for (final i in _items) {
        i.dispose();
      }
      setState(() {
        _result = result;
        _items = [for (final i in result.items) _Editable(i, categoryOf(i.categorySlug))];
        _phase = result.items.isEmpty ? _Phase.error : _Phase.review;
        _message = result.items.isEmpty ? t.voiceNoItems : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _message = switch (e) {
          VoiceFailure(kind: VoiceFailureKind.nothingHeard) => t.voiceNothingHeard,
          VoiceFailure(kind: VoiceFailureKind.unavailable) => t.voiceUnavailable,
          _ => t.voiceError,
        };
      });
    }
  }

  Future<void> _addAll() async {
    if (!_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final householdId = ref.read(householdIdProvider).value;
    if (householdId == null) return;
    setState(() => _saving = true);
    final repo = ref.read(listsRepositoryProvider);
    final base = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    try {
      for (final (index, i) in _items.indexed) {
        await repo.saveItem(
          ListItem(
            listId: widget.listId,
            label: i.label.text.trim(),
            quantity: parseDecimal(i.quantity.text)!,
            unit: i.unit,
            categoryId: i.categoryId,
            position: base + index,
          ),
          householdId: householdId,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.voiceAdded(_items.length))));
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.voiceError)));
    }
  }

  void _remove(_Editable item) {
    setState(() => _items.remove(item));
    item.dispose();
    if (_items.isEmpty) setState(() => _phase = _Phase.idle);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(voiceEngineProvider); // charge la préférence gardée avant l'enregistrement
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.voiceTitle)),
      body: switch (_phase) {
        _Phase.review => _review(t),
        _ => _recorder(t),
      },
      bottomNavigationBar: _phase == _Phase.review
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('voiceRetry'),
                        onPressed: _saving ? null : () => setState(() => _phase = _Phase.idle),
                        child: Text(t.voiceRetry),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        key: const Key('voiceAddAll'),
                        onPressed: _saving ? null : _addAll,
                        child: Text('${t.voiceAddAll} (${_items.length})'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _recorder(AppLocalizations t) {
    final theme = Theme.of(context);
    final recording = _phase == _Phase.recording;
    final processing = _phase == _Phase.processing;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              processing
                  ? t.voiceProcessing
                  : recording
                  ? t.voiceListening
                  : t.voiceIntro,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            if (!recording && !processing)
              Text(
                t.voiceExample,
                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
            if (recording)
              Text(t.voiceSeconds(_seconds), key: const Key('voiceTimer'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 40),
            SizedBox(
              width: 132,
              height: 132,
              child: processing
                  ? const Padding(padding: EdgeInsets.all(36), child: CircularProgressIndicator(strokeWidth: 5))
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        if (recording)
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: _seconds / maxVoiceSeconds,
                              strokeWidth: 5,
                              color: AppColors.coral,
                              backgroundColor: AppColors.line,
                            ),
                          ),
                        Material(
                          color: recording ? AppColors.coral : AppColors.green,
                          shape: const CircleBorder(),
                          elevation: 4,
                          child: InkWell(
                            key: const Key('voiceMic'),
                            customBorder: const CircleBorder(),
                            onTap: recording ? _stop : _start,
                            child: SizedBox(
                              width: 108,
                              height: 108,
                              child: Icon(
                                recording ? Icons.stop_rounded : Icons.mic,
                                color: Colors.white,
                                size: 52,
                                semanticLabel: recording ? t.voiceStop : t.voiceStart,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            if (_phase == _Phase.error && _message != null) ...[
              const SizedBox(height: 32),
              StickerBox(
                color: AppColors.coral.withValues(alpha: .08),
                shadow: 0,
                padding: const EdgeInsets.all(16),
                child: Text(
                  _message!,
                  key: const Key('voiceMessage'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _review(AppLocalizations t) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final engine = _result?.engine;
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          StickerBox(
            color: AppColors.greenTint,
            shadow: 0,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.voiceHeard, style: theme.textTheme.labelMedium?.copyWith(color: AppColors.greenDark)),
                const SizedBox(height: 4),
                Text(_result?.transcript ?? '', key: const Key('voiceTranscript'), style: theme.textTheme.bodyLarge),
                if (engine != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    t.voiceEngineUsed(engine == VoiceEngine.google ? t.engineGoogle : t.engineOpenai),
                    style: theme.textTheme.labelSmall?.copyWith(color: AppColors.muted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final (index, item) in _items.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ItemCard(
                key: ValueKey(item),
                index: index,
                item: item,
                categories: categories,
                onChanged: () => setState(() {}),
                onRemove: () => _remove(item),
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    super.key,
    required this.index,
    required this.item,
    required this.categories,
    required this.onChanged,
    required this.onRemove,
  });
  final int index;
  final _Editable item;
  final List<Category> categories;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: 10);
    return StickerBox(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: Key('voiceLabel$index'),
                  controller: item.label,
                  style: Theme.of(context).textTheme.titleMedium,
                  decoration: InputDecoration(labelText: t.itemLabel),
                  validator: (v) => (v ?? '').trim().isEmpty ? t.fieldRequired : null,
                ),
              ),
              IconButton(
                key: Key('voiceRemove$index'),
                tooltip: t.voiceRemoveItem,
                onPressed: onRemove,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  key: Key('voiceQuantity$index'),
                  controller: item.quantity,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  decoration: InputDecoration(labelText: t.itemQuantity),
                  validator: (v) {
                    final n = parseDecimal(v);
                    return n == null || n <= 0 ? t.numberInvalid : null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<ItemUnit>(
                  key: Key('voiceUnit$index'),
                  isExpanded: true, // « pièce(s) », « paquet(s) » : plus longs en français qu'en tunisien
                  initialValue: item.unit,
                  decoration: InputDecoration(
                    labelText: t.itemUnit,
                    helperText: item.unitGuessed ? t.unitToConfirm : null,
                    helperStyle: const TextStyle(color: AppColors.carrotText),
                  ),
                  items: [for (final u in ItemUnit.values) DropdownMenuItem(value: u, child: Text(t.unit(u)))],
                  onChanged: (u) {
                    item.unit = u ?? item.unit;
                    item.unitGuessed = false;
                    onChanged();
                  },
                ),
              ),
            ],
          ),
          gap,
          DropdownButtonFormField<String>(
            key: Key('voiceCategory$index'),
            isExpanded: true,
            initialValue: categories.any((c) => c.id == item.categoryId) ? item.categoryId : null,
            decoration: InputDecoration(labelText: t.itemCategory),
            items: [for (final c in categories) DropdownMenuItem(value: c.id, child: Text(t.categoryName(c)))],
            onChanged: (id) {
              item.categoryId = id;
              onChanged();
            },
            validator: (v) => v == null ? t.fieldRequired : null,
          ),
        ],
      ),
    );
  }
}
