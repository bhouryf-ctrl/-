import 'dart:convert';
import 'dart:io';

import 'package:alqadhiya/core/l10n/app_language.dart';
import 'package:alqadhiya/features/lists/domain/models.dart';
import 'package:alqadhiya/features/lists/presentation/labels.dart';
import 'package:alqadhiya/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test.dart' show appWith, signedIn;
import 'fakes.dart';
import 'phase7_test.dart' show big, openSettings, tapKey;

final fr = lookupAppLocalizations(const Locale('fr'));
final en = lookupAppLocalizations(const Locale('en'));

Set<String> _keys(String lang) => {
  for (final k in (jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>).keys)
    if (!k.startsWith('@')) k,
};

void main() {
  test('français et anglais : les mêmes textes que le tunisien', () {
    final ar = _keys('ar');
    expect(_keys('fr'), ar);
    expect(_keys('en'), ar);
  });

  test('langue du téléphone : français, anglais, sinon tunisien', () {
    expect(AppLanguage.resolve(const Locale('fr', 'FR')), const Locale('fr'));
    expect(AppLanguage.resolve(const Locale('en', 'US')), const Locale('en'));
    expect(AppLanguage.resolve(const Locale('de')), const Locale('ar', 'TN'));
    expect(AppLanguage.resolve(const Locale('ar')), const Locale('ar', 'TN'));
    expect(AppLanguage.resolve(null), const Locale('ar', 'TN'));
  });

  test('rayons traduits par leur slug, tunisien tel quel', () {
    const veg = Category(id: 'c', slug: 'legumes', nameAr: 'خضرة', sortOrder: 20);
    const custom = Category(id: 'x', slug: 'epices-rares', nameAr: 'بهارات', sortOrder: 5);
    expect(fr.categoryName(veg), 'Légumes');
    expect(en.categoryName(veg), 'Vegetables');
    expect(lookupAppLocalizations(const Locale('ar', 'TN')).categoryName(veg), 'خضرة');
    expect(en.categoryName(custom), 'بهارات');
  });

  testWidgets('en français : de gauche à droite', (tester) async {
    await tester.pumpWidget(appWith(auth: FakeAuthRepository(), language: AppLanguage.french));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.text(fr.signInTitle));
    expect(Directionality.of(ctx), TextDirection.ltr);
    expect(find.text(fr.continueWithGoogle), findsOneWidget);
  });

  testWidgets('réglages : passer en anglais puis en français', (tester) async {
    await big(tester);
    await tester.pumpWidget(
      appWith(
        auth: FakeAuthRepository(user: signedIn),
        households: FakeHouseholdRepository(householdId: 'h1'),
      ),
    );
    await tester.pumpAndSettle();
    await openSettings(tester);
    await tapKey(tester, 'languageSetting');
    await tester.tap(find.byKey(const Key('language_english')));
    await tester.pumpAndSettle();
    expect(find.text(en.settingsTitle), findsWidgets);
    expect(Directionality.of(tester.element(find.text(en.languageSetting))), TextDirection.ltr);

    await tapKey(tester, 'languageSetting');
    await tester.tap(find.byKey(const Key('language_french')));
    await tester.pumpAndSettle();
    expect(find.text(fr.settingsTitle), findsWidgets);
    expect(find.text(fr.languageFrench), findsOneWidget);
  });
}
