import 'dart:io';
import 'dart:ui' as ui;
import 'package:alqadhiya/features/auth/data/auth_repository.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// Captures pour les stores : lancé par store/tools/store_shots.sh.
import 'app_test.dart' show appWith, signedIn;
import 'fakes.dart';
import 'shopping_test.dart' show safia15, safia05;
import 'package:alqadhiya/features/substitutions/data/substitutions_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> family(String name, List<String> files) async {
  final l = FontLoader(name);
  for (final f in files) {
    l.addFont(Future.value(ByteData.view(File(f).readAsBytesSync().buffer)));
  }
  await l.load();
}

Future<void> shot(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final b = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('root')));
    final img = await b.toImage(pixelRatio: tester.view.devicePixelRatio);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    File('${Platform.environment['SHOTS']}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Widget root(Widget app) => RepaintBoundary(key: const Key('root'), child: app);

void main() {
  testWidgets('store shots', (tester) async {
    await family('ReadexPro', [for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/ReadexPro-$w.ttf']);
    await family('MaterialIcons', ['/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    final env = Platform.environment;
    final dpr = double.parse(env['DPR']!);
    tester.view.physicalSize = Size(double.parse(env['W']!), double.parse(env['H']!));
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);

    Future<void> precache() async {
      await tester.runAsync(() async {
        final ctx = tester.element(find.byType(MaterialApp));
        await precacheImage(const AssetImage('assets/brand/logo.png'), ctx);
      });
      await tester.pumpAndSettle();
    }

    SharedPreferences.setMockInitialValues({});
    final lists = FakeListsRepository();
    final subs = FakeSubstitutionsRepository(lists);
    final l = await lists.createList('h1', 'قضية السبت');
    await lists.createList('h1', 'العشاء متاع الجمعة');
    await lists.saveItem(ListItem(listId: l.id, label: 'ماء', categoryId: 'c-other', quantity: 6, unit: ItemUnit.piece, product: safia15, substitutionRule: SubstitutionRule.sameBrand), householdId: 'h1');
    await lists.saveItem(ListItem(listId: l.id, label: 'طماطم', categoryId: 'c-leg', quantity: 2, unit: ItemUnit.kg, criteria: 'حمراء وصحاح'), householdId: 'h1');
    await lists.saveItem(ListItem(listId: l.id, label: 'فلفل', categoryId: 'c-leg', quantity: 1, unit: ItemUnit.kg), householdId: 'h1');
    await lists.saveItem(ListItem(listId: l.id, label: 'تفاح', categoryId: 'c-fruit', quantity: 6, unit: ItemUnit.piece), householdId: 'h1');
    await lists.saveItem(ListItem(listId: l.id, label: 'ياغورت', categoryId: 'c-other', quantity: 4, unit: ItemUnit.piece), householdId: 'h1');
    final scans = <String>[];
    final lookup = FakeProductLookupRepository()..barcodes[safia05.barcode!] = safia05;
    await tester.pumpWidget(root(appWith(auth: FakeAuthRepository(user: signedIn), households: FakeHouseholdRepository(householdId: 'h1'), lists: lists, lookup: lookup, scans: scans, substitutions: subs, push: FakePushService(), feedback: FakeVerdictFeedback(), awake: FakeScreenAwake())));
    await tester.pumpAndSettle();
    await precache();
    await tester.tap(find.text(l.title));
    await tester.pumpAndSettle();
    await shot(tester, '1_liste');
    await tester.tap(find.byKey(const Key('startShopping')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('check-${lists.items.firstWhere((i) => i.label == 'فلفل').id}')));
    await tester.pumpAndSettle();
    await shot(tester, '2_courses');
    scans.add(safia15.barcode!);
    await tester.tap(find.byKey(const Key('shopScan')));
    await tester.pumpAndSettle();
    await shot(tester, '3_verdict_vert');
    await tester.tap(find.byKey(const Key('verdictBack')));
    await tester.pumpAndSettle();
    scans.add(safia05.barcode!);
    await tester.tap(find.byKey(const Key('shopScan')));
    await tester.pumpAndSettle();
    await shot(tester, '4_verdict_orange');
    await tester.tap(find.byKey(const Key('verdictPropose')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('subPill-${lists.items.firstWhere((i) => i.label == 'ماء').id}')));
    await tester.pumpAndSettle();
    await shot(tester, '5_remplacement');
  });
}
