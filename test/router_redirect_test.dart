import 'package:alqadhiya/core/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

String? r(bool signedIn, HouseholdState h, String loc) =>
    appRedirect(signedIn: signedIn, household: h, location: loc);

void main() {
  test('un visiteur non connecté est envoyé vers la connexion', () {
    expect(r(false, HouseholdState.none, Routes.lists), Routes.signIn);
    expect(r(false, HouseholdState.none, Routes.signIn), isNull);
  });

  test('un connecté sans foyer est envoyé vers le foyer', () {
    expect(r(true, HouseholdState.none, Routes.lists), Routes.household);
    expect(r(true, HouseholdState.none, Routes.list('x')), Routes.household);
    expect(r(true, HouseholdState.none, Routes.household), isNull);
  });

  test('un connecté avec foyer quitte connexion et foyer', () {
    expect(r(true, HouseholdState.present, Routes.signIn), Routes.lists);
    expect(r(true, HouseholdState.present, Routes.household), Routes.lists);
    expect(r(true, HouseholdState.present, Routes.list('x')), isNull);
  });

  test('pendant le chargement du foyer, on ne bouge pas', () {
    expect(r(true, HouseholdState.loading, Routes.lists), isNull);
  });
}
