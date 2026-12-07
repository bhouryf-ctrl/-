import '../../../l10n/gen/app_localizations.dart';
import '../data/household_repository.dart';

String householdFailureText(AppLocalizations t, Object e) {
  if (e is! HouseholdFailure) return t.authErrorGeneric;
  return switch (e.kind) {
    HouseholdFailureKind.alreadyInHousehold => t.householdAlreadyMember,
    HouseholdFailureKind.invitationNotFound => t.inviteNotFound,
    HouseholdFailureKind.invitationUsed => t.inviteUsed,
    HouseholdFailureKind.invitationExpired => t.inviteExpired,
    HouseholdFailureKind.unknown => t.authErrorGeneric,
  };
}
