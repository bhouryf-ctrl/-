import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Listes du foyer : remplies en phase 2 (F02, F03).
class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.listsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: t.householdTitle,
            onPressed: () => context.push(Routes.household),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: t.settingsTitle,
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: Center(child: Text(t.listsEmpty)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.comingSoon))),
        icon: const Icon(Icons.add),
        label: Text(t.newList),
      ),
    );
  }
}
