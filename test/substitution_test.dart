import 'dart:convert';
import 'dart:io';

import 'package:alqadhiya/core/router/app_router.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/notifications/application/push_providers.dart';
import 'package:alqadhiya/features/notifications/data/push_service.dart';
import 'package:alqadhiya/features/substitutions/data/substitutions_repository.dart';
import 'package:alqadhiya/features/substitutions/domain/substitution.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show appWith, ar, signedIn;
import 'fakes.dart';
import 'shopping_test.dart' show safia05, safia15;

class World {
  World() : lists = FakeListsRepository() {
    subs = FakeSubstitutionsRepository(lists);
  }
  final FakeListsRepository lists;
  late final FakeSubstitutionsRepository subs;
  final households = FakeHouseholdRepository(householdId: 'h1');
  final scans = <String>[];
  final push = FakePushService();
  final tokens = FakePushTokenStore();
  late String listId;
  ListItem item(String label) => lists.items.firstWhere((i) => i.label == label);
}

Future<World> open(WidgetTester tester, {bool shopping = false, ListStatus status = ListStatus.draft,
    bool withPush = false, PushNotice? initial}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final w = World();
  final l = await w.lists.createList('h1', 'قضية السبت');
  w.listId = l.id;
  await w.lists.saveItem(
      ListItem(listId: l.id, label: 'ماء', categoryId: 'c-other', product: safia15,
          substitutionRule: SubstitutionRule.sameBrand),
      householdId: 'h1');
  await w.lists.saveItem(ListItem(listId: l.id, label: 'ياغورت', categoryId: 'c-other'), householdId: 'h1');
  if (status != ListStatus.draft) await w.lists.setListStatus(l.id, status);
  w.push.initialNotice = initial;
  await tester.pumpWidget(appWith(
    auth: FakeAuthRepository(user: signedIn),
    households: w.households,
    lists: w.lists,
    lookup: FakeProductLookupRepository()..barcodes[safia05.barcode!] = safia05,
    scans: w.scans,
    substitutions: w.subs,
    push: withPush ? w.push : null,
    tokens: w.tokens,
  ));
  await tester.pumpAndSettle();
  if (initial != null) return w;
  await tester.tap(find.text('قضية السبت'));
  await tester.pumpAndSettle();
  if (shopping) {
    await tester.tap(find.byKey(const Key('startShopping')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmStartShopping')));
    await tester.pumpAndSettle();
  }
  return w;
}

void main() {
  testWidgets('le demandeur envoie la liste', (tester) async {
    final w = await open(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('sendList')), 200);
    await tester.tap(find.byKey(const Key('sendList')));
    await tester.pumpAndSettle();
    expect(w.lists.lists.single.status, ListStatus.sent);
    expect(find.text(ar.listSentSnack), findsOneWidget);
    expect(find.byKey(const Key('sendList')), findsNothing);
  });

  testWidgets('F08 : orange en rayon → proposé comme remplacement, une seule fois', (tester) async {
    final w = await open(tester, shopping: true);
    w.scans.add(safia05.barcode!);
    await tester.tap(find.byKey(const Key('shopScan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('verdictPropose')));
    await tester.pumpAndSettle();

    final s = w.subs.subs.single;
    expect((s.itemId, s.label, s.brand, s.photo), (w.item('ماء').id, safia05.describe(), 'Safia', safia05.imageUrl));
    expect(find.text(ar.substitutionSent), findsOneWidget);
    expect(find.text(ar.substitutionWaiting), findsOneWidget);

    // Tant qu'on attend la réponse, pas de deuxième proposition.
    w.scans.add(safia05.barcode!);
    await tester.tap(find.byKey(const Key('shopScan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict-close')), findsOneWidget);
    expect(find.byKey(const Key('verdictPropose')), findsNothing);
  });

  testWidgets('F08 : proposition à la main depuis la fiche', (tester) async {
    final w = await open(tester, shopping: true);
    await tester.tap(find.text('ياغورت'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('detailPropose')));
    await tester.pumpAndSettle();
    expect(find.text(ar.proposeHint('ياغورت')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('proposeLabel')), 'ياغورت Délice');
    await tester.pump();
    await tester.tap(find.byKey(const Key('proposeSend')));
    await tester.pumpAndSettle();
    expect(w.subs.subs.single.label, 'ياغورت Délice');
    expect(find.text(ar.substitutionSent), findsOneWidget);
    expect(find.text(ar.substitutionWaiting), findsOneWidget);
  });

  testWidgets('F08 : le demandeur accepte en un geste', (tester) async {
    final w = await open(tester, status: ListStatus.shopping);
    await w.subs.propose(SubstitutionProposal(itemId: w.item('ماء').id!, label: 'Safia 0.5 l', brand: 'Safia'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('subPill-${w.item('ماء').id}')));
    await tester.pumpAndSettle();
    expect(find.text('Safia 0.5 l'), findsOneWidget);
    expect(find.text(ar.substitutionTimeLeft(5)), findsOneWidget);
    expect(find.text(ar.substitutionRuleHint(ar.substitutionSameBrand)), findsOneWidget);

    await tester.tap(find.byKey(const Key('subAccept')));
    await tester.pumpAndSettle();
    expect(w.item('ماء').status, ItemStatus.substituted);
    expect(find.text(ar.substitutionAccepted), findsOneWidget);
    expect(find.byKey(const Key('subAccept')), findsNothing);
  });

  testWidgets('F08 : refus → l\'article redevient à chercher', (tester) async {
    final w = await open(tester, status: ListStatus.shopping);
    await w.subs.propose(SubstitutionProposal(itemId: w.item('ياغورت').id!, label: 'Danone'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('subPill-${w.item('ياغورت').id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('subRefuse')));
    await tester.pumpAndSettle();
    expect(w.item('ياغورت').status, ItemStatus.pending);
    expect(find.text(ar.substitutionRefused), findsOneWidget);
  });

  testWidgets('F09 : la règle passe pendant qu\'on regarde, récap avec le remplacement', (tester) async {
    final w = await open(tester, status: ListStatus.shopping);
    await w.subs.propose(SubstitutionProposal(itemId: w.item('ياغورت').id!, label: 'Danone'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('subPill-${w.item('ياغورت').id}')));
    await tester.pumpAndSettle();
    await w.subs.autoApply(w.subs.subs.single.id);
    await tester.pumpAndSettle();
    expect(find.text(ar.substitutionAutoApplied), findsOneWidget);
    expect(find.byKey(const Key('subAccept')), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await w.lists.setListStatus(w.listId, ListStatus.done);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('startShopping')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('recap-substituted'))).data, '1');
    expect(find.text('Danone'), findsOneWidget);
  });

  testWidgets('réglages : délai du foyer et notifications', (tester) async {
    final w = await open(tester, withPush: true);
    expect(w.tokens.current, 'tok-1');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('delay-10')));
    await tester.pumpAndSettle();
    expect(w.households.delay, 10);

    await tester.ensureVisible(find.byKey(const Key('notificationsSwitch')));
    await tester.tap(find.byKey(const Key('notificationsSwitch')));
    await tester.pumpAndSettle();
    expect((w.tokens.current, w.push.deleted), (null, true));

    w.push.permission = PushPermission.denied;
    await tester.tap(find.byKey(const Key('notificationsSwitch')));
    await tester.pumpAndSettle();
    expect(find.text(ar.notificationsDenied), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getBool('notifications_on'), isTrue);
  });

  testWidgets('F10 : notification reçue dans l\'app → « شوف » ouvre la décision', (tester) async {
    final w = await open(tester, status: ListStatus.shopping, withPush: true);
    await w.subs.propose(SubstitutionProposal(itemId: w.item('ماء').id!, label: 'Safia 0.5 l'));
    w.push.foregroundCtrl.add(PushNotice(
      kind: PushKind.substitutionRequested,
      listId: w.listId,
      substitutionId: w.subs.subs.single.id,
      title: 'تحب بديل؟',
      body: 'ما فماش ماء. نجيبو Safia 0.5 l؟',
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pushSnack')), findsOneWidget);
    await tester.tap(find.text(ar.pushOpen));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subAccept')), findsOneWidget);
  });

  testWidgets('F10 : application ouverte depuis une notification « القضية كملت »', (tester) async {
    await open(tester, status: ListStatus.done, withPush: true,
        initial: const PushNotice(kind: PushKind.shoppingDone, listId: 'l1'));
    expect(find.text(ar.recapTitle), findsOneWidget);
  });

  test('routes des notifications', () {
    PushNotice n(Map<String, dynamic> d) => PushNotice.fromData(d)!;
    expect(routeForNotice(n({'kind': 'substitution_requested', 'list_id': 'l', 'substitution_id': 's'})),
        Routes.substitution('l', 's'));
    expect(routeForNotice(n({'kind': 'shopping_done', 'list_id': 'l'})), Routes.recap('l'));
    expect(routeForNotice(n({'kind': 'list_sent', 'list_id': 'l'})), Routes.list('l'));
    expect(PushNotice.fromData({'kind': 'autre', 'list_id': 'l'}), isNull);
    expect(PushNotice.fromData({'kind': 'list_sent'}), isNull);
  });

  test('temps restant et dernière proposition', () {
    final t0 = DateTime(2026, 12, 7, 10);
    Substitution s(String id, DateTime at) => Substitution(id: id, itemId: 'i', label: id,
        status: SubstitutionStatus.pending, createdAt: at, expiresAt: at.add(const Duration(minutes: 5)));
    expect(s('a', t0).minutesLeft(t0), 5);
    expect(s('a', t0).minutesLeft(t0.add(const Duration(minutes: 4, seconds: 30))), 1);
    expect(s('a', t0).minutesLeft(t0.add(const Duration(minutes: 6))), 0);
    expect(latestByItem([s('a', t0), s('b', t0.add(const Duration(minutes: 1)))])['i']!.id, 'b');
  });

  test('textes des notifications : push_ar.json = clés push de l\'ARB', () {
    final arb = jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync()) as Map<String, dynamic>;
    final server = jsonDecode(File('supabase/functions/_shared/push_ar.json').readAsStringSync());
    final fromArb = {
      for (final e in arb.entries)
        if (e.key.startsWith('push') && e.key != 'pushOpen') e.key: e.value,
    };
    expect(server, fromArb);
  });
}
