// Captures d'écran pour la vidéo de démonstration (pas un test fonctionnel).
// Lancé seulement avec --dart-define=DEMO_SHOTS=true :
//   flutter test test/demo/demo_shots_test.dart --dart-define=DEMO_SHOTS=true --update-goldens
// Les images arrivent dans test/demo/shots/ (1080 x 2340, vraies polices et icônes).

import 'dart:convert';

import 'package:alqadhiya/core/locale/app_language.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/substitutions/data/substitutions_repository.dart';
import 'package:alqadhiya/features/voice/data/voice_repository.dart';
import 'package:flutter/painting.dart' show debugDisableShadows;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../app_test.dart' show appWith, signedIn;
import '../fakes.dart';
import '../shopping_test.dart' show safia05, safia15;

const _demo = bool.fromEnvironment('DEMO_SHOTS');

const demoCategories = [
  Category(id: 'c-fruit', slug: 'fruits', nameAr: 'غلة', sortOrder: 10),
  Category(id: 'c-leg', slug: 'legumes', nameAr: 'خضرة', sortOrder: 20),
  Category(id: 'c-bouch', slug: 'boucherie', nameAr: 'جزار', sortOrder: 30),
  Category(id: 'c-crem', slug: 'cremerie', nameAr: 'حليب و مشتقاتو', sortOrder: 50),
  Category(id: 'c-boul', slug: 'boulangerie', nameAr: 'خبز و مرطبات', sortOrder: 60),
  Category(id: 'c-boi', slug: 'boissons', nameAr: 'مشروبات', sortOrder: 80),
  Category(id: 'c-other', slug: 'other', nameAr: 'حاجات أخرى', sortOrder: 999),
];

class DemoLists extends FakeListsRepository {
  @override
  Future<List<Category>> categories() async => demoCategories;
}

const delice = ProductDetails(
    id: 'p-delice', brand: 'Délice', name: 'Lait demi-écrémé', sizeValue: 1, sizeUnit: 'l',
    barcode: '6191111111111', source: 'off');

/// Charge toutes les polices déclarées (Readex Pro, icônes) : sans ça, les tests dessinent des carrés.
Future<void> loadAppFonts() async {
  final manifest = json.decode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// Téléphone 1080 x 2340 (densité 3), avec une barre d'état de 24 dp en haut.
void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
  tester.view.viewPadding = const FakeViewPadding(top: 72, bottom: 48);
  addTearDown(tester.view.reset);
}

/// Scène de démonstration : ombres dessinées pendant la capture, remises comme avant à la fin.
void demo(String name, Future<void> Function(WidgetTester tester) body) {
  testWidgets(name, skip: !_demo, (tester) async {
    debugDisableShadows = false;
    try {
      await body(tester);
    } finally {
      debugDisableShadows = true;
    }
  });
}

Future<void> shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));
}

/// Liste de démonstration : quelques articles par rayon. En français, les articles sont écrits en français
/// (la dictée les écrit dans la langue de l'appli).
Future<(DemoLists, String)> demoWorld({ListStatus status = ListStatus.sent, bool french = false}) async {
  String w(String ar, String fr) => french ? fr : ar;
  final lists = DemoLists();
  final l = await lists.createList('h1', w('قضية السبت', 'Samedi'));
  final dinner = await lists.createList('h1', w('عشاء الجمعة', 'Dîner'));
  final eid = await lists.createList('h1', w('قضية العيد', 'Aïd'));
  await lists.setListStatus(eid.id, ListStatus.done);
  await lists.saveItem(ListItem(listId: dinner.id, label: w('حوت', 'Poisson'), categoryId: 'c-other'), householdId: 'h1');
  final items = [
    ListItem(listId: l.id, label: w('طماطم', 'Tomates'), categoryId: 'c-leg', quantity: 2, unit: ItemUnit.kg,
        criteria: w('حمراء وصحاح', 'bien rouges')),
    ListItem(listId: l.id, label: w('بطاطا', 'Pommes de terre'), categoryId: 'c-leg', quantity: 3, unit: ItemUnit.kg),
    ListItem(listId: l.id, label: w('دجاج', 'Poulet'), categoryId: 'c-bouch', quantity: 1, unit: ItemUnit.kg),
    ListItem(listId: l.id, label: w('حليب', 'Lait'), categoryId: 'c-crem', quantity: 6, unit: ItemUnit.piece,
        product: delice),
    ListItem(listId: l.id, label: w('خبز طابونة', 'Pain tabouna'), categoryId: 'c-boul', quantity: 4,
        unit: ItemUnit.piece),
    ListItem(listId: l.id, label: w('ماء', 'Eau'), categoryId: 'c-boi', quantity: 6, unit: ItemUnit.piece,
        product: safia15, substitutionRule: SubstitutionRule.sameBrand),
    ListItem(listId: l.id, label: w('برتقال', 'Oranges'), categoryId: 'c-fruit', quantity: 2, unit: ItemUnit.kg),
  ];
  for (final i in items) {
    await lists.saveItem(i, householdId: 'h1');
  }
  if (status != ListStatus.draft) await lists.setListStatus(l.id, status);
  return (lists, l.id);
}

ListItem itemOf(DemoLists lists, String label) => lists.items.firstWhere((i) => i.label == label);

