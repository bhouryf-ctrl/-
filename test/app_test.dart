import 'dart:async';

import 'package:alqadhiya/app.dart';
import 'package:alqadhiya/core/l10n/app_language.dart';
import 'package:alqadhiya/features/account/application/account_providers.dart';
import 'package:alqadhiya/features/lists/data/offline_lists_repository.dart';
import 'package:alqadhiya/features/auth/application/auth_providers.dart';
import 'package:alqadhiya/features/auth/data/auth_repository.dart';
import 'package:alqadhiya/features/households/application/household_providers.dart';
import 'package:alqadhiya/features/lists/application/lists_providers.dart';
import 'package:alqadhiya/features/products/application/product_providers.dart';
import 'package:alqadhiya/features/notifications/application/push_providers.dart';
import 'package:alqadhiya/features/shopping/application/shopping_providers.dart';
import 'package:alqadhiya/features/substitutions/application/substitution_providers.dart';
import 'package:alqadhiya/features/voice/application/voice_providers.dart';
import 'package:alqadhiya/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

final ar = lookupAppLocalizations(appLocale);

Widget appWith({
  required AuthRepository auth,
  FakeHouseholdRepository? households,
  FakeListsRepository? lists,
  FakeProductLookupRepository? lookup,
  FakeVoiceRepository? voice,
  FakeVoiceRecorder? recorder,
  List<String>? scans,
  FakeVerdictFeedback? feedback,
  FakeScreenAwake? awake,
  Stream<Uri>? links,
  FakeSubstitutionsRepository? substitutions,
  FakePushService? push,
  FakePushTokenStore? tokens,
  FakeAccountRepository? account,
  FakeExportSharer? sharer,
  Stream<SyncState>? sync,
  AppLanguage language = AppLanguage.tunisian,
}) => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(auth),
    householdRepositoryProvider.overrideWithValue(households ?? FakeHouseholdRepository()),
    listsRepositoryProvider.overrideWithValue(lists ?? FakeListsRepository()),
    incomingLinksProvider.overrideWithValue(links ?? const Stream.empty()),
    productLookupRepositoryProvider.overrideWithValue(lookup ?? FakeProductLookupRepository()),
    voiceRepositoryProvider.overrideWithValue(voice ?? FakeVoiceRepository()),
    voiceRecorderProvider.overrideWithValue(recorder ?? FakeVoiceRecorder()),
    // Chaque scan « lit » le code suivant de la liste ; null quand elle est vide (scan annulé).
    barcodeScannerProvider.overrideWithValue((_) async => (scans?.isEmpty ?? true) ? null : scans!.removeAt(0)),
    verdictFeedbackProvider.overrideWithValue(feedback ?? FakeVerdictFeedback()),
    screenAwakeProvider.overrideWithValue(awake ?? FakeScreenAwake()),
    substitutionsRepositoryProvider.overrideWithValue(
      substitutions ?? FakeSubstitutionsRepository(lists ?? FakeListsRepository()),
    ),
    if (push != null) pushServiceProvider.overrideWithValue(push),
    pushTokenStoreProvider.overrideWithValue(tokens ?? FakePushTokenStore()),
    accountRepositoryProvider.overrideWithValue(account ?? FakeAccountRepository()),
    exportSharerProvider.overrideWithValue(sharer ?? FakeExportSharer()),
    if (sync != null) syncStateProvider.overrideWith((_) => sync),
    appLanguageProvider.overrideWith(() => AppLanguageChoice(initial: language, persist: false)),
  ],
  child: const AlQadhiyaApp(),
);

const signedIn = AppUser(id: 'u1', email: 'a@b.tn');

