import 'dart:typed_data';

import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/voice/data/voice_recorder.dart';
import 'package:alqadhiya/features/voice/data/voice_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show appWith, ar, signedIn;
import 'fakes.dart';

const f15 = VoiceResult(
  transcript: 'نحبك تشري لي 5 كيلو طماطم و كيلو دجاج',
  engine: VoiceEngine.google,
  items: [
    VoiceItem(label: 'طماطم', quantity: 5, unit: ItemUnit.kg, unitGuessed: false, categorySlug: 'legumes'),
    VoiceItem(label: 'دجاج', quantity: 1, unit: ItemUnit.kg, unitGuessed: false, categorySlug: 'boucherie'),
    VoiceItem(label: 'خبز', quantity: 2, unit: ItemUnit.piece, unitGuessed: true, categorySlug: 'inconnue'),
  ],
);

Future<FakeListsRepository> openVoice(WidgetTester tester, FakeVoiceRepository voice,
    {FakeVoiceRecorder? recorder}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final lists = FakeListsRepository();
  await lists.createList('h1', 'قضية السبت');
  await tester.pumpWidget(appWith(
    auth: FakeAuthRepository(user: signedIn),
    households: FakeHouseholdRepository(householdId: 'h1'),
    lists: lists,
    voice: voice,
    recorder: recorder,
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('قضية السبت'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('addItem')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('add-voice')));
  await tester.pumpAndSettle();
  return lists;
}

void main() {
  testWidgets('F15 : dictée → articles à confirmer → ajout', (tester) async {
    final voice = FakeVoiceRepository()..result = f15;
    final recorder = FakeVoiceRecorder();
    final lists = await openVoice(tester, voice, recorder: recorder);

    expect(find.text(ar.voiceIntro), findsOneWidget);
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pump();
    expect(recorder.recording, isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text(ar.voiceSeconds(3)), findsOneWidget);
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pumpAndSettle();

    // Écran de confirmation.
    expect(find.textContaining(f15.transcript), findsOneWidget);
    expect(voice.engines.single, VoiceEngine.google);
    expect(find.text(ar.unitToConfirm), findsOneWidget); // خبز : unité devinée

    // Correction : on retire le pain, on passe les tomates à 4 kg.
    await tester.tap(find.byKey(const Key('voiceRemove2')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('voiceQuantity0')), '4');
    await tester.tap(find.byKey(const Key('voiceAddAll')));
    await tester.pumpAndSettle();

    expect(lists.items.map((i) => (i.label, i.quantity, i.unit, i.categoryId)).toList(), [
      ('طماطم', 4, ItemUnit.kg, 'c-leg'),
      ('دجاج', 1, ItemUnit.kg, 'c-bouch'),
    ]);
    expect(find.text(ar.voiceAdded(2)), findsOneWidget);
  });

  testWidgets('catégorie inconnue → « حاجات أخرى »', (tester) async {
    final voice = FakeVoiceRepository()
      ..result = const VoiceResult(transcript: 'خبز', items: [
        VoiceItem(label: 'خبز', quantity: 2, unit: ItemUnit.piece, unitGuessed: true, categorySlug: 'xyz'),
      ]);
    final lists = await openVoice(tester, voice);
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('voiceAddAll')));
    await tester.pumpAndSettle();
    expect(lists.items.single.categoryId, 'c-other');
  });

  testWidgets('micro refusé : message bienveillant', (tester) async {
    await openVoice(tester, FakeVoiceRepository(), recorder: FakeVoiceRecorder()..permission = false);
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pumpAndSettle();
    expect(find.text(ar.voiceMicDenied), findsOneWidget);
  });

  testWidgets('rien entendu, puis rien compris', (tester) async {
    final voice = FakeVoiceRepository()..failure = const VoiceFailure(VoiceFailureKind.nothingHeard);
    await openVoice(tester, voice);
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pumpAndSettle();
    expect(find.text(ar.voiceNothingHeard), findsOneWidget);

    voice
      ..failure = null
      ..result = const VoiceResult(transcript: 'سلام', items: []);
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pumpAndSettle();
    expect(find.text(ar.voiceNoItems), findsOneWidget);
  });

  testWidgets('arrêt automatique à 30 secondes', (tester) async {
    final voice = FakeVoiceRepository()..result = f15;
    final recorder = FakeVoiceRecorder();
    await openVoice(tester, voice, recorder: recorder);
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pump();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(recorder.recording, isFalse);
    expect(voice.engines, hasLength(1));
  });

  testWidgets('le moteur choisi dans les réglages est utilisé', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final voice = FakeVoiceRepository()..result = f15;
    final lists = FakeListsRepository();
    final l = await lists.createList('h1', 'قضية السبت');
    await tester.pumpWidget(appWith(
      auth: FakeAuthRepository(user: signedIn),
      households: FakeHouseholdRepository(householdId: 'h1'),
      lists: lists,
      voice: voice,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(ar.engineOpenai), 200);
    await tester.tap(find.text(ar.engineOpenai));
    await tester.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getString('voice_engine'), 'openai');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.title));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addItem')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-voice')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pumpAndSettle();
    expect(voice.engines.single, VoiceEngine.openai);
  });

  test('wavFromPcm16 : en-tête WAV 16 kHz mono', () {
    final wav = wavFromPcm16(Uint8List(32000));
    expect(wav.length, 44 + 32000);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    final v = ByteData.sublistView(wav);
    expect(v.getUint32(24, Endian.little), 16000);
    expect(v.getUint16(22, Endian.little), 1);
    expect(v.getUint32(40, Endian.little), 32000);
  });

  test('VoiceItem.fromJson : format de SPEC.md', () {
    final i = VoiceItem.fromJson({'label': 'طماطم', 'quantity': 5, 'unit': 'kg', 'unit_guessed': false, 'category': 'legumes'});
    expect((i.label, i.quantity, i.unit, i.unitGuessed, i.categorySlug), ('طماطم', 5, ItemUnit.kg, false, 'legumes'));
    final odd = VoiceItem.fromJson({'label': 'x', 'unit': 'boîte'});
    expect((odd.unit, odd.unitGuessed, odd.categorySlug), (ItemUnit.piece, true, 'other'));
  });
}