void main() {
  setUpAll(loadAppFonts);

  demo('01 listes', (tester) async {
    phone(tester);
    final (lists, _) = await demoWorld();
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'), lists: lists));
    await shot(tester, '01_listes');
  });

  demo('02 liste, deux articles cochés', (tester) async {
    phone(tester);
    final (lists, _) = await demoWorld();
    await lists.setItemStatus(itemOf(lists, 'برتقال').id!, ItemStatus.found);
    await lists.setItemStatus(itemOf(lists, 'خبز طابونة').id!, ItemStatus.found);
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'), lists: lists));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قضية السبت'));
    await shot(tester, '02_liste');
  });

  demo('03 dictée vocale', (tester) async {
    phone(tester);
    final (lists, _) = await demoWorld(status: ListStatus.draft);
    final voice = FakeVoiceRepository()
      ..result = const VoiceResult(
        transcript: 'نحبك تشري لي خمسة كيلو طماطم و كيلو دجاج و زوز حكك حليب',
        engine: VoiceEngine.openai,
        items: [
          VoiceItem(label: 'طماطم', quantity: 5, unit: ItemUnit.kg, unitGuessed: false, categorySlug: 'legumes'),
          VoiceItem(label: 'دجاج', quantity: 1, unit: ItemUnit.kg, unitGuessed: false, categorySlug: 'boucherie'),
          VoiceItem(label: 'حليب', quantity: 2, unit: ItemUnit.piece, unitGuessed: false, categorySlug: 'cremerie'),
        ],
      );
    await tester.pumpWidget(appWith(
      auth: FakeAuthRepository(user: signedIn),
      households: FakeHouseholdRepository(householdId: 'h1'),
      lists: lists,
      voice: voice,
      recorder: FakeVoiceRecorder(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قضية السبت'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addItem')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-voice')));
    await shot(tester, '03a_micro');

    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await shot(tester, '03b_ecoute');

    await tester.tap(find.byKey(const Key('voiceMic')));
    await shot(tester, '03c_articles');
  });

  demo('04 mode courses et scan', (tester) async {
    phone(tester);
    final (lists, _) = await demoWorld();
    final scans = <String>[];
    await tester.pumpWidget(appWith(
      auth: FakeAuthRepository(user: signedIn),
      households: FakeHouseholdRepository(householdId: 'h1'),
      lists: lists,
      lookup: FakeProductLookupRepository()..barcodes[safia05.barcode!] = safia05,
      scans: scans,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قضية السبت'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('startShopping')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmStartShopping')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('check-${itemOf(lists, 'طماطم').id}')));
    await shot(tester, '04a_courses');

    scans.add(delice.barcode!);
    await tester.tap(find.byKey(const Key('shopScan')));
    await shot(tester, '04b_scan_vert');
    await tester.tap(find.byKey(const Key('verdictPutInBasket')));
    await tester.pumpAndSettle();

    scans.add(safia05.barcode!);
    await tester.tap(find.byKey(const Key('shopScan')));
    await shot(tester, '04c_scan_orange');
  });

  demo('05 remplacement proposé', (tester) async {
    phone(tester);
    final lists = DemoLists();
    final l = await lists.createList('h1', 'قضية السبت');
    await lists.saveItem(
        ListItem(listId: l.id, label: 'ماء', categoryId: 'c-boi', quantity: 6, product: safia15,
            substitutionRule: SubstitutionRule.sameBrand),
        householdId: 'h1');
    await lists.saveItem(ListItem(listId: l.id, label: 'طماطم', categoryId: 'c-leg', quantity: 2, unit: ItemUnit.kg),
        householdId: 'h1');
    await lists.setListStatus(l.id, ListStatus.shopping);
    final subs = FakeSubstitutionsRepository(lists);
    await tester.pumpWidget(appWith(
      auth: FakeAuthRepository(user: signedIn),
      households: FakeHouseholdRepository(householdId: 'h1'),
      lists: lists,
      substitutions: subs,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قضية السبت'));
    await tester.pumpAndSettle();
    await subs.propose(SubstitutionProposal(itemId: itemOf(lists, 'ماء').id!, label: 'Safia 0.5 l', brand: 'Safia'));
    await tester.pumpAndSettle();
    await shot(tester, '05a_attente');
    await tester.tap(find.byKey(Key('subPill-${itemOf(lists, 'ماء').id}')));
    await shot(tester, '05b_remplacement');
  });

  demo('06 liste en français', (tester) async {
    phone(tester);
    final (lists, _) = await demoWorld(french: true);
    await lists.setItemStatus(itemOf(lists, 'Oranges').id!, ItemStatus.found);
    await tester.pumpWidget(appWith(
      auth: FakeAuthRepository(user: signedIn),
      households: FakeHouseholdRepository(householdId: 'h1'),
      lists: lists,
      language: AppLanguage.french,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Samedi'));
    await shot(tester, '06_francais');
  });

  demo('07 liste en anglais', (tester) async {
    phone(tester);
    final (lists, _) = await demoWorld(french: true);
    await tester.pumpWidget(appWith(
      auth: FakeAuthRepository(user: signedIn),
      households: FakeHouseholdRepository(householdId: 'h1'),
      lists: lists,
      language: AppLanguage.english,
    ));
    await shot(tester, '07_anglais');
  });
}