void main() {
  group('connexion', () {
    testWidgets('démarre en arabe, de droite à gauche', (tester) async {
      await tester.pumpWidget(appWith(auth: const UnconfiguredAuthRepository()));
      await tester.pumpAndSettle();
      final ctx = tester.element(find.text(ar.signInTitle));
      expect(Directionality.of(ctx), TextDirection.rtl);
      expect(Localizations.localeOf(ctx), appLocale);
    });

    testWidgets('refuse un e-mail invalide', (tester) async {
      await tester.pumpWidget(appWith(auth: const UnconfiguredAuthRepository()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('email')), 'pas-un-email');
      await tester.enterText(find.byKey(const Key('password')), '123');
      await tester.tap(find.byKey(const Key('submit')));
      await tester.pumpAndSettle();
      expect(find.text(ar.emailInvalid), findsOneWidget);
      expect(find.text(ar.passwordTooShort(6)), findsOneWidget);
    });

    testWidgets('sans Supabase, explique que le serveur manque', (tester) async {
      await tester.pumpWidget(appWith(auth: const UnconfiguredAuthRepository()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('email')), 'a@b.tn');
      await tester.enterText(find.byKey(const Key('password')), '123456');
      await tester.tap(find.byKey(const Key('submit')));
      await tester.pumpAndSettle();
      expect(find.text(ar.backendNotConfigured), findsOneWidget);
    });
  });

  group('foyer (F01)', () {
    testWidgets('connexion sans foyer → écran foyer → création → listes', (tester) async {
      final auth = FakeAuthRepository();
      await tester.pumpWidget(appWith(auth: auth));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('email')), 'a@b.tn');
      await tester.enterText(find.byKey(const Key('password')), '123456');
      await tester.tap(find.byKey(const Key('submit')));
      await tester.pumpAndSettle();
      expect(find.text(ar.householdIntro), findsOneWidget);

      await tester.enterText(find.byKey(const Key('householdName')), 'دار سامي و مريم');
      await tester.ensureVisible(find.byKey(const Key('createHousehold')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('createHousehold')));
      await tester.pumpAndSettle();
      // Accueil : prénom et invitation, « من بعد » pour passer.
      expect(find.text(ar.welcomeTitle), findsOneWidget);
      await tester.tap(find.byKey(const Key('welcomeLater')));
      await tester.pumpAndSettle();
      expect(find.text(ar.listsTitle), findsOneWidget);
    });

    testWidgets('code inconnu → message ; bon code → listes', (tester) async {
      await tester.pumpWidget(appWith(auth: FakeAuthRepository(user: signedIn)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('inviteCode')), 'ZZZZ9999');
      await tester.ensureVisible(find.byKey(const Key('joinButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('joinButton')));
      await tester.pumpAndSettle();
      expect(find.text(ar.inviteNotFound), findsOneWidget);

      await tester.enterText(find.byKey(const Key('inviteCode')), 'abcd-2345');
      await tester.ensureVisible(find.byKey(const Key('joinButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('joinButton')));
      await tester.pumpAndSettle();
      expect(find.text(ar.listsTitle), findsOneWidget);
    });

    testWidgets('un lien d’invitation pré-remplit le code', (tester) async {
      final links = StreamController<Uri>();
      await tester.pumpWidget(
        appWith(
          auth: FakeAuthRepository(user: signedIn),
          links: links.stream,
        ),
      );
      await tester.pumpAndSettle();
      links.add(Uri.parse('tn.alqadhiya.app://join?code=abcd2345'));
      await tester.pumpAndSettle();
      final field = tester.widget<EditableText>(
        find.descendant(of: find.byKey(const Key('inviteCode')), matching: find.byType(EditableText)),
      );
      expect(field.controller.text, 'ABCD2345');
    });

    testWidgets('l’écran d’invitation affiche le code', (tester) async {
      await tester.pumpWidget(
        appWith(
          auth: FakeAuthRepository(user: signedIn),
          households: FakeHouseholdRepository(householdId: 'h1'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(ar.inviteAction));
      await tester.pumpAndSettle();
      expect(find.text('XYZW2345'), findsOneWidget);
    });
  });

  group('listes et fiche article (F02, F03, F17)', () {
    testWidgets('créer une liste, ajouter un article complet, le modifier', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final lists = FakeListsRepository();
      await tester.pumpWidget(
        appWith(
          auth: FakeAuthRepository(user: signedIn),
          households: FakeHouseholdRepository(householdId: 'h1'),
          lists: lists,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(ar.listsEmpty), findsOneWidget);

      await tester.tap(find.byKey(const Key('newList')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('listTitle')), 'قضية السبت');
      await tester.tap(find.byKey(const Key('createList')));
      await tester.pumpAndSettle();
      expect(find.text(ar.listEmptyItems), findsOneWidget);

      // Ajout : catégorie « autre » par défaut (F17), puis choix de « خضرة ».
      await tester.tap(find.byKey(const Key('addItem')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add-form')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('itemLabel')), 'طماطم');
      await tester.enterText(find.byKey(const Key('itemQuantity')), '1,5');
      await tester.tap(find.byKey(const Key('itemUnit')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.unitKg).last);
      await tester.pumpAndSettle();
      expect(find.text('حاجات أخرى'), findsOneWidget);
      await tester.tap(find.byKey(const Key('itemCategory')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('خضرة').last);
      await tester.pumpAndSettle();
      // Marque et format sont rangés sous « تفاصيل أخرى ».
      await tester.ensureVisible(find.text(ar.itemMoreDetails));
      await tester.tap(find.text(ar.itemMoreDetails));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('itemBrand')), 'Bio');
      await tester.tap(find.byKey(const Key('saveItem')));
      await tester.pumpAndSettle();

      expect(lists.items.single.quantity, 1.5);
      expect(lists.items.single.categoryId, 'c-leg');
      expect(lists.items.single.product.brand, 'Bio');
      expect(find.text('طماطم'), findsOneWidget);
      expect(find.text('خضرة'), findsOneWidget); // en-tête de catégorie
      expect(find.text('1.5'), findsOneWidget);
      expect(find.text(ar.unitKg), findsOneWidget);

      // Modification : la fiche se rouvre pré-remplie.
      await tester.tap(find.text('طماطم'));
      await tester.pumpAndSettle();
      expect(find.text(ar.itemSheetEdit), findsOneWidget);
      await tester.enterText(find.byKey(const Key('itemMaxPrice')), '0');
      await tester.tap(find.byKey(const Key('saveItem')));
      await tester.pumpAndSettle();
      expect(find.text(ar.numberInvalid), findsOneWidget); // prix 0 refusé
      await tester.enterText(find.byKey(const Key('itemMaxPrice')), '4,2');
      await tester.tap(find.byKey(const Key('saveItem')));
      await tester.pumpAndSettle();
      expect(lists.items.single.maxPrice, 4.2);
      expect(lists.items.length, 1);
    });
  });

  testWidgets('déconnexion depuis les réglages', (tester) async {
    await tester.pumpWidget(
      appWith(
        auth: FakeAuthRepository(user: signedIn),
        households: FakeHouseholdRepository(householdId: 'h1'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(ar.settingsTitle));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('signOut')), 200);
    await tester.ensureVisible(find.byKey(const Key('signOut')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('signOut')));
    await tester.pumpAndSettle();
    expect(find.text(ar.signOutConfirmTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmSignOut')));
    await tester.pumpAndSettle();
    expect(find.text(ar.signInTitle), findsOneWidget);
  });
}
