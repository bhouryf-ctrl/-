import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';

/// Créer un foyer ou le rejoindre : construit en phase 2 (F01).
class HouseholdScreen extends StatelessWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.householdTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(t.householdPlaceholder, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
