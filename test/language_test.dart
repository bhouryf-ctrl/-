import 'package:alqadhiya/core/locale/app_language.dart';
import 'package:alqadhiya/features/lists/domain/category_guess.dart';
import 'package:alqadhiya/features/lists/domain/item_text_parser.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/lists/presentation/labels.dart';
import 'package:alqadhiya/features/voice/data/voice_repository.dart';
import 'package:alqadhiya/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show appWith, ar, signedIn;
import 'fakes.dart';
import 'phase7_test.dart' show big, openSettings, tapKey;

final fr = lookupAppLocalizations(const Locale('fr'));
final en = lookupAppLocalizations(const Locale('en'));

void main() {
  testWidgets('réglages : tunisien → français → anglais, de gauche à droite, choix gardé', (tester) async {
    await big(tester);
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1')));
    await tester.pumpAndSettle();
    await openSettings(tester);

    await tapKey(tester, 'language-french');
    expect(find.text(fr.settingsTitle), findsOneWidget);
    expect(Directionality.of(tester.element(find.text(fr.settingsTitle))), TextDirection.ltr);
    expect(await loadAppLanguage(), AppLanguage.french);

    await tapKey(tester, 'language-english');
    expect(find.text(en.settingsTitle), findsOneWidget);
    expect(await loadAppLanguage(), AppLanguage.english);

    await tapKey(tester, 'language-tunisian');
    expect(find.text(ar.settingsTitle), findsOneWidget);
    expect(Directionality.of(tester.element(find.text(ar.settingsTitle))), TextDirection.rtl);
  });

  test('langue enregistrée relue au démarrage, tunisien par défaut', () async {
    SharedPreferences.setMockInitialValues({'app_language': 'english'});
    expect(await loadAppLanguage(), AppLanguage.english);
    SharedPreferences.setMockInitialValues({'app_language': 'klingon'});
    expect(await loadAppLanguage(), AppLanguage.tunisian);
    SharedPreferences.setMockInitialValues({});
    expect(await loadAppLanguage(), AppLanguage.tunisian);
    expect([for (final l in AppLanguage.values) l.code], ['ar', 'fr', 'en']);
  });

  test('noms des rayons traduits ; rayon inconnu : nom enregistré', () {
    const legumes = Category(id: 'c', slug: 'legumes', nameAr: 'خضرة', sortOrder: 20);
    expect([ar.categoryName(legumes), fr.categoryName(legumes), en.categoryName(legumes)],
        ['خضرة', 'Légumes', 'Vegetables']);
    const unknown = Category(id: 'x', slug: 'nouveau', nameAr: 'جديد', sortOrder: 5);
    expect(en.categoryName(unknown), 'جديد');
    expect(fr.categoryName(null), fr.uncategorized);
  });

  test('saisie rapide en français et en anglais', () {
    void expectParsed(String input, String label, num quantity, ItemUnit unit) {
      final p = parseItemText(input);
      expect((p.label, p.quantity, p.unit, p.unitGuessed), (label, quantity, unit, false), reason: input);
    }

    expectParsed('2 kg de tomates', 'tomates', 2, ItemUnit.kg);
    expectParsed('deux kilos de poulet', 'poulet', 2, ItemUnit.kg);
    expectParsed("500 g d'huile", 'huile', 500, ItemUnit.g);
    expectParsed('3 packs of milk', 'milk', 3, ItemUnit.pack);
    expectParsed('half kilo of meat', 'meat', 0.5, ItemUnit.kg);
    expectParsed('2 kg de pommes de terre', 'pommes de terre', 2, ItemUnit.kg);
  });

  test('rayon deviné pour des mots français et anglais, pluriels compris', () {
    expect(guessCategorySlug('tomates'), 'legumes');
    expect(guessCategorySlug('apples'), 'fruits');
    expect(guessCategorySlug('chicken'), 'boucherie');
    expect(guessCategorySlug('eggs'), 'cremerie');
    expect(guessCategorySlug('طماطم'), 'legumes');
  });

  testWidgets('liste : cocher un article acheté sans passer par le mode courses, puis le décocher', (tester) async {
    await big(tester);
    final lists = FakeListsRepository();
    final l = await lists.createList('h1', 'قضية السبت');
    await lists.saveItem(ListItem(listId: l.id, label: 'طماطم', categoryId: 'c-leg'), householdId: 'h1');
    await tester.pumpWidget(appWith(
        auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'), lists: lists));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قضية السبت'));
    await tester.pumpAndSettle();

    final id = lists.items.single.id!;
    await tester.tap(find.byKey(Key('bought-$id')));
    await tester.pumpAndSettle();
    expect(lists.items.single.status, ItemStatus.found);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    await tester.tap(find.byKey(Key('bought-$id')));
    await tester.pumpAndSettle();
    expect(lists.items.single.status, ItemStatus.pending);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
  });

  testWidgets('dictée : la langue de l\'appli part au serveur (français)', (tester) async {
    await big(tester);
    final lists = FakeListsRepository();
    await lists.createList('h1', 'Courses');
    final voice = FakeVoiceRepository()
      ..result = const VoiceResult(transcript: 'deux kilos de tomates', items: [
        VoiceItem(label: 'tomates', quantity: 2, unit: ItemUnit.kg, unitGuessed: false, categorySlug: 'legumes'),
      ]);
    await tester.pumpWidget(appWith(
      auth: FakeAuthRepository(user: signedIn),
      households: FakeHouseholdRepository(householdId: 'h1'),
      lists: lists,
      voice: voice,
      recorder: FakeVoiceRecorder(),
      language: AppLanguage.french,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addItem')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-voice')));
    await tester.pumpAndSettle();
    expect(find.text(fr.voiceIntro), findsOneWidget);

    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byKey(const Key('voiceMic')));
    await tester.pumpAndSettle();
    expect(voice.langs.single, 'fr');
    expect(find.text(fr.categoryLegumes), findsWidgets);
  });
}
